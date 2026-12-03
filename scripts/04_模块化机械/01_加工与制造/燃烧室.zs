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

// ===================== 并行升级配置 =====================
// 终极并行控制器 = <modularmachinery:blockparallelcontroller:4>
// 每个 +512 并行，上限 1 个 ⇒ 最大并行 513
//
// ⚠️ 机制：tryRestartRecipe() 每次重启都会把 maxParallelism 重置为
//    factory.getAvailableParallelism()，所以必须靠 preCheck 每 tick 重新写一遍
//    （onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ ZenScript 作用域坑：顶层 val 只是脚本局部变量，**命名函数**看不见它
//    （会报 could not find 并让整份脚本加载失败）；**匿名 lambda** 能闭包捕获。
//    为统一写法，函数体内重新 val 一遍（同 粉碎机.zs / mf.zs）。




val MACHINE = "lx_rss";
var counter = 0;
	
RecipeBuilder.newBuilder("lx_rss" + counter, MACHINE, 90,1)
    .addItemInputs([
        <minecraft:coal_block> * 1
    ]) 
	.addItemOutput(<immersiveengineering:stone_decoration:3> * 1)
    .addFluidOutput(<liquid:creosote>*5000)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
counter += 1;	
RecipeBuilder.newBuilder("lx_rss_2", MACHINE, 12,2)
    .addItemInputs([
        <minecraft:coal> * 1
    ]) 
	.addItemOutput(<immersiveengineering:material:6> * 1)
    .addFluidOutput(<liquid:creosote>*500)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;
RecipeBuilder.newBuilder("lx_rss_3", MACHINE, 12,3)
    .addItemInputs([
        <sakura:bamboo> * 1
    ]) 
	.addItemOutput(<sakura:materials:51> * 1)
    .addFluidOutput(<liquid:creosote>*500)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;
RecipeBuilder.newBuilder("lx_rss_4", MACHINE, 12,4)
    .addItemInputs([
        <sakura:bamboo_block> * 1
    ]) 
	.addItemOutput(<sakura:bamboo_charcoal_block> * 1)
    .addFluidOutput(<liquid:creosote>*60)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;
RecipeBuilder.newBuilder("lx_rss_5", MACHINE, 12,5)
    .addItemInputs([
        <ore:logWood> * 1
    ]) 
	.addItemOutput(<minecraft:coal:1> * 1)
    .addFluidOutput(<liquid:creosote>*250)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;
	
	RecipeBuilder.newBuilder("lx_rss" + counter, MACHINE, 12,6)
    .addItemInputs([<contenttweaker:lh4>]) 
	.addItemOutput(<contenttweaker:lhsj1>)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;
		RecipeBuilder.newBuilder("lx_rss" + counter, MACHINE, 12,7)
    .addItemInputs([<contenttweaker:lh5>]) 
	.addItemOutput(<contenttweaker:lhsj2>)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;
			RecipeBuilder.newBuilder("lx_rss" + counter, MACHINE, 12,8)
    .addItemInputs([<contenttweaker:lh6>]) 
	.addItemOutput(<contenttweaker:lhsj3>)
    .setParallelized(true)
	    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_rss");
    })
    .build(); 
	counter += 1;

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_rss", "vxp_lx_rss", "RSSparallelUpgrades", 512, 1, 513, "燃烧室");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b燃 烧 室 §9══════╗";
    info += "§9═══════════════════════";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_rss"), event.controller, true);
});
