#loader crafttweaker reloadable
import mods.ic2.Compressor;
import mods.ic2.MetalFormer;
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

// ================== 热量温度系统 ==================
// 热量范围 0-1000，初始 50（正常）
// 过冷<20 → 2.0x | 偏低20-39 → 1.5x | 正常40-59 → 1.0x | 偏高60-79 → 0.5x | 过热≥880 → 停工
// 通过推进 ActiveMachineRecipe.tick（进度计数）实现单配方变速
//   注意：totalTick 每 tick 会被引擎重算，写它无效（见 heatSystemStart 上方说明）
// 必须同时挂载普通事件和工厂事件，否则工厂线程配方不触发

function getHeat(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();
    return isNull(map["DXGYJGJheat"]) ? 50 : map["DXGYJGJheat"].asInt();
}
function setHeat(ctrl as IMachineController, heat as int) as void {
    var h = heat;
    if (h < 0) {
        h = 0;
    } else if (h > 1000) {
        h = 1000;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    map["DXGYJGJheat"] = h;
    ctrl.customData = data;
}
function getHeatState(heat as int) as string {
    if (heat < 20) {
        return "§9过冷 ⚡2.0x";
    }
    if (heat < 40) {
        return "§a偏低 ↗1.5x";
    }
    if (heat < 60) {
        return "§e正常 →1.0x";
    }
    if (heat < 880) {
        return "§6偏高 ↘0.5x";
    }
    return "§c过热 ✖停工";
}
function getHeatSpeed(heat as int) as double {
    if (heat < 20) {
        return 2.0;
    }
    if (heat < 40) {
        return 1.5;
    }
    if (heat < 60) {
        return 1.0;
    }
    if (heat < 880) {
        return 0.5;
    }
    return 0.0;
}

// 配方启动：清空调速累加器
function heatSystemStart(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    if (ctrl.world.remote) {
        return;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    map["DXGYJGJspeedRemainder"] = 0;
    ctrl.customData = data;
}
// 增加热量并同时推进进度（合并版：一次 customData 读写，取代旧的两个函数）
// [性能补丁] 旧实现每 tick 走 getHeat(读) -> setHeat(读+写) -> getHeat(读) -> 读+写调速余数 = 3 读 2 写，
//   一台机器一 tick 就是 5 次 NBT<->IData 深转；现在合并成 1 读 1 写（-60%）。
//   数值与判定和旧版逐项对齐：
//     · 温度夹取 0..1000；返回值仍是"夹取前的原始热量"（旧 heatSystemAddHeat 就返回未夹值）供 >=880 判定
//     · 调速倍率按"已夹取"温度查表（旧 heatSystemApplySpeed 读到的正是夹取后的值）
//     · 余数 % 1000、进度 -1 抵消引擎自己那次 +1，均保持原样
function heatSystemTick(ctrl as IMachineController, recipe as ActiveMachineRecipe, heatPerTick as int) as int {
    if (ctrl.world.remote) {
        return 0;
    }
    // [性能补丁 2026-11] 原来每条活跃线程每 tick 都 1 读 + 1 写（各自 1 次深转），
    //   4 条加工线程 + 1 条散热线程 = 每 tick 10 次深转。改成 5 tick 一批：
    //   增量按批补偿（heatPerTick * HEAT_BATCH、扣回 HEAT_BATCH tick 的引擎推进），
    //   升温/降温总量与逐 tick 完全一致；代价是过热判定粒度变成 0.25 秒。
    val HEAT_BATCH = 5;
    if (ctrl.ticksExisted % HEAT_BATCH != 0) {
        return -1;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    val heatData = map["DXGYJGJheat"];
    val currentHeat = isNull(heatData) ? 50 : heatData.asInt();
    val heat = currentHeat + heatPerTick * HEAT_BATCH;
    var stored = heat;
    if (stored < 0) {
        stored = 0;
    } else if (stored > 1000) {
        stored = 1000;
    }
    var dirty = isNull(heatData) || stored != currentHeat;
    if (dirty) {
        map["DXGYJGJheat"] = stored;
    }
    if (heat < 880) {
        val speedMilli = ((getHeatSpeed(stored) * 1000.0) + 0.5) as int;
        val remainderData = map["DXGYJGJspeedRemainder"];
        val carried = isNull(remainderData) ? 0 : remainderData as int;
        val accumulated = carried + speedMilli * HEAT_BATCH;
        val remainder = accumulated % 1000;
        if (isNull(remainderData) || remainder != carried) {
            map["DXGYJGJspeedRemainder"] = remainder;
            dirty = true;
        }
        if (dirty) {
            ctrl.customData = data;
        }
        // 两边都是 int => 整数除法，正是这里想要的；减 HEAT_BATCH 抵消引擎这 5 tick 的 +5
        recipe.tick = recipe.tick + (accumulated / 1000) - HEAT_BATCH;
    } else if (dirty) {
        ctrl.customData = data;
    }
    return heat;
}
// 散热专用：一次读改写把温度降 15（旧版 getHeat 读 + setHeat 读+写 = 2 读 1 写）
function heatSystemCool(ctrl as IMachineController) as void {
    if (ctrl.world.remote) {
        return;
    }
    // [性能补丁 2026-11] 与 heatSystemTick 同一批 5 tick，一次降 75（原来每 tick 降 15）
    val HEAT_BATCH = 5;
    if (ctrl.ticksExisted % HEAT_BATCH != 0) {
        return;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    val heatData = map["DXGYJGJheat"];
    val currentHeat = isNull(heatData) ? 50 : heatData.asInt();
    var heat = currentHeat - 15 * HEAT_BATCH;
    if (heat < 0) {
        heat = 0;
    }
    if (isNull(heatData) || heat != currentHeat) {
        map["DXGYJGJheat"] = heat;
        ctrl.customData = data;
    }
}
// 统一挂载温度系统事件（普通+工厂双挂载）
function applyHeatSystem(primer as RecipePrimer, heatPerTick as int) as RecipePrimer {
    return primer
        .addStartHandler(function(event as RecipeStartEvent) {
            heatSystemStart(event.controller, event.activeRecipe);
        })
        .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
            heatSystemStart(event.controller, event.activeRecipe);
        })
        // [性能补丁] 加热与调速合并为一次读写；过热判定仍用"夹取前的原始热量"
        .addPreTickHandler(function(event as RecipeTickEvent) {
            if (heatSystemTick(event.controller, event.activeRecipe, heatPerTick) >= 880) {
                event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
            }
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            if (heatSystemTick(event.controller, event.factoryRecipeThread.activeRecipe, heatPerTick) >= 880) {
                event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
            }
        });
}

//==================大型工业加工机==================
//集成控制器
recipes.remove(<modularmachinery:lx_gyzzj_factory_controller>);
recipes.addShaped("verx_r_32_1", <modularmachinery:lx_gyzzj_factory_controller> * 1, [[<modularmachinery:lx_gyzzj_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

val MACHINE = "lx_gyzzj";          //机器ID
MachineModifier.setMachinePrefix(MACHINE, "§b等级: §33.5");
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b制造"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b切割"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b轧压"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b提取"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b散热"));


// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_gyzzj", "vxp_lx_gyzzj", "DXGYJGJparallelUpgrades", 512, 1, 5120, "大型工业加工机");
	
	MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    val heat = getHeat(ctrl);
    var info as string[] = [];	
    info += "§9╔═══════ §b 加 工 终 端 §9═══════╗";
	    info += "§9════════════════════════";
    info += "§9════════════════════════";	
    info += "§9温度状态: " + getHeatState(heat) + " §7(" + heat + "/1000)";
    val filled = ((heat as double) / 1000.0 * 20.0) as int;
    var heatBar = "";
    for i in 0 .. 20 {
        if (i < filled) {
            heatBar += "§c█";
        } else {
            heatBar += "§7█";
        }
    }
    info += heatBar;
	    info += "§9════════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9════════════════════════";    
    event.extraInfo = verxLib.appendTorchHud(verxParallel.appendHud(info, event.controller, "lx_gyzzj"), event.controller);
});
//线
function lx_gyzzj_4(input as IIngredient, output as IItemStack) {
    var recipeName as string ="lx_gyzzj_4_"+ output.name ;
    var primer = RecipeBuilder.newBuilder(recipeName, "lx_gyzzj", 40)
    .addEnergyPerTickInput(1638).setParallelizeUnaffected(true)
    .addItemInput(input)
    .addInput(<immersiveengineering:mold:4>).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(output * 4)
	    .setThreadName("§b轧压")
    .addRecipeTooltip("§b➡️轧压")
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
});
    applyHeatSystem(primer, 1)
    .setMaxThreads(1)
    .build();
}
lx_gyzzj_4(<thermalfoundation:material:160>, <immersiveengineering:material:2>);
lx_gyzzj_4(<thermalfoundation:material:132>, <immersiveengineering:material:3>);
lx_gyzzj_4(<thermalfoundation:material:320>,<immersiveengineering:material:20>);
lx_gyzzj_4(<thermalfoundation:material:353>,<immersiveengineering:material:21>);
lx_gyzzj_4(<thermalfoundation:material:324>,<immersiveengineering:material:22>);
lx_gyzzj_4(<thermalfoundation:material:352>,<immersiveengineering:material:23>);
lx_gyzzj_4(<contenttweaker:gd3>,<contenttweaker:dx1>);//超导合金线

// ic2 extractor 提取
RecipeAdapter.create(MACHINE, "ic2:extractor")
	.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.2, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
	.addInput(<ic2:te:45>).setChance(0).setParallelizeUnaffected(true)
    .setThreadName("§b提取")
			.addRecipeTooltip("§b➡️提取")
				.setMaxThreads(1)
				.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
})
.addStartHandler(function(event as RecipeStartEvent) {
    heatSystemStart(event.controller, event.activeRecipe);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    heatSystemStart(event.controller, event.activeRecipe);
})
.addPreTickHandler(function(event as RecipeTickEvent) {
    // [性能补丁] 与 applyHeatSystem 相同的合并写法（产热 1/tick）
    if (heatSystemTick(event.controller, event.activeRecipe, 1) >= 880) {
        event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
    }
})
.addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
    // [性能补丁] 与 applyHeatSystem 相同的合并写法（产热 1/tick）
    if (heatSystemTick(event.controller, event.factoryRecipeThread.activeRecipe, 1) >= 880) {
        event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
    }
})
    .build();

