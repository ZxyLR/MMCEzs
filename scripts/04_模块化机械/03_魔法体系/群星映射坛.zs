#loader crafttweaker reloadable
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;  
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.SmartInterfaceType;//智数接口
import mods.modularmachinery.IngredientArrayBuilder;//权重产出
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.astralsorcery.Altar;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeThread;

//集成控制器
recipes.remove(<modularmachinery:lx_qxyst_factory_controller>);
recipes.addShaped("verx_r_42_1", <modularmachinery:lx_qxyst_factory_controller> * 1, [[<modularmachinery:lx_qxyst_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

//群星映射台
mods.astralsorcery.Altar.addTraitAltarRecipe("kjxjxhf:shaped/internal/altar/seemsalotforjusttnt", <modularmachinery:lx_qxyst_controller>, 6000, 200, [
	null, <packagedastral:constellation_focus>, null,
	null, <astralsorcery:blockmapdrawingtable>, null, 
	null, <astralsorcery:blockattunementaltar>, null,
	null, null, null, null,
	<contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, 
	null, null, null, null,
	//Outer Items, indices 25+
	<astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>
],
"astralsorcery.constellation.octans");
//==================群星映射坛==================

// ===================== 并行升级配置 =====================
// 基础并行 1 ⇒ 1 + 511×1 = 最大并行 512
val QXYST_BASE         = 1;
val QXYST_PER_UPGRADE  = 1;
val QXYST_MAX_UPGRADES = 511;
val QXYST_STARLIGHT_CAP = 10000000;
val QXYST_CHARGE_AMOUNT = 320000;
val QXYST_MAX_PARALLEL = QXYST_BASE + QXYST_PER_UPGRADE * QXYST_MAX_UPGRADES;

// ===================== 并行同步函数 =====================
function syncParallel_qxyst(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    val QXYST_BASE         = 1;
    val QXYST_PER_UPGRADE  = 1;
    val QXYST_MAX_UPGRADES = 511;
    val QXYST_MAX_PARALLEL = QXYST_BASE + QXYST_PER_UPGRADE * QXYST_MAX_UPGRADES;

    val data = ctrl.customData;
    val map = data.asMap();
    var upgrades = (isNull(map["QXYSTparallelUpgrades"]) ? 0 : map["QXYSTparallelUpgrades"]) as int;
    var newParallel = QXYST_BASE + upgrades * QXYST_PER_UPGRADE;
    if (newParallel > QXYST_MAX_PARALLEL) {
        newParallel = QXYST_MAX_PARALLEL;
    }
    verxParallel.syncCustom(ctrl, recipe, newParallel);
}

// 带单配方上限的并行同步函数
function syncParallelUpgradeWithCap(ctrl as IMachineController, recipe as ActiveMachineRecipe, recipeCap as int) as void {
    val QXYST_BASE         = 1;
    val QXYST_PER_UPGRADE  = 1;
    val QXYST_MAX_UPGRADES = 511;
    val QXYST_MAX_PARALLEL = QXYST_BASE + QXYST_PER_UPGRADE * QXYST_MAX_UPGRADES;

    val data = ctrl.customData;
    val map = data.asMap();
    var upgrades = (isNull(map["QXYSTparallelUpgrades"]) ? 0 : map["QXYSTparallelUpgrades"]) as int;
    var newParallel = QXYST_BASE + upgrades * QXYST_PER_UPGRADE;
    if (newParallel > QXYST_MAX_PARALLEL) {
        newParallel = QXYST_MAX_PARALLEL;
    }
    newParallel = verxParallel.getSharedFromDesired(ctrl, newParallel);
    if (recipeCap > 0 && newParallel > recipeCap) {
        newParallel = recipeCap;
    }
    verxParallel.syncRecipeLimit(recipe, newParallel);
}

function syncParallelWithStarlight(event as RecipeCheckEvent, costPerParallel as int) as void {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    val pool = (isNull(map["starlightPool"]) ? 0 : map["starlightPool"]) as int;
    if (pool < costPerParallel) {
        event.setFailed("§c虚拟星能不足！需要 " + costPerParallel + "，当前 " + pool);
        return;
    }
    val recipe = event.activeRecipe;
    syncParallel_qxyst(ctrl, recipe);
    val upgradedParallel = recipe.maxParallelism;
    val affordable = pool / costPerParallel;
    val effective = upgradedParallel > affordable ? affordable : upgradedParallel;
    verxParallel.syncRecipeLimit(recipe, effective);
    
}

function consumeStarlightPool(ctrl as IMachineController, recipe as ActiveMachineRecipe, costPerParallel as int) as void {
    var parallel = isNull(recipe) ? 1 : recipe.parallelism;
    if (parallel < 1) {
        parallel = 1;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    val pool = (isNull(map["starlightPool"]) ? 0 : map["starlightPool"]) as int;
    val remaining = pool - parallel * costPerParallel;
    map["starlightPool"] = remaining < 0 ? 0 : remaining;
    ctrl.customData = data;
}

function chargeStarlightPool(ctrl as IMachineController) as void {
    val QXYST_STARLIGHT_CAP = 10000000;
    val QXYST_CHARGE_AMOUNT = 320000;
    val data = ctrl.customData;
    val map = data.asMap();
    val pool = (isNull(map["starlightPool"]) ? 0 : map["starlightPool"]) as int;
    val charged = pool + QXYST_CHARGE_AMOUNT;
    map["starlightPool"] = charged > QXYST_STARLIGHT_CAP ? QXYST_STARLIGHT_CAP : charged;
    ctrl.customData = data;
}

val MACHINE = "lx_qxyst";          //机器ID
var counter = 0;

MachineModifier.setMaxThreads(MACHINE, 12);
MachineModifier.setMachinePrefix(MACHINE, "§b等级: §33.5");
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 群星映射坛 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    val QXYST_BASE         = 1;
    val QXYST_PER_UPGRADE  = 1;
    val QXYST_MAX_UPGRADES = 511;
    val QXYST_MAX_PARALLEL = QXYST_BASE + QXYST_PER_UPGRADE * QXYST_MAX_UPGRADES;
    var QXYSTUpg = (isNull(map["QXYSTparallelUpgrades"]) ? 0 : map["QXYSTparallelUpgrades"]) as int;
    var QXYSTMaxPar = QXYST_BASE + QXYSTUpg * QXYST_PER_UPGRADE;
    if (QXYSTMaxPar > QXYST_MAX_PARALLEL) {
        QXYSTMaxPar = QXYST_MAX_PARALLEL;
    }
    info += "§e并行升级数量: §a" + QXYSTUpg + "§r / " + QXYST_MAX_UPGRADES;
    info += "§e当前最大并行数: §b" + QXYSTMaxPar + "§r / " + QXYST_MAX_PARALLEL;
    val pool = (isNull(map["starlightPool"]) ? 0 : map["starlightPool"]) as int;
    info += "§b虚拟星能: §f" + pool + " §7/ 10000000";
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("星能汇聚").addRecipe("qxyst_starlight_charge"));

RecipeBuilder.newBuilder("qxyst_starlight_charge", MACHINE, 20)
    .addStarlightInput(2000)
    .setParallelized(false)
    .setThreadName("星能汇聚")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val map = event.controller.customData.asMap();
        val pool = (isNull(map["starlightPool"]) ? 0 : map["starlightPool"]) as int;
        if (pool >= 10000000) {
            event.setFailed("§b虚拟星能储库已满（10,000,000）");
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        chargeStarlightPool(event.controller);
    })
    .addStartHandler(function(event as RecipeStartEvent) {
        chargeStarlightPool(event.controller);
    })
    .addRecipeTooltip("§b固定汇聚速率：§e16,000 /t §7（每 20 tick +320,000 虚拟星能，上限 1,000 万）")
    .build();

//星辉灿芒之星
RecipeBuilder.newBuilder("qxyst24", MACHINE, 20)
.addInputs([<astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.discidia"}}),
<astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.armara"}}),
<astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.vicio"}}),
<astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.evorsio"}}),
<astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.aevitas"}}),
<contenttweaker:bs1>,<minecraft:nether_star>
])
.addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>*500)
.addCatalystInput(<packagedastral:constellation_focus>,
    ["§e星座之力使产出翻倍。"],
    [
        RecipeModifierBuilder.create("modularmachinery:item", "output", 2, 1, false).build()
    ]).setChance(0)
.addItemOutput(<contenttweaker:item4>)
 
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallelWithStarlight(event, 10000);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    consumeStarlightPool(event.controller, event.activeRecipe, 10000);
})
.addStartHandler(function(event as RecipeStartEvent) {
    consumeStarlightPool(event.controller, event.activeRecipe, 10000);
})
.addRecipeTooltip("§b虚拟星能消耗: §f" + 10000 + " / 次（按实际并行自动调整并扣除）")
.build();
//星芒图录
RecipeBuilder.newBuilder("lx_qxyst" + counter, MACHINE, 20)
.addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>*50)
.addItemInput(<contenttweaker:zw4> *2)
.addItemInput(<astralsorcery:itemtunedrockcrystal>)
.addItemInput(<minecraft:feather>)
.addItemInput(<astralsorcery:itemcraftingcomponent:5>)
.addItemInput(<astralsorcery:itemcraftingcomponent:4> *2)
.addCatalystInput(<packagedastral:constellation_focus>,
    ["§e星座之力使产出翻倍。"],
    [
        RecipeModifierBuilder.create("modularmachinery:item", "output", 2, 1, false).build()
    ]).setChance(0)
