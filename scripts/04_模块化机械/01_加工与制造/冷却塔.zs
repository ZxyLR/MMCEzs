import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.Sync;
import crafttweaker.world.IBlockPos;
import crafttweaker.world.IWorld;
import crafttweaker.item.IItemStack;
import crafttweaker.data.IData;
import crafttweaker.item.IIngredient;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.WeightedItemStack;
import mod.mekanism.gas.IGasStack;
import mods.astralsorcery.Altar;
import crafttweaker.item.IWeightedIngredient;
import novaeng.hypernet.HyperNetHelper;
import mods.modularmachinery.MachineTickEvent;
import native.hellfirepvp.modularmachinery.common.machine.IOType;
import native.hellfirepvp.modularmachinery.common.tiles.TileFactoryController;
import native.hellfirepvp.modularmachinery.common.util.IEnergyHandler;

// 每 1,000 mB 冷媒折算为 1 点。两种储液各自最多保存 10,000,000 点。
function lqtReadStore(ctrl as IMachineController, key as string) as long {
    val map = ctrl.customData.asMap();
    return isNull(map[key]) ? 0L : map[key].asLong();
}

function lqtFormatPoints(value as long) as string {
    if (value < 1000L) {
        return "" + value;
    }
    val unit = value < 1000000L ? 1000L : 1000000L;
    val suffix = value < 1000000L ? "K" : "M";
    val whole = value / unit;
    val tenth = (value % unit) / (unit / 10L);
    return tenth == 0L ? "" + whole + suffix : "" + whole + "." + tenth + suffix;
}

function lqtCheckIntake(event as RecipeCheckEvent, key as string, label as string) as void {
    val CAP as long = 10000000L;
    val MAX_INTAKE_PAR = 10000;
    val cur = lqtReadStore(event.controller, key);
    val rem = CAP - cur;
    if (rem <= 0L) {
        event.setFailed("§c" + label + "虚拟储液已满（上限 10,000,000 点）！");
    } else {
        val par = rem > (MAX_INTAKE_PAR as long) ? MAX_INTAKE_PAR : (rem as int);
        verxParallel.syncRecipeLimit(event.activeRecipe, par);
    }
}

function lqtApplyIntake(event as FactoryRecipeStartEvent, key as string) as void {
    val CAP as long = 10000000L;
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val cur = isNull(map[key]) ? 0L : map[key].asLong();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism as long;
    var next = cur + bx;
    if (next > CAP) {
        next = CAP;
    }
    map[key] = next;
    ctrl.customData = data;
}

function lqtCheckCoolRecipe(event as RecipeCheckEvent, cryoCost as int, enderiumCost as int) as void {
    val LQT_BASE = 1;
    val LQT_PER_UPGRADE = 512;
    val LQT_MAX_PARALLEL = 513;
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    val upgrades = isNull(map["LQTparallelUpgrades"]) ? 0 : map["LQTparallelUpgrades"].asInt();
    var maxPar = upgrades > 0 ? LQT_BASE + LQT_PER_UPGRADE : LQT_BASE;
    if (maxPar > LQT_MAX_PARALLEL) {
        maxPar = LQT_MAX_PARALLEL;
    }

    var failed = false;
    if (cryoCost > 0) {
        val cryo = lqtReadStore(ctrl, "lqtCryoStore");
        val byCryo = (cryo / (cryoCost as long)) as int;
        if (byCryo <= 0) {
            event.setFailed("§c凛冰储液值不足！单次需要 " + cryoCost + " 点（当前 " + cryo + " 点）");
            failed = true;
        } else if (byCryo < maxPar) {
            maxPar = byCryo;
        }
    }
    if (!failed && enderiumCost > 0) {
        val end = lqtReadStore(ctrl, "lqtEnderiumStore");
        val byEnd = (end / (enderiumCost as long)) as int;
        if (byEnd <= 0) {
            event.setFailed("§c极寒末影储液值不足！单次需要 " + enderiumCost + " 点（当前 " + end + " 点）");
            failed = true;
        } else if (byEnd < maxPar) {
            maxPar = byEnd;
        }
    }
    if (!failed) {
        verxParallel.syncRecipeLimit(event.activeRecipe, maxPar);
    }
}

function lqtConsumeCoolRecipe(event as FactoryRecipeStartEvent, cryoCost as int, enderiumCost as int) as void {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism as long;
    if (cryoCost > 0) {
        val cryo = lqtReadStore(ctrl, "lqtCryoStore") - (cryoCost as long) * bx;
        map["lqtCryoStore"] = cryo < 0L ? 0L : cryo;
    }
    if (enderiumCost > 0) {
        val end = lqtReadStore(ctrl, "lqtEnderiumStore") - (enderiumCost as long) * bx;
        map["lqtEnderiumStore"] = end < 0L ? 0L : end;
    }
    ctrl.customData = data;
}