// ic2 blockcutter 切割
RecipeAdapter.create(MACHINE, "ic2:blockcutter")
		.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.2, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
	.addInput(<ic2:block_cutting_blade:2>).setChance(0).setParallelizeUnaffected(true)
    .setThreadName("§b切割")
			.addRecipeTooltip("§b➡切割")
				.setMaxThreads(1)
				.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
})
.addStartHandler(function(event as RecipeStartEvent) {
    heatSystemStart(event.controller, event.activeRecipe);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    heatSystemStart(event.controller, event.activeRecipe);
})
.addPreTickHandler(function(event as RecipeTickEvent) {
    // [性能补丁] 与 applyHeatSystem 相同的合并写法（产热 1/tick）
    if (heatSystemTick(event.controller, event.activeRecipe, 1) >= 880) {
        event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
    }
})
.addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
    // [性能补丁] 与 applyHeatSystem 相同的合并写法（产热 1/tick）
    if (heatSystemTick(event.controller, event.factoryRecipeThread.activeRecipe, 1) >= 880) {
        event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
    }
})
    .build();

// ic2 metalformer_rolling 轧压
RecipeAdapter.create(MACHINE, "ic2:metalformer_rolling")
		.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.2, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
	.addInput(<mets:te:13>).setChance(0).setParallelizeUnaffected(true)
    .setThreadName("§b轧压")
	.addRecipeTooltip("§b➡️轧压")
		.setMaxThreads(1)
		.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
})
.addStartHandler(function(event as RecipeStartEvent) {
    heatSystemStart(event.controller, event.activeRecipe);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    heatSystemStart(event.controller, event.activeRecipe);
})
.addPreTickHandler(function(event as RecipeTickEvent) {
    // [性能补丁] 与 applyHeatSystem 相同的合并写法（产热 1/tick）
    if (heatSystemTick(event.controller, event.activeRecipe, 1) >= 880) {
        event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
    }
})
.addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
    // [性能补丁] 与 applyHeatSystem 相同的合并写法（产热 1/tick）
    if (heatSystemTick(event.controller, event.factoryRecipeThread.activeRecipe, 1) >= 880) {
        event.setFailed(false, "§c机器过热！已自动停工，请等待散热冷却。");
    }
})
    .build();

