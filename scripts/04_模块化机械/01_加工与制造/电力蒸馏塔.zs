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




//液态锂
RecipeBuilder.newBuilder("lithium","Power Evaporation Plant",200)
.addEnergyPerTickInput(35000)
.addFluidInput(<liquid:brine>*30000)
.addFluidInput(<liquid:liquidlithium>*30000000).setChance(0)
.addFluidOutput(<liquid:liquidlithium>*30000)
.build();


//盐水
RecipeBuilder.newBuilder("Brine","Power Evaporation Plant",200)
.addEnergyPerTickInput(35000)
.addItemInput(<cookingforblockheads:sink>).setChance(0)
.addFluidInput(<liquid:brine>*3000000).setChance(0)
.addFluidOutput(<liquid:brine>*30000)
.addCatalystInput(<advanced_botany:itemabresource:2>,
    ["时间降低50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()])
    .setChance(0).setParallelizeUnaffected(true)
.build();

//盐水（第二配方）
RecipeBuilder.newBuilder("Brine2","Power Evaporation Plant",240)
.addEnergyPerTickInput(70000)
.addItemInput(<extendedae:infinity_cell>).setChance(0)
.addFluidInput(<liquid:brine>*30000)
.addFluidOutput(<liquid:brine>*3000000)
.build();


//液态氘
RecipeBuilder.newBuilder("deuterium","Power Evaporation Plant",200)
.addEnergyPerTickInput(35000)
.addItemInput(<mekanism:machineblock2:4>).setChance(0)
.addFluidInput(<liquid:heavywater>*15000)
.addFluidOutput(<liquid:liquiddeuterium>*30000)
.build();
//液态氚
RecipeBuilder.newBuilder("tritium","Power Evaporation Plant",200)
.addEnergyPerTickInput(35000)
.addItemInput(<mekanism:machineblock3:1>).setChance(0)
.addFluidInput(<liquid:liquidlithium>*15000)
.addFluidOutput(<liquid:liquidtritium>*30000)
.build();


//电力蒸馏塔集成控制器（升级配方）
RecipeBuilder.newBuilder("pep_factory_controller", "Power Evaporation Plant", 200)
    .addEnergyPerTickInput(35000)
    .addItemInput(<thaumicbases:dustblock> * 64)
    .addItemInput(<contenttweaker:meng_kp1>)
    .addItemInput(<modularmachinery:power evaporation plant_controller>)
    .addItemOutput(<modularmachinery:power evaporation plant_factory_controller>)
    .build();