val MACHINE = "lx_lqt";          //机器ID
var counter = 0;
MachineModifier.setMaxParallelism(MACHINE, 10000);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§6冷却"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b凛冰蓄冷").addRecipe("lqt_store_cryotheum"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§3极寒蓄冷").addRecipe("lqt_store_gelid_enderium"));
//接入 HyperNet 网络：注册节点类型 + 加入支持白名单，并自动为控制器挂上
//「HyperNet 代理网络」GUI 面板（网络状态 / 总算力消耗·产出 / 本机算力消耗）
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

RecipeBuilder.newBuilder("lqt_store_cryotheum", MACHINE, 1)
    .addFluidInput(<liquid:cryotheum> * 1000)
    .setThreadName("§b凛冰蓄冷")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        lqtCheckIntake(event, "lqtCryoStore", "凛冰");
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        lqtApplyIntake(event, "lqtCryoStore");
    })
    .addRecipeTooltip("§b[凛冰蓄冷] §f每输入 1,000 mB 凛冰 → +1 点凛冰储液值")
    .addRecipeTooltip("§7支持最高 10,000 并行无损蓄冷，上限 10,000,000 点")
    .build();

RecipeBuilder.newBuilder("lqt_store_gelid_enderium", MACHINE, 1)
    .addFluidInput(<liquid:gelid_enderium> * 1000)
    .setThreadName("§3极寒蓄冷")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        lqtCheckIntake(event, "lqtEnderiumStore", "极寒末影");
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        lqtApplyIntake(event, "lqtEnderiumStore");
    })
    .addRecipeTooltip("§3[极寒蓄冷] §f每输入 1,000 mB 极寒末影 → +1 点极寒末影储液值")
    .addRecipeTooltip("§7支持最高 10,000 并行无损蓄冷，上限 10,000,000 点（预留高阶配方拓展）")
    .build();

//无尽
//HyperNet 研究门槛：研究未解锁 / 机器未接入网络时，本配方不会启动
//算力占用：每 tick 消耗 24.0 × 并行数 TFLoPS（不足则配方暂停，不失败）
RecipeBuilder.newBuilder("lqt" + counter, MACHINE, 100)
.requireResearch("Research_LQT")
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(1024000)
.addInput(<contenttweaker:gr3>)
.addOutput(<avaritia:resource:6>)    
    .setThreadName("§6冷却")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    lqtCheckCoolRecipe(event, 1000, 0);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    lqtConsumeCoolRecipe(event, 1000, 0);
})
.addRecipeTooltip("§b消耗虚拟凛冰储液值: §f1,000 点/次 §7(等价 1,000,000 mB)")
.build();
counter += 1;

//魔力熔岩
recipes.addShaped("verx_r_40_1", <contenttweaker:extmlryt> * 1, [[null, null, null], [null, <forge:bucketfilled>.withTag({FluidName: "pyro", Amount: 1000}), null],[null, null, null]]);
//魔力熔岩
RecipeBuilder.newBuilder("lqt" + counter, MACHINE, 40)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(10240)
.addInput(<contenttweaker:extmlryt>) 
.addOutput(<thaumicbases:pyrosolid>)    
    .setThreadName("§6冷却")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    lqtCheckCoolRecipe(event, 40, 0);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    lqtConsumeCoolRecipe(event, 40, 0);
})
.addRecipeTooltip("§b消耗虚拟凛冰储液值: §f40 点/次 §7(等价 40,000 mB)")
.build();
counter += 1;
//钨钢 
RecipeBuilder.newBuilder("lqt" + counter, MACHINE, 40)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(10240)
.addInput(<contenttweaker:gr1>)
.addOutput(<contenttweaker:tungsten>)    
    .setThreadName("§6冷却")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    lqtCheckCoolRecipe(event, 40, 0);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    lqtConsumeCoolRecipe(event, 40, 0);
})
.addRecipeTooltip("§b消耗虚拟凛冰储液值: §f40 点/次 §7(等价 40,000 mB)")
.build();
counter += 1;
//盖亚钢 
RecipeBuilder.newBuilder("lqt" + counter, MACHINE, 40)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(10240)
.addInput(<contenttweaker:gr2>)
.addOutput(<contenttweaker:gd2>)    
    .setThreadName("§6冷却") 
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    lqtCheckCoolRecipe(event, 40, 0);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    lqtConsumeCoolRecipe(event, 40, 0);
})
.addRecipeTooltip("§b消耗虚拟凛冰储液值: §f40 点/次 §7(等价 40,000 mB)")
.build();
counter += 1;
//极寒钢 
RecipeBuilder.newBuilder("lqt" + counter, MACHINE, 40)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(10240)
.addInputs([<contenttweaker:blood_abyss_ingot>,<enderio:item_alloy_endergy_ingot:1>*2,<extendedcrafting:material:24>*2,
<enderio:item_alloy_endergy_ingot:6>*2,<torchmaster:frozen_pearl>*16])
.addOutput(<contenttweaker:gd1>)    
    .setThreadName("§6冷却") 
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    lqtCheckCoolRecipe(event, 40, 0);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    lqtConsumeCoolRecipe(event, 40, 0);
})
.addRecipeTooltip("§b消耗虚拟凛冰储液值: §f40 点/次 §7(等价 40,000 mB)")
.build();
counter += 1;
//超导钢 
RecipeBuilder.newBuilder("lqt" + counter, MACHINE, 40)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(10240)
.addInput(<contenttweaker:gd4>)
.addOutput(<contenttweaker:gd3>)    
    .setThreadName("§6冷却")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    lqtCheckCoolRecipe(event, 80, 0);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    lqtConsumeCoolRecipe(event, 80, 0);
})
.addRecipeTooltip("§b消耗虚拟凛冰储液值: §f80 点/次 §7(等价 80,000 mB)")
.build();
counter += 1;
// 高阶冷却配方模板：将 cryo、gelid 替换为每次配方消耗的点数，两处用量保持一致。
// .addPreCheckHandler(function(event as RecipeCheckEvent) {
//     lqtCheckCoolRecipe(event, cryo, gelid);
// })
// .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
//     lqtConsumeCoolRecipe(event, cryo, gelid);
// })