// chaopingst（高功率，产热5）
var chaopingstPrimer = RecipeBuilder.newBuilder("chaopingst", MACHINE,40)
    .addEnergyPerTickInput(400000)
    .addItemInput(<ic2:dust:6>*36)
    .addItemInput(<ore:plateTin>*4)
    .addFluidInput(<liquid:ic2coolant>*1000)
    .addItemInput(<mekanismecoenergistics:morecontrolcircuit>*2)
    .addItemOutput(<ic2:upgrade>*1)
	    .addRecipeTooltip("§b➡️制造")
					    .setThreadName("§b制造")
	.setMaxThreads(1)
	.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
});
applyHeatSystem(chaopingstPrimer, 5).build();

// crafting
var craftingPrimer = RecipeBuilder.newBuilder("crafting", MACHINE,40)
    .addEnergyPerTickInput(16384).setParallelizeUnaffected(true)
    .addItemInput(<ic2:crafting:18> *9)
    .addInput(<immersiveengineering:mold:5>).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<super_solar_panels:crafting:46>)
			.addRecipeTooltip("§b➡️轧压")
			    .setThreadName("§b轧压")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
});
applyHeatSystem(craftingPrimer, 1).build();

// blood_abyss_plate
var bapPrimer = RecipeBuilder.newBuilder("blood_abyss_plate", MACHINE,40)
    .addEnergyPerTickInput(16384).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:blood_abyss_ingot>)
    .addInput(<immersiveengineering:mold>).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<contenttweaker:blood_abyss_plate>)
    .addRecipeTooltip("§b➡️轧压")
