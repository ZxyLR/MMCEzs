#loader crafttweaker reloadable

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;

import mods.modularmachinery.Sync;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MMEvents;

import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.MachineStructureUpdateEvent;
import mods.emcadapter.RecipeAdapter;

import mods.modularmachinery.SmartInterfaceUpdateEvent;
import mods.modularmachinery.SmartInterfaceData;
import mods.modularmachinery.SmartInterfaceType;

import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.data.IData;
import crafttweaker.world.IWorld;
import crafttweaker.world.IBlockPos;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.WeightedItemStack;
import crafttweaker.item.IWeightedIngredient;

import mod.mekanism.gas.IGasStack;
import mods.botania.RuneAltar;

var recipeCounter = 1;
var counter = 0;

// ===================== 并行系统 =====================
// 机械并行 = 结构并行控制器（玩家放置，1 个并行仓）+ 并行安装（每次 +512，最多 1 次）
static MEK_MAX_PARALLEL as int = 1024;
static MEK_INSTALL_PARALLEL as int = 512;

MachineModifier.setMaxParallelism("mekFactory", 1024);

// ---------- 核心线程 ----------
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("材料制作线程"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("合金制作线程"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("化工线程"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("压缩线程1"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("压缩线程2"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("压缩线程3"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("压缩线程4"));
MachineModifier.addCoreThread("mekFactory", FactoryRecipeThread.createCoreThread("并行安装线程"));

// ---------- 结构扫描：统计并行控制器 ----------
MMEvents.onStructureUpdate("mekFactory", function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();

    map["pc0"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller>);       // 4
    map["pc1"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:1>);     // 16
    map["pc2"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:2>);     // 64
    map["pc3"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:3>);     // 256
    map["pc4"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:4>);     // 512

    if (isNull(map["mekBonusParallel"])) {
        map["mekBonusParallel"] = 0;
    }

    c.customData = dat;
});

// ---------- 并行计算：模块并行 + 安装并行 ----------
function calcMekParallel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();

    val pc0 = (isNull(map["pc0"]) ? 0 : map["pc0"]) as int;
    val pc1 = (isNull(map["pc1"]) ? 0 : map["pc1"]) as int;
    val pc2 = (isNull(map["pc2"]) ? 0 : map["pc2"]) as int;
    val pc3 = (isNull(map["pc3"]) ? 0 : map["pc3"]) as int;
    val pc4 = (isNull(map["pc4"]) ? 0 : map["pc4"]) as int;
    val bonus = (isNull(map["mekBonusParallel"]) ? 0 : map["mekBonusParallel"]) as int;

    var parallel = pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512 + bonus * MEK_INSTALL_PARALLEL;
    if (parallel < 1) {
        parallel = 1;
    }
    if (parallel > MEK_MAX_PARALLEL) {
        parallel = MEK_MAX_PARALLEL;
    }
    return parallel;
}

function syncMekParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    verxParallel.syncCustom(ctrl, recipe, calcMekParallel(ctrl));
}

// ---------- 控制器 UI ----------
MMEvents.onControllerGUIRender("mekFactory", function(e as ControllerGUIRenderEvent) {
    val d = D(e.controller.customData);

    val pc0 = d.getInt("pc0", 0);
    val pc1 = d.getInt("pc1", 0);
    val pc2 = d.getInt("pc2", 0);
    val pc3 = d.getInt("pc3", 0);
    val pc4 = d.getInt("pc4", 0);
    val bonus = d.getInt("mekBonusParallel", 0);

    var moduleParallel = pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512;
    var parallel = moduleParallel + bonus * MEK_INSTALL_PARALLEL;
    if (parallel < 1) {
        parallel = 1;
    }
    if (parallel > MEK_MAX_PARALLEL) {
        parallel = MEK_MAX_PARALLEL;
    }

    var info as string[] = [
        "§8╔══════ §b通 用 机 械 工 厂 §8══════╗",
        "§7═══════════════════════",
        "§e ⋙ 模块并行⇛ §f" + moduleParallel,
        "§e ⋙ 并行安装⇛ §f" + bonus + "§7/1",
        "§7═══════════════════════",
        "§b ⋙ 当前最大并行⇛ §a" + parallel + "§7/§a" + MEK_MAX_PARALLEL,
        "§2 ⋙ 核心线程⇛ §e材料 §7/§6合金 §7/§b化工 §7/§a压缩1-4 §7/§d安装"
    ];
    e.extraInfo = verxLib.appendDiagAndTorchHud(info, e.controller, true);
});

// ---------- 并行安装配方（每次 +512，最多 1 次） ----------
RecipeBuilder.newBuilder("mekfactory_parallel_upgrade", "mekFactory", 1)
    .setParallelized(false)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        val bonus = (isNull(map["mekBonusParallel"]) ? 0 : map["mekBonusParallel"]) as int;
        if (bonus >= 1) {
            event.setFailed("§c并行安装已达上限（1 次）！");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map  = data.asMap();
        var bonus = (isNull(map["mekBonusParallel"]) ? 0 : map["mekBonusParallel"]) as int;
        map["mekBonusParallel"] = bonus + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .setThreadName("并行安装线程")
    .addRecipeTooltip("§e+512 并行，限 1 次")
    .addRecipeTooltip("§7⇛ §d§l并行安装线程")
    .build();

// ===================== 材料制作线程 =====================
//钢锭
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(2800)
    .addInputs([<ore:ingotIron>*8, <mekanism:compressedcarbon>])
    .addOutputs(<ore:ingotSteel>*8)
    .setThreadName("材料制作线程")
    .addRecipeTooltip("§7⇛ §e材料制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//强化黑曜石粉
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(2800)
    .addInputs([<minecraft:obsidian>*2, <mekanism:compresseddiamond>])
    .addOutputs(<mekanism:otherdust:5>*8)
    .setThreadName("材料制作线程")
    .addRecipeTooltip("§7⇛ §e材料制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//强化黑曜石锭
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(2800)
    .addInputs([<mekanism:ingot:1>, <mekanism:otherdust:5>])
    .addOutputs(<mekanism:ingot:0>)
    .setThreadName("材料制作线程")
    .addRecipeTooltip("§7⇛ §e材料制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//赛特斯粉
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<ore:crystalPureCertusQuartz>)
    .addOutputs(<appliedenergistics2:material:2>)
    .setThreadName("材料制作线程")
    .addRecipeTooltip("§7⇛ §e材料制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

// ===================== 合金制作线程 =====================
//富集合金
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(2800)
    .addInputs([<minecraft:iron_ingot>*8, <mekanism:compressedredstone>])
    .addOutputs(<mekanism:enrichedalloy>*8)
    .setThreadName("合金制作线程")
    .addRecipeTooltip("§7⇛ §6合金制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//强化合金
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(2800)
    .addInputs([<mekanism:enrichedalloy>*8, <mekanism:compresseddiamond>])
    .addOutputs(<mekanism:reinforcedalloy>*8)
    .setThreadName("合金制作线程")
    .addRecipeTooltip("§7⇛ §6合金制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//原子合金
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(2800)
    .addInputs([<mekanism:reinforcedalloy>*8, <mekanism:compressedobsidian>])
    .addOutputs(<mekanism:atomicalloy>*8)
    .setThreadName("合金制作线程")
    .addRecipeTooltip("§7⇛ §6合金制作线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

// ===================== 化工线程 =====================
//高密度聚乙烯颗粒
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(40000)
    .addInputs(<mekanism:substrate>)
    .addFluidInput(<liquid:liquidethene>*50)
    .addGasInput(<gas:oxygen>*10)
    .addGasOutput(<gas:oxygen>*5)
    .addOutputs(<mekanism:hdpe_pellet>)
    .setThreadName("化工线程")
    .addRecipeTooltip("§7⇛ §b化工线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//营养糊剂
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(4000)
    .addInputs(<mekanism:machineblock3:10>).setChance(0)
    .addGasOutput(<gas:nutritionalpaste>*100)
    .setThreadName("化工线程")
    .addRecipeTooltip("§7⇛ §b化工线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//营养液
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(4000)
    .addGasInputs([<gas:nutritionalpaste> * 100, <gas:oxygenenrichedwater> * 100])
    .addGasOutput(<gas:nutrientsolution>*100)
    .setThreadName("化工线程")
    .addRecipeTooltip("§7⇛ §b化工线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

// ===================== 压缩线程1 =====================
//压缩煤炭
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<minecraft:coal>)
    .addOutputs(<mekanism:compressedcarbon>)
    .setThreadName("压缩线程1")
    .addRecipeTooltip("§7⇛ §a压缩线程1")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩红石
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<minecraft:redstone>)
    .addOutputs(<mekanism:compressedredstone>)
    .setThreadName("压缩线程1")
    .addRecipeTooltip("§7⇛ §a压缩线程1")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩钻石
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<ore:gemDiamond>)
    .addOutputs(<mekanism:compresseddiamond>)
    .setThreadName("压缩线程1")
    .addRecipeTooltip("§7⇛ §a压缩线程1")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩黑曜石
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<mekanism:otherdust:5>)
    .addOutputs(<mekanism:compressedobsidian>)
    .setThreadName("压缩线程1")
    .addRecipeTooltip("§7⇛ §a压缩线程1")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
//压缩龙素
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<draconicevolution:infused_obsidian>)
    .addOutputs(<contenttweaker:item212>)
    .setThreadName("压缩线程1")
    .addRecipeTooltip("§7⇛ §a压缩线程1")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
// ===================== 压缩线程2 =====================
//压缩金
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<ore:dustGold>)
    .addOutputs(<mekanismecoenergistics:morecompressed:3>)
    .setThreadName("压缩线程2")
    .addRecipeTooltip("§7⇛ §2压缩线程2")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩萤石
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<mekanismecoenergistics:moreingot>)
    .addOutputs(<mekanismecoenergistics:morecompressed:2>)
    .setThreadName("压缩线程2")
    .addRecipeTooltip("§7⇛ §2压缩线程2")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
//压缩觉醒龙素
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<draconicevolution:draconic_ingot>)
    .addOutputs(<contenttweaker:item211>)
    .setThreadName("压缩线程1")
    .addRecipeTooltip("§7⇛ §a压缩线程1")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
// ===================== 压缩线程3 =====================
//压缩铱
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(20000)
    .addInput(<ore:ingotIridium>)
    .addOutputs(<mekanismecoenergistics:morecompressed:6>)
    .setThreadName("压缩线程3")
    .addRecipeTooltip("§7⇛ §3压缩线程3")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩铀
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<ore:ingotUranium>)
    .addOutputs(<mekanismecoenergistics:morecompressed:5>)
    .setThreadName("压缩线程3")
    .addRecipeTooltip("§7⇛ §3压缩线程3")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩钛
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<ore:ingotTitanium>)
    .addOutputs(<mekanismecoenergistics:morecompressed:4>)
    .setThreadName("压缩线程3")
    .addRecipeTooltip("§7⇛ §3压缩线程3")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
//压缩灵宝
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(10000)
    .addInput(<thaumictinkerer:kamiresource:3>)
    .addOutputs(<contenttweaker:item213>)
    .setThreadName("压缩线程3")
    .addRecipeTooltip("§7⇛ §3压缩线程3")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
// ===================== 压缩线程4 =====================
//压缩水晶
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(200000)
    .addInput(<avaritia:resource:1>)
    .addOutputs(<mekanismecoenergistics:compressedavaritia>)
    .setThreadName("压缩线程4")
    .addRecipeTooltip("§7⇛ §d压缩线程4")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;

//压缩中子素
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(1200000)
    .addInput(<avaritia:resource:4>)
    .addOutputs(<mekanismecoenergistics:compressedavaritia:1>)
    .setThreadName("压缩线程4")
    .addRecipeTooltip("§7⇛ §d压缩线程4")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
//压缩星辉
RecipeBuilder.newBuilder("mekFactory" + counter, "mekFactory", 20, recipeCounter)
    .addEnergyPerTickInput(200000)
    .addInputs(<astralsorcery:itemcraftingcomponent:2>,<astralsorcery:itemcraftingcomponent:4>)
    .addOutputs(<contenttweaker:item210>)
    .setThreadName("压缩线程4")
    .addRecipeTooltip("§7⇛ §d压缩线程4")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekParallel(event.controller, event.activeRecipe);
    })
    .build();
recipeCounter += 1;
counter += 1;
