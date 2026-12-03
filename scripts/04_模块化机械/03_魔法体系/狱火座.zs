#loader crafttweaker reloadable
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

//集成控制器
recipes.remove(<modularmachinery:lx_yhz_factory_controller>);
recipes.addShaped("verx_r_46_1", <modularmachinery:lx_yhz_factory_controller> * 1, [[<modularmachinery:lx_yhz_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 1 ⇒ 最大并行 513
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_yhz";          //机器ID
var counter = 0;
//虚影块（contenttweaker:item30）的配方已移回 末地环境提取器.zs，这里保留一次自增，
//避免后续配方 ID 整体前移。
counter += 1;
RecipeBuilder.newBuilder("yhz" + counter, MACHINE, 600)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<minecraft:ender_eye>* 16,<minecraft:nether_star>])
.addInput(<packagedexcrafting:ender_crafter>).setChance(0).setParallelizeUnaffected(true)
.addCatalystInput(<extendedcrafting:ender_alternator>,
    ["使机器工作速度提升50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.50, 1, false).build()]).setChance(0)
.addOutput(<extendedcrafting:material:40>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yhz");
})
.build();
counter += 1;
//中子同步器
RecipeBuilder.newBuilder("yhz" + counter, MACHINE, 600)
.addEnergyPerTickInput(2560000)
.addInputs([<super_solar_panels:crafting:29>])
.addCatalystInput(<avaritia:resource:5>,
    ["使机器工作速度提升50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.50, 1, false).build()]).setChance(0)
.addOutput(<contenttweaker:jn1>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yhz");
})
.build();
counter += 1;
//原初意志
RecipeBuilder.newBuilder("yhz" + counter, MACHINE, 1200)
.addEnergyPerTickInput(2560000)
.addInputs([<contenttweaker:item42>,<contenttweaker:item43>,<contenttweaker:item44>,<contenttweaker:item45>,<contenttweaker:item46>])
.addCatalystInput(<avaritia:resource:5>,
    ["使机器工作速度提升50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.50, 1, false).build()]).setChance(0)
.addOutput(<contenttweaker:item47>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yhz");
})
.build();
counter += 1;

//光子同步器
RecipeBuilder.newBuilder("yhz" + counter, MACHINE, 600)
.addEnergyPerTickInput(1920000)
.addInputs([<super_solar_panels:crafting:34>])
.addCatalystInput(<avaritia:resource:5>,
    ["使机器工作速度提升50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.50, 1, false).build()]).setChance(0)
.addOutput(<contenttweaker:jn2>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yhz");
})
.build();
counter += 1;

//管理员同步器（占位物品 jn4）
RecipeBuilder.newBuilder("yhz" + counter, MACHINE, 600)
.addEnergyPerTickInput(1280000)
.addInputs([<super_solar_panels:crafting:35>])
.addCatalystInput(<avaritia:resource:5>,
    ["使机器工作速度提升50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.50, 1, false).build()]).setChance(0)
.addOutput(<contenttweaker:jn4>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yhz");
})
.build();
counter += 1;

// [坚毅]反转柱顶盖
recipes.remove(<bloodmagic:inversion_pillar_end:9>);
recipes.addShaped("verx_r_46_2", <bloodmagic:inversion_pillar_end:9> * 1, [[<bloodmagic:demon_brick_2:14>, <bloodmagic:demon_brick_2:14>, <bloodmagic:demon_brick_2:14>], [<bloodmagic:demon_light:4>, <bloodmagic:demon_light:4>, <bloodmagic:demon_light:4>],[<bloodmagic:demon_brick_2:14>, <bloodmagic:sigil_void>, <bloodmagic:demon_brick_2:14>]]);

// [坚毅]反转柱基
recipes.remove(<bloodmagic:inversion_pillar_end:8>);
recipes.addShaped("verx_r_46_3", <bloodmagic:inversion_pillar_end:8> * 1, [[<bloodmagic:demon_brick_2:14>, <bloodmagic:sigil_void>, <bloodmagic:demon_brick_2:14>], [<bloodmagic:demon_light:4>, <bloodmagic:demon_light:4>, <bloodmagic:demon_light:4>],[<bloodmagic:demon_brick_2:14>, <bloodmagic:demon_brick_2:14>, <bloodmagic:demon_brick_2:14>]]);

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_yhz", "vxp_lx_yhz", "YHZparallelUpgrades", 512, 1, 513, "狱火座");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b狱火座 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_yhz"), event.controller, true);
});

//虚影块
recipes.remove(<contenttweaker:csm_block:0>);
recipes.addShaped("verx_r_46_4", <contenttweaker:csm_block:0> * 1, [[<contenttweaker:item30>, <contenttweaker:item30>, <contenttweaker:item30>], [<contenttweaker:item30>, <advanced_botany:itemabresource:3>, <contenttweaker:item30>],[<contenttweaker:item30>, <contenttweaker:item30>, <contenttweaker:item30>]]);