.addItemOutput(<contenttweaker:starlight_tome>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallelWithStarlight(event, 10000);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    consumeStarlightPool(event.controller, event.activeRecipe, 10000);
})
.addStartHandler(function(event as RecipeStartEvent) {
    consumeStarlightPool(event.controller, event.activeRecipe, 10000);
})
.addRecipeTooltip("§b虚拟星能消耗: §f" + 10000 + " / 次（按实际并行自动调整并扣除）")
.build();
counter += 1;

RecipeBuilder.newBuilder("lx_qxyst" + counter, MACHINE, 20)
.addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>*50) 
.addInputs([<contenttweaker:starlight_tome>*2,<contenttweaker:pcb3>,<contenttweaker:dlb5>*2])
.addOutput(<contenttweaker:dlb4>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallelWithStarlight(event, 2500);
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    consumeStarlightPool(event.controller, event.activeRecipe, 2500);
})
.addStartHandler(function(event as RecipeStartEvent) {
    consumeStarlightPool(event.controller, event.activeRecipe, 2500);
})
.addRecipeTooltip("§b虚拟星能消耗: §f" + 2500 + " / 次（按实际并行自动调整并扣除）")
.build();
counter += 1;

//共鸣水晶蓝水晶
RecipeBuilder.newBuilder("qxyst2_2", MACHINE, 900)
.addItemInput(<astralsorcery:itemcelestialcrystal>)//蓝水晶
.addItemInput(<packagedastral:constellation_focus>).setChance(0).setParallelizeUnaffected(true)
.addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>*5)
.setTime(16000, 22000)//时间
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.discidia", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//攻烈
        .addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.armara", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//遁甲
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.vicio", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//虚御
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.aevitas", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//生息
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.evorsio", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//解离
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.lucerna", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//圣芒
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.mineralis", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.05)//晶金
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.horologium", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.01)//时钟
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.octans", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//南极
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.bootes", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//牧夫
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.fornax", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//天炉
		.addIngredient(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.pelotrio", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.04)//唤生
		
)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallelUpgradeWithCap(event.controller, event.activeRecipe, 20);
})
.addRecipeTooltip("§e该配方最大并行上限：§b20")
.build();
//共鸣水晶
RecipeBuilder.newBuilder("qxyst2_3", MACHINE, 600)
.addItemInput(<astralsorcery:itemrockcrystalsimple>)//水晶
.addItemInput(<packagedastral:constellation_focus>).setChance(0).setParallelizeUnaffected(true)
.addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>*5)
.setTime(16000, 22000)//时间
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.discidia", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//攻烈
        .addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.armara", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//遁甲
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.vicio", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//虚御
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.aevitas", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.15)//生息
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.evorsio", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//解离
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.lucerna", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//圣芒
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.mineralis", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.05)//晶金
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.horologium", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.01)//时钟
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.octans", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//南极
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.bootes", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//牧夫
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.fornax", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.06)//天炉
		.addIngredient(<astralsorcery:itemtunedrockcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.pelotrio", crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})).setChance(0.04)//唤生
		
)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallelUpgradeWithCap(event.controller, event.activeRecipe, 20);
})
.addRecipeTooltip("§e该配方最大并行上限：§b20")
.build();
//罗盘
mods.astralsorcery.Altar.addTraitAltarRecipe("kjzjxhmf:shaped/internal/altar/starlightlp", <novaeng_core:horologium_compass>, 6000, 200, [
    <astralsorcery:iteminfusedglass>,<contenttweaker:item4>,<astralsorcery:iteminfusedglass>,
    <contenttweaker:item4>,<twilightforest:moon_dial>,<contenttweaker:item4>, 
    <astralsorcery:iteminfusedglass>,<contenttweaker:item4>,<astralsorcery:iteminfusedglass>,
	null, null, null, null,
	<contenttweaker:zw4>, <contenttweaker:zw4>, <contenttweaker:zw4>, <contenttweaker:zw4>, <contenttweaker:zw4>, <contenttweaker:zw4>, <contenttweaker:zw4>, <contenttweaker:zw4>, 
	null, null, null, null,
	<astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>
],
"astralsorcery.constellation.octans");
//灿芒之星
val bs = <contenttweaker:bs1>;
val jl = <astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.discidia"}});
val fg = <astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.evorsio"}});
val dj = <astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.armara"}});
val yx = <astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.vicio"}});
val sx = <astralsorcery:itemshiftingstar>.withTag({astralsorcery: {starAttunement: "astralsorcery.constellation.aevitas"}});
mods.astralsorcery.Altar.addTraitAltarRecipe("kjzjxhmf:shaped/internal/altar/starlightcmzx", <contenttweaker:item4>, 6000, 200, [
    bs,yx,bs,
    jl,dj,sx, 
    bs,fg,bs,
    null,null,null,null,
    <astralsorcery:itemusabledust>,<astralsorcery:itemusabledust>,<astralsorcery:itemusabledust>,
	<astralsorcery:itemusabledust>,<astralsorcery:itemusabledust>,<astralsorcery:itemusabledust>,
	<astralsorcery:itemusabledust>,<astralsorcery:itemusabledust>, 
    null, null, null, null,
    <appliedenergistics2:material:45>,<mekanismecoenergistics:moredust:2>,<appliedenergistics2:material:45>,
	<mekanismecoenergistics:moredust:2>,<appliedenergistics2:material:45>,<mekanismecoenergistics:moredust:2>,
	<appliedenergistics2:material:45>,<mekanismecoenergistics:moredust:2>],
"astralsorcery.constellation.lucerna");

