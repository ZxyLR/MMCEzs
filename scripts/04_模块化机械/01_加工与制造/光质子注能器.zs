
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;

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


MachineModifier.setInternalParallelism("neutron_activator", 8);
//==============================光质子注能器==============================
//炽焰
RecipeBuilder.newBuilder("na_pyrotheum", "neutron_activator", 10)
    .addEnergyPerTickInput(128000)
    .addInput(<liquid:lava> * 10000)
    .addOutput(<liquid:pyrotheum> * 1000)
    .build();

//凛冰
RecipeBuilder.newBuilder("na_cyrotheum", "neutron_activator", 10)
    .addEnergyPerTickInput(128000)
    .addInput(<liquid:water> * 10000)
    .addOutput(<liquid:cryotheum> * 1000)
    .build();

//氚
RecipeBuilder.newBuilder("na_tritium", "neutron_activator", 100)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:liquidlithium>*15000)
    .addGasOutput(<gas:tritium> * 150000)
    .build();



//UU 物质凝聚（1296 mB 液态 UU → 1× UU 物质，总耗能 4G RF = 200 tick × 20M RF/t）
RecipeBuilder.newBuilder("na_uu_matter_solid", "neutron_activator", 200)
    .addEnergyPerTickInput(20000000)
    .addFluidInput(<liquid:ic2uu_matter> * 1296)
    .addItemOutput(<ic2:misc_resource:3> * 1)
    .addRecipeTooltip("§5UU 物质凝聚：§f1,296 mB 液态 UU → 1× UU 物质（总耗能 4G RF）")
    .addRecipeTooltip("§7需在控制器左侧 (-1, 0, 0) 放置物品输出仓")
    .build();