.setThreadName("§b轧压")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
});
applyHeatSystem(bapPrimer, 1).build();

// tungsten_plate
var tpPrimer = RecipeBuilder.newBuilder("tungsten_plate", MACHINE,40)
    .addEnergyPerTickInput(16384).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:tungsten>)
    .addInput(<immersiveengineering:mold>).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<contenttweaker:tungsten_plate>)
    .addRecipeTooltip("§b➡️轧压")
				    .setThreadName("§b轧压")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
});
applyHeatSystem(tpPrimer, 1).build();
//末影晶金板
val voidAlloyPrimer = RecipeBuilder.newBuilder("contenttweaker_item49", MACHINE,40)
    .addEnergyPerTickInput(16384).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:item49>)
    .addInput(<immersiveengineering:mold>).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<contenttweaker:item53>)
    .addRecipeTooltip("§b➡️轧压")
				    .setThreadName("§b轧压")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_gyzzj");
});
applyHeatSystem(voidAlloyPrimer, 1).build();

// ================== 散热系统（独立线程） ==================
// 持续消耗冷冷却液，产出热冷却液，每 tick 降低 15 点热量（= 每 mB 冷却液降 15）
// 配方周期 2 tick、每 tick 抽 1 mB ⇒ 每 2 tick 消耗 2 mB、降温 30 点
// 温度 ≤5 时自动停止散热
RecipeBuilder.newBuilder("DXGYJGJ_cooling", MACHINE, 2)
    .addEnergyPerTickInput(50)
    .addFluidPerTickInput(<liquid:ic2coolant> * 1)      //1 mB/tick × 2 tick = 每 2 tick 2 mB
    .addFluidPerTickOutput(<liquid:ic2hot_coolant> * 1)
    .setThreadName("§b散热")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (getHeat(event.controller) <= 5) {
            event.setFailed("温度已足够低，无需散热");
        }
    })
    // [性能补丁] 降温改成一次读改写（数值不变：每 tick 降 15，2t 周期共 30）
    .addPreTickHandler(function(event as RecipeTickEvent) {
        heatSystemCool(event.controller);
    })
    .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
        heatSystemCool(event.controller);
    })
    .addRecipeTooltip("§b➡️散热系统")
    .addRecipeTooltip("§7消耗冷却液降低机器温度")
    .addRecipeTooltip("§7每 2 tick 消耗 2mB 冷却液，降温 30 点")
    .addRecipeTooltip("§7每 mB 冷却液降温 15 点")
    .addRecipeTooltip("§7温度过低时自动停止")
    .setParallelized(false)
    .build();
//IC2压缩机-碳立方
mods.ic2.Compressor.addRecipe(
<contenttweaker:lf2>,      // [输出] 压缩后的物品
<super_solar_panels:crafting:46>       // [输入] 要压缩的材料
);
//IC2金属成型机-末影晶金板
mods.ic2.MetalFormer.addRollingRecipe(
<contenttweaker:item53> ,      // [输出] 辊压后的物品
<contenttweaker:item49>      // [输入] 要辊压的材料
);
//IC2压缩机-模块化板
mods.ic2.Compressor.addRecipe(
<contenttweaker:item51>,      // [输出] 压缩后的物品
<modularmachinery:blockcasing:4>       // [输入] 要压缩的材料
);
//IC2金属成型机-注血深渊板
mods.ic2.MetalFormer.addRollingRecipe(
<contenttweaker:blood_abyss_plate> ,      // [输出] 辊压后的物品
<contenttweaker:blood_abyss_ingot>      // [输入] 要辊压的材料
);
//IC2金属成型机-钨钢板
mods.ic2.MetalFormer.addRollingRecipe(
<contenttweaker:tungsten_plate> ,      // [输出] 辊压后的物品
<contenttweaker:tungsten>      // [输入] 要辊压的材料
);
//IC2金属成型机-暗影板
mods.ic2.MetalFormer.addRollingRecipe(
<contenttweaker:item54> ,      // [输出] 辊压后的物品
<extrabotany:blockshadowium>      // [输入] 要辊压的材料
);
//IC2金属成型机-光子板
mods.ic2.MetalFormer.addRollingRecipe(
<contenttweaker:item55> ,      // [输出] 辊压后的物品
<extrabotany:blockphotonium>    // [输入] 要辊压的材料
);
//MEK富集仓-祖母绿
mods.mekanism.enrichment.addRecipe(<actuallyadditions:item_dust:3>, <mekanismecoenergistics:morecompressed:1>);//添加配方：输入，输出