// 暝辉尘
recipes.addShaped("verx_r_42_2", <contenttweaker:zw4> * 1, [[<astralsorcery:itemusabledust:0>, <astralsorcery:itemcraftingcomponent:2>, <astralsorcery:itemusabledust:1>], [<astralsorcery:itemcraftingcomponent:2>, <extrabotany:material:4>, <astralsorcery:itemcraftingcomponent:2>],[<astralsorcery:itemusabledust:0>, <astralsorcery:itemcraftingcomponent:2>, <astralsorcery:itemusabledust:1>]]);

//星辉图录
mods.astralsorcery.Altar.addAttunementAltarRecipe("kjxjxhf:shaped/internal/altar/iguessmarble", <contenttweaker:starlight_tome>, 2000, 200, [
            <contenttweaker:zw4>, <astralsorcery:itemtunedrockcrystal>, <contenttweaker:zw4>,
            <astralsorcery:itemcraftingcomponent:4>, <astraladditions:block_starmetal>, <minecraft:feather>,
            <contenttweaker:zw4>, <astralsorcery:itemcraftingcomponent:5>, <contenttweaker:zw4>,
			
<astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>]);
// 星能发散仓
recipes.remove(<modularmachinery:blockstarlightprovideroutput>);
recipes.addShaped("verx_r_42_3", <modularmachinery:blockstarlightprovideroutput> * 1, [[<astralsorcery:itemrockcrystalsimple:0>, <astralsorcery:itemrockcrystalsimple:0>, <astralsorcery:itemrockcrystalsimple:0>], [<astralsorcery:itemrockcrystalsimple:0>, <modularmachinery:blockstarlightproviderinput>, <astralsorcery:itemrockcrystalsimple:0>],[<astralsorcery:itemrockcrystalsimple:0>, <astralsorcery:itemrockcrystalsimple:0>, <astralsorcery:itemrockcrystalsimple:0>]]);

