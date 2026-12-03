#loader crafttweaker reloadable

import crafttweaker.data.IData;
import mods.extendedcrafting.TableCrafting;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.IIngredient;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.FactoryRecipeStartEvent;
//集成控制器
recipes.addShaped("verx_r_35_1", <modularmachinery:lx_gjdl_factory_controller> * 1, [[<modularmachinery:lx_gjdl_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 1 ⇒ 最大并行 513
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_gjdl";
var counter = 0;

RecipeAdapterBuilder.create(MACHINE, "immersiveengineering:whimcraft_arcfurnace")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.25, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 0.1, 1, false).build())
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_gjdl");
    })
    .build();

RecipeBuilder.newBuilder("lx_gjdl" + counter, MACHINE, 100)
.addEnergyPerTickInput(50)
.addInputs([<minecraft:iron_ingot>,<enderio:item_alloy_ingot:9>,<actuallyadditions:item_crystal:5>,<enderio:item_alloy_ingot:5>,
    <threng:material:2>,<nuclearcraft:alloy:6>,<extendedcrafting:material>])
.addOutput(<contenttweaker:hj1>)    
    .setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gjdl");
})
.build();
counter += 1;

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_gjdl", "vxp_lx_gjdl", "GJDLparallelUpgrades", 512, 1, 513, "工匠锻炉");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b工匠锻炉 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_gjdl"), event.controller, true);
});
