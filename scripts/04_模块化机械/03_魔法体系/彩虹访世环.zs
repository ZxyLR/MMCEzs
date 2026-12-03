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



val MACHINE = "lx_chfsh";          //机器ID
var counter = 0;

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9╔══════ §b彩 虹 访 世 环§9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_chfsh"), event.controller, true);
});

RecipeBuilder.newBuilder("chfsh" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<mekanism:teleportationcore>,<harvestcraft:rainbowcurryitem>,<bloodmagic:teleposer>,<botania:storage:2>])
.addOutput(<contenttweaker:hx2>)     
.setMaxThreads(1) 
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_chfsh");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("chfsh" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInput(<botania:elfglass>)
.addInput(<contenttweaker:hx2>).setChance(0).setParallelizeUnaffected(true)
.addOutput(<botania:bifrostperm>)     
.setMaxThreads(1) 
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_chfsh");
})
.build();
counter += 1;

//永不掉色的魔法颜料
RecipeBuilder.newBuilder("chfsh" + counter, MACHINE, 1200)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)
.addInput(<contenttweaker:stonelimestone_dust>)
.addInput(<contenttweaker:hx2>).setChance(0.2)
.addOutput(<contenttweaker:sp8>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_chfsh");
})
.build();
counter += 1;


// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_chfsh", "vxp_lx_chfsh", "CHFSHparallelUpgrades", 512, 1, 513, "彩虹访世环");
