#loader crafttweaker reloadable


import crafttweaker.item.IItemStack;
import mods.jei.JEI;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;

import mods.modularmachinery.Sync;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MMEvents;

import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.SmartInterfaceUpdateEvent;

import mods.modularmachinery.SmartInterfaceData;
import mods.modularmachinery.SmartInterfaceType;


import crafttweaker.item.IIngredient;
import crafttweaker.data.IData;
import crafttweaker.world.IWorld;
import crafttweaker.world.IBlockPos;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.WeightedItemStack;
import crafttweaker.item.IWeightedIngredient;

import mod.mekanism.gas.IGasStack;
import mods.botania.RuneAltar;

recipes.addShaped("verx_r_2_1", <modularmachinery:jhalloy_furnace_factory_controller> * 1, [[<modularmachinery:jhalloy_furnace_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

val MACHINE = "jhalloy_furnace"; 





MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b冶金"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b合金"));


RecipeBuilder.newBuilder("custom_melt_test123", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotirradium>)
    .addFluidOutput(<liquid:liquidirradium>*144)
.build();

RecipeBuilder.newBuilder("custom_melt_test124", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotgeodesium>)
    .addFluidOutput(<liquid:liquidgeodesium>*144)
.build();

RecipeBuilder.newBuilder("custom_melt_test125", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotfusionite>)
    .addFluidOutput(<liquid:liquidfusionite>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test126", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotsolarsteel>)
    .addFluidOutput(<liquid:liquidsolarsteel>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test127", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotgallium>)
    .addFluidOutput(<liquid:liquidgallium>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test128", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotslimesteel>)
    .addFluidOutput(<liquid:liquidslimesteel>*144)
.build();



RecipeBuilder.newBuilder("custom_melt_test129", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotrunesteel>)
    .addFluidOutput(<liquid:liquidrunesteel>*144)
.build();

RecipeBuilder.newBuilder("custom_melt_test130", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotgravitonium>)
    .addFluidOutput(<liquid:liquidgravitonium>*144)
.build();

RecipeBuilder.newBuilder("custom_melt_test131", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingottrichromadentium>)
    .addFluidOutput(<liquid:liquidtrichromadentium>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test132", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotatronium>)
    .addFluidOutput(<liquid:liquidatronium>*144)
.build();



RecipeBuilder.newBuilder("custom_melt_test133", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<twilightforest:ironwood_ingot>)
    .addFluidOutput(<liquid:liquidironwood>*144)
.build();



RecipeBuilder.newBuilder("custom_melt_test134", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotpenguinite>)
    .addFluidOutput(<liquid:liquidpenguinite>*144)
.build();



RecipeBuilder.newBuilder("custom_melt_test135", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotporksteel>)
    .addFluidOutput(<liquid:liquidporksteel>*144)
.build();

RecipeBuilder.newBuilder("custom_melt_test136", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotzracohlium>)
    .addFluidOutput(<liquid:liquidzracohlium>*144)
.build();

RecipeBuilder.newBuilder("custom_melt_test137", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotsanguiseelium>)
    .addFluidOutput(<liquid:liquidsanguiseelium>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test138", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotblightsteel>)
    .addFluidOutput(<liquid:liquidblightsteel>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test139", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingothallowsite>)
    .addFluidOutput(<liquid:liquidhallowsite>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test140", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotvalasium>)
    .addFluidOutput(<liquid:liquidvalasium>*144)
.build();


RecipeBuilder.newBuilder("custom_melt_test141", MACHINE, 200)
    .setThreadName("§b冶金")
    .addItemInput(<moretcon:ingotebonite>)
    .addFluidOutput(<liquid:liquidebonite>*144)
.build();











//匠魂配方继承
RecipeAdapterBuilder.create(MACHINE, "tconstruct:smeltery_melting")
    .setThreadName("§b冶金")
.build();


RecipeAdapterBuilder.create(MACHINE, "tconstruct:smeltery_alloy")
    .setThreadName("§b合金")
.build();