// ===================== 并行升级配方 =====================
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("LQTparallel_upgrade"));

RecipeBuilder.newBuilder("LQTparallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val LQT_MAX_UPGRADES = 1;
        val ctrl = event.controller;
        val map = ctrl.customData.asMap();
        var current = (isNull(map["LQTparallelUpgrades"]) ? 0 : map["LQTparallelUpgrades"]) as int;
        if (current >= LQT_MAX_UPGRADES) {
            event.setFailed("§c已达并行升级上限！无法继续升级。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["LQTparallelUpgrades"]) ? 0 : map["LQTparallelUpgrades"]) as int;
        map["LQTparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗 终极并行控制器，为冷却塔增加 512 并行")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .build();

// 为冷却塔 GUI 按波形采样间隔同步仓口储能比和冷却线程进度。
MMEvents.onMachinePostTick(MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (isNull(ctrl) || ctrl.world.remote || ctrl.ticksExisted % 4 != 0 || !(ctrl instanceof TileFactoryController)) {
        return;
    }
    val factory = ctrl as TileFactoryController;
    var stored as double = 0.0;
    var capacity as double = 0.0;
    for group in factory.getFoundComponents().values {
        for tile, processing in group {
            if (tile.isInvalid() || processing.getComponent().getIOType() != IOType.INPUT) {
                continue;
            }
            val provided = processing.getProvidedComponent();
            if (provided instanceof IEnergyHandler) {
                val hatch = provided as IEnergyHandler;
                val maximum = hatch.getMaxEnergy();
                if (maximum > 0L) {
                    stored += hatch.getCurrentEnergy() as double;
                    capacity += maximum as double;
                }
            }
        }
    }

    var progress as int = 0;
    for threadName, thread in factory.getCoreRecipeThreads() {
        if (threadName != "§6冷却") {
            continue;
        }
        val recipe = thread.activeRecipe;
        if (!isNull(recipe) && recipe.totalTick > 0) {
            progress = ((recipe.tick as double) / recipe.totalTick * 10000.0) as int;
        }
        break;
    }

    val energy = capacity > 0.0 ? ((stored / capacity) * 10000.0) as int : 0;
    val data = ctrl.customData;
    val map = data.asMap();
    val oldEnergy = map["lqtGuiEnergy"];
    val oldProgress = map["lqtGuiCoolingProgress"];
    if (!isNull(oldEnergy) && oldEnergy.asInt() == energy
        && !isNull(oldProgress) && oldProgress.asInt() == progress) {
        return;
    }
    map["lqtGuiEnergy"] = energy as IData;
    map["lqtGuiCoolingProgress"] = progress as IData;
    ctrl.customData = data;
    factory.markForUpdateSync();
});

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];

    val LQT_BASE         = 1;
    val LQT_PER_UPGRADE  = 512;
    val LQT_MAX_UPGRADES = 1;
    val LQT_MAX_PARALLEL = LQT_BASE + LQT_PER_UPGRADE * LQT_MAX_UPGRADES;
    val LQTUpg = (isNull(map["LQTparallelUpgrades"]) ? 0 : map["LQTparallelUpgrades"]) as int;
    var LQTMaxPar = LQT_BASE + LQTUpg * LQT_PER_UPGRADE;
    if (LQTMaxPar > LQT_MAX_PARALLEL) {
        LQTMaxPar = LQT_MAX_PARALLEL;
    }

    info += "§b§l❄ 冷却塔";
    val status = (ctrl.isWorking ? "§b工作中" : "§c空闲中") + " §7· 活跃配方 §f" + verxLib.countActiveRecipes(ctrl);
    info += status;
    val cryoStore = lqtReadStore(ctrl, "lqtCryoStore");
    val enderiumStore = lqtReadStore(ctrl, "lqtEnderiumStore");
    info += "§b凛冰储液: §f" + lqtFormatPoints(cryoStore) + " §7/ 10M 点";
    info += "§3极寒末影: §f" + lqtFormatPoints(enderiumStore) + " §7/ 10M 点";
    info += "§e并行升级: §a" + LQTUpg + "§7/1  §b当前并行: §f" + LQTMaxPar + "§7/513";
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});