//星能聚集仓
mods.astralsorcery.Altar.addAttunementAltarRecipe("kjxjxhf:shaped/internal/altar/xhjnc", <modularmachinery:blockstarlightproviderinput>, 2000, 200, [
            <contenttweaker:zw4>, <astralsorcery:itemcraftingcomponent:3>, <contenttweaker:zw4>,
            <modularmachinery:blockcasing:4>, <astralsorcery:itemskyresonator>, <modularmachinery:blockcasing:4>,
            <contenttweaker:zw4>, <modularmachinery:blockcasing:4>, <contenttweaker:zw4>,
			
<astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>]);
//基础星辉输入仓
mods.astralsorcery.Altar.addAttunementAltarRecipe("kjxjxhf:shaped/internal/altar/jcxhsrc", <gugu-utils:starlightinputhatch>, 2000, 200, [
            <contenttweaker:zw4>, <astralsorcery:itemshiftingstar>, <contenttweaker:zw4>,
            <modularmachinery:blockcasing:4>, <modularmachinery:blockstarlightproviderinput>, <modularmachinery:blockcasing:4>,
            <contenttweaker:zw4>, <modularmachinery:blockcasing:4>, <contenttweaker:zw4>,
			
<astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>]);
//五彩星辉输入仓
mods.astralsorcery.Altar.addAttunementAltarRecipe("kjxjxhf:shaped/internal/altar/wcxhsrc", <gugu-utils:starlightinputhatch:1>, 2000, 200, [
            <contenttweaker:zw4>, <astralsorcery:itemshiftingstar>, <contenttweaker:zw4>,
            <contenttweaker:jdb2>, <gugu-utils:starlightinputhatch>, <contenttweaker:jdb2>,
            <contenttweaker:zw4>, <contenttweaker:jdb2>, <contenttweaker:zw4>,
			
<astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>, <astralsorcery:itemrockcrystalsimple>]);
//闪耀星辉输入仓
mods.astralsorcery.Altar.addTraitAltarRecipe("kjxjxhf:shaped/internal/altar/syxhsrc", <gugu-utils:starlightinputhatch:2>, 5000, 200, [
    <contenttweaker:item4>,<contenttweaker:item4>,<contenttweaker:item4>,
    <contenttweaker:item4>,<gugu-utils:starlightinputhatch:1>,<contenttweaker:item4>, 
    <contenttweaker:item4>,<contenttweaker:item4>,<contenttweaker:item4>,
    <astralsorcery:itemtunedcelestialcrystal>,<astralsorcery:itemtunedcelestialcrystal>,<astralsorcery:itemtunedcelestialcrystal>,<astralsorcery:itemtunedcelestialcrystal>,
    <contenttweaker:zw4>,<contenttweaker:zw4>,<contenttweaker:zw4>,
	<contenttweaker:zw4>,<contenttweaker:zw4>,<contenttweaker:zw4>,
	<contenttweaker:zw4>,<contenttweaker:zw4>, 
    <astralsorcery:itemtunedcelestialcrystal>, <astralsorcery:itemtunedcelestialcrystal>, <astralsorcery:itemtunedcelestialcrystal>, <astralsorcery:itemtunedcelestialcrystal>,
	<astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>,
	<astralsorcery:itemusabledust:1>, <astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>,
	<astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemusabledust:1>],
"astralsorcery.constellation.lucerna");


