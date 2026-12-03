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

//==================涡离分馏舱==================

val MACHINE = "lx_olflc";          //机器ID
var counter = 0;
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b离心"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b冷却"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b加压"));

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9╔══════ §b涡 离 分 馏 舱 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

RecipeAdapter.create(MACHINE, "thermalexpansion:centrifuge")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 1, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 10, 1, false).build())
	.addInput(<plustic:centrifuge:1>).setChance(0).setParallelizeUnaffected(true)
    .setThreadName("§b离心")
	.addRecipeTooltip("§b➡️离心")
    .setMaxThreads(1)
    .build();
	// ===================== 冷却液冷却循环 =====================
RecipeBuilder.newBuilder("DXGYJGJ_coolant_cooling", MACHINE, 10)
    .addEnergyPerTickInput(2048)
    .addFluidInput(<liquid:ic2hot_coolant> * 1000)
    .addFluidOutput(<liquid:ic2coolant> * 1000)
    .setThreadName("§b冷却")
    .addRecipeTooltip("§b➡️冷却液冷却循环")
    .addRecipeTooltip("§7消耗能量将热冷却液冷却为冷冷却液")
    .addRecipeTooltip("§71000mB热冷却液 → 1000mB冷冷却液")
    .build();
	
//蚀刻液
RecipeBuilder.newBuilder("lx_olflc" + counter, MACHINE, 20)
.addEnergyPerTickInput(256)
.addInput(<thaumcraft:flesh_block>)
.addInput(<bloodmagic:component:29>).setChance(0).setParallelizeUnaffected(true)
.addOutput(<liquid:dlbsky_liquid> * 50)    
    .setThreadName("§b加压")
	.addRecipeTooltip("§b➡️加压")
.build();
counter += 1;
//龙卵悬浊浆
RecipeBuilder.newBuilder("lx_olflc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560000)
.addInput(<minecraft:dragon_egg>)
.addOutput(<liquid:draconic_egg_slurry> * 100)    
    .setThreadName("§b离心")
	.addRecipeTooltip("§b➡️离心")
.build();
counter += 1;