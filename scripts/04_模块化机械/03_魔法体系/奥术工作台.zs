import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.data.IData;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.SmartInterfaceData;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.UpgradeEventHandlerWrapper;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.MachineUpgradeHelper;

val MACHINE = "lx_aosgzt1";   

MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b工作台"));




// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_aosgzt1", "vxp_lx_aosgzt1", "aosgzt1ParallelUpgrades", 512, 1, 513, "奥术工作台");
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§5========== 奥数装配矩阵 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_aosgzt1"), event.controller, true);
});

RecipeAdapterBuilder.create(MACHINE, "thaumcraft:whimcraft_arcane_shaped")
    .setThreadName("§b工作台")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_aosgzt1");
    })
    .build();
	// 神秘工作台 无序合成
RecipeAdapterBuilder.create(MACHINE, "thaumcraft:whimcraft_arcane_shapeless")
    .setThreadName("§b工作台")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_aosgzt1");
    })
    .build();

// 奥数装配矩阵控制器（神秘时代6 注魔矩阵合成）
mods.thaumcraft.Infusion.registerRecipe(
    "lx_aosgzt1_controller",
    "",
    <modularmachinery:lx_aosgzt1_controller>,
    8,
    [
        <aspect:praecantatio> * 120,
        <aspect:fabrico> * 120,
        <aspect:ordo> * 100,
        <aspect:cognitio> * 80,
        <aspect:metallum> * 80,
        <aspect:auram> * 60
    ],
    <thaumcraft:arcane_workbench>,
    [
        <thaumcraft:metal_alchemical_advanced>,
        <thaumcraft:metal_alchemical_advanced>,
        <thaumcraft:metal_alchemical_advanced>,
        <thaumcraft:metal_alchemical_advanced>,
        <thaumadditions:mithrillium_plate>,
        <thaumadditions:mithrillium_plate>,
        <thaumadditions:adaminite_plate>,
        <thaumadditions:adaminite_plate>,
        <contenttweaker:mlhx2>,
        <contenttweaker:mlhx2>,
        <modularmachinery:blockcasing:4>,
        <modularmachinery:blockcasing:4>
    ]
);
