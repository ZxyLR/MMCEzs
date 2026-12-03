#loader crafttweaker reloadable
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

//==================星核约束感应炉==================
// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 64（与 MachineModifier.setInternalParallelism 对齐） ⇒ 最大并行 576
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_stellar_crucible";          //机器ID
var counter = 0;

MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§6熔界熔炼"));

//HyperNet 入网（注册研究.zs 第 198 行原标注「未入网」，此处补上）
HyperNetHelper.proxyMachineForHyperNet(MACHINE);


RecipeBuilder.newBuilder("lx_stellar_crucible" + counter, MACHINE, 100)
.addEnergyPerTickInput(10240000)
.requireResearch("Research_XXJ")
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 1000)
    .addItemInput(<avaritia:resource:5>* 12)
	.addOutput(<liquid:molten_supercritical_infinity_liquid>* 100)
    .addOutput(<contenttweaker:gr3>)
    .setThreadName("§6熔界熔炼")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_stellar_crucible");
    })
    .build();
counter += 1;

//集成控制器
recipes.addShaped("verx_r_44_1", <modularmachinery:lx_stellar_crucible_factory_controller> * 1, [[<modularmachinery:lx_stellar_crucible_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_stellar_crucible", "vxp_lx_stellar_crucible", "XHYSGYLparallelUpgrades", 512, 64, 576, "星核约束感应炉");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b星核约束感应炉 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_stellar_crucible"), event.controller, true);
});
