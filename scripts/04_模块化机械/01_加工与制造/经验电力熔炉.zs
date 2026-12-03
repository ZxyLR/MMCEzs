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
//虽然不知道上面的信息是干嘛的




MachineModifier.setInternalParallelism("jyrl",16);
MachineModifier.setMaxParallelism("jyrl",512);



#.addFluidInput(<liquid:xpjuice> * 100)

RecipeAdapterBuilder.create("jyrl", "minecraft:furnace")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.3, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 5.0, 1, false).build())
.addFluidOutput(<liquid:xpjuice> * 60)
.build();




RecipeAdapterBuilder.create("jyrl", "ic2:electric_furnace")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.3, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 5.0, 1, false).build())
.addFluidOutput(<liquid:xpjuice> * 60)
.build();




















