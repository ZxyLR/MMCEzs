#loader crafttweaker reloadable
import moretweaker.draconicevolution.FusionCrafting;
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


// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 1 ⇒ 最大并行 513
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_gnyjz";          //机器ID
var counter = 0;

//中子太阳能
mods.avaritia.ExtremeCrafting.remove(<super_solar_panels:machines:9>);
RecipeBuilder.newBuilder("lx_gnyjz" + counter, MACHINE, 20)
.addEnergyPerTickInput(204800000) 
.addInputs([<contenttweaker:item1>,<contenttweaker:mk7>,<super_solar_panels:machines:8>*2,<moreplates:infinity_gear>*2,<contenttweaker:zujian6>,<contenttweaker:jn1>])
.addOutput(<super_solar_panels:machines:9>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gnyjz");
})
.build();
counter += 1;

//光子太阳能（镜像中子太阳能）
// 暂时保留旧无尽工作台配方，仅作参考，暂不移除
// mods.avaritia.ExtremeCrafting.remove(<super_solar_panels:machines:8>);
RecipeBuilder.newBuilder("lx_gnyjz" + counter, MACHINE, 20)
.addEnergyPerTickInput(51200000)
.addInputs([<contenttweaker:item2>,<contenttweaker:mk5>,<super_solar_panels:machines:7>*2,<moreplates:neutronium_gear>*2,<contenttweaker:zujian5>,<contenttweaker:jn2>])
.addOutput(<super_solar_panels:machines:8>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gnyjz");
})
.build();
counter += 1;

//管理员太阳能（镜像中子太阳能）
// 暂时保留旧无尽工作台配方，仅作参考，暂不移除
// mods.avaritia.ExtremeCrafting.remove(<super_solar_panels:machines:7>);
RecipeBuilder.newBuilder("lx_gnyjz" + counter, MACHINE, 20)
.addEnergyPerTickInput(12800000)
.addInputs([<contenttweaker:item3>,<contenttweaker:mk4>,<super_solar_panels:machines:6>*2,<moreplates:crystal_matrix_gear>*2,<contenttweaker:zujian4>,<contenttweaker:jn4>])
.addOutput(<super_solar_panels:machines:7>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gnyjz");
})
.build();
counter += 1;

//混沌晶体
FusionCrafting.add(<contenttweaker:item1>,
 <draconicadditions:chaos_crystal_stable>,
 FusionCrafting.CHAOTIC,
 20480000000, 
[<draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>,
 <draconicevolution:chaos_shard>
]);

//光子阶之星（占位配方，对应 item2）
FusionCrafting.add(<contenttweaker:item2>,
 <super_solar_panels:crafting:34>,
 FusionCrafting.DRACONIC,
 2048000000,
[<draconicevolution:awakened_core>,
 <draconicevolution:awakened_core>,
 <draconicevolution:awakened_core>,
 <draconicevolution:awakened_core>,
 <super_solar_panels:crafting:31>,
 <super_solar_panels:crafting:31>,
 <super_solar_panels:crafting:31>,
 <super_solar_panels:crafting:31>
]);

//管理员阶之星（占位配方，对应 item3）
FusionCrafting.add(<contenttweaker:item3>,
 <super_solar_panels:crafting:35>,
 FusionCrafting.WYVERN,
 512000000,
[<draconicevolution:draconic_ingot>,
 <draconicevolution:draconic_ingot>,
 <draconicevolution:draconic_ingot>,
 <draconicevolution:draconic_ingot>,
 <super_solar_panels:crafting:32>,
 <super_solar_panels:crafting:32>,
 <super_solar_panels:crafting:32>,
 <super_solar_panels:crafting:32>
]);

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_gnyjz", "vxp_lx_gnyjz", "GNYJZparallelUpgrades", 512, 1, 513, "光能研究站");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b光能研究站 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_gnyjz"), event.controller, true);
});