// 宝石
recipes.remove(<contenttweaker:bs1>);
recipes.addShaped("verx_r_42_4", <contenttweaker:bs1> * 1, [[<minecraft:redstone>, <appliedenergistics2:material:45>, <appliedenergistics2:material:46>], [<astralsorcery:itemcraftingcomponent:4>, <contenttweaker:zw4>, <mekanismecoenergistics:dustavaritia:1>],[<bloodarsenal:base_item:2>, <mekanismecoenergistics:dustavaritia:0>, <nuclearcraft:compound:8>]]);

// 机械星辉圣殿集成控制器
RecipeBuilder.newBuilder("qxyst_starlight_sanctum_ctrl", MACHINE, 200)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight> * 500)
    .addInputs([
        <contenttweaker:item4> * 16,
        <contenttweaker:starlight_tome> * 16,
        <gugu-utils:starlightinputhatch:2> * 4,
        <modularmachinery:blockconstellationprovider> * 1,
        <contenttweaker:casing4> * 8,
        <contenttweaker:dlb4> * 8,
        <packagedastral:constellation_focus> * 4
    ])
    .addItemOutput(<modularmachinery:lx_zzzs_factory_controller> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallelWithStarlight(event, 10000);
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        consumeStarlightPool(event.controller, event.activeRecipe, 10000);
    })
    .addStartHandler(function(event as RecipeStartEvent) {
        consumeStarlightPool(event.controller, event.activeRecipe, 10000);
    })
    .addRecipeTooltip("§b虚拟星能消耗: §f" + 10000 + " / 次（按实际并行自动调整并扣除）")
    .addRecipeTooltip("§9§l机械星辉圣殿：§f聚群星之力铸造天体水晶圣殿集成控制器")
    .build();

// ===================== 并行升级配方 =====================
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("QXYSTparallel_upgrade"));

RecipeBuilder.newBuilder("QXYSTparallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<contenttweaker:item4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val QXYST_MAX_UPGRADES = 511;
        val ctrl = event.controller;
        val map = ctrl.customData.asMap();
        var current = (isNull(map["QXYSTparallelUpgrades"]) ? 0 : map["QXYSTparallelUpgrades"]) as int;
        if (current >= QXYST_MAX_UPGRADES) {
            event.setFailed("§c已达并行升级上限！无法继续升级。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["QXYSTparallelUpgrades"]) ? 0 : map["QXYSTparallelUpgrades"]) as int;
        map["QXYSTparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗 星辉灿芒之星，为群星映射坛增加 1 并行")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .build();
