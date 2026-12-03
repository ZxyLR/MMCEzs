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

val MACHINE = "lx_hgljl";          //机器ID

MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b炼金通道"));

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9╔══════ §b荒 古 炼 金 炉 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

RecipeAdapterBuilder.create(MACHINE, "thaumcraft:whimcraft_smelter")
    // 工作时长 = 原时长的 20%（原 0.25 → 现 0.05，速度约 5 倍）
    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.05, 1, false).build())
.addEnergyPerTickInput(100)
        .addFluidInput(<liquid:pyrotheum>)
    .setThreadName("§b炼金通道")
    .setMaxThreads(1)
    .build();

mods.thaumcraft.Infusion.registerRecipe("lx_hgljl_controller", "", <modularmachinery:lx_hgljl_controller>,4, [
    <aspect:aer>*25,<aspect:terra>*25,<aspect:ignis>*25,<aspect:aqua>*25,<aspect:ordo>*25,<aspect:perditio>*25,
    ], 
    <thaumcraft:smelter_void>, 
    [
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical_advanced>,
    <thaumcraft:metal_alchemical>,
    <thaumcraft:metal_alchemical>,
    <thaumcraft:metal_alchemical>,
    <thaumcraft:metal_alchemical>,
    <thaumcraft:alembic>,
    <thaumcraft:alembic>,
    <thaumcraft:alembic>,
    <thaumcraft:alembic>
    ]); 
