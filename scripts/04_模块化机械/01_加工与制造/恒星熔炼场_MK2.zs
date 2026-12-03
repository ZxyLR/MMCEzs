#loader crafttweaker reloadable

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

import crafttweaker.item.IItemStack;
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

//recipes.addShaped(<modularmachinery:hxrlcmk2_controller>, [
//    [<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],
//    [<modularmachinery:hxrlc_controller>, <eternalsingularity:eternal_singularity>, <modularmachinery:hxrlc_controller>],
//    [<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>]
//]);


// §l§c恒星熔炼场MK2控制器
mods.avaritia.ExtremeCrafting.addShaped("HXRLC_MK2", <modularmachinery:hxrlcmk2_controller> * 1, [[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>], [<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <jaopca:item_singularityancientdebris>, <jaopca:item_singularityancientdebris>, <jaopca:item_singularityancientdebris>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <draconicevolution:dragon_heart>, <jaopca:item_singularityancientdebris>, <eternalsingularity:eternal_singularity>, <jaopca:item_singularityancientdebris>, <draconicevolution:dragon_heart>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <draconicevolution:dragon_heart>, <jaopca:item_singularityancientdebris>, <jaopca:item_singularityancientdebris>, <jaopca:item_singularityancientdebris>, <draconicevolution:dragon_heart>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <draconicevolution:dragon_heart>, <draconicevolution:dragon_heart>, <modularmachinery:hxrlc_controller>, <draconicevolution:dragon_heart>, <draconicevolution:dragon_heart>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>],[<modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>, <modularmachinery:hxrlc_controller>]]);


RecipeAdapterBuilder.create("HXRLCMK2", "minecraft:furnace")
    .addModifier(RecipeModifierBuilder.create("modularmachinery:item", "output", 25.0, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:item", "input", 25.0, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.04, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy", "input", 9000, 1, false).build())
    .build();
MachineModifier.setInternalParallelism("HXRLCMK2", 512);

// mek工厂通矿词
// ---------- 配方1：银锭 → 银粉 ----------
RecipeBuilder.newBuilder("mekfactory_silver_to_dust", "mekFactory", 10)
    .addEnergyPerTickInput(1000000)
    .addItemInput(<ore:ingotSilver>*64).setChance(1.0)
    .addItemOutput(<thermalfoundation:material:130>*64)
    .build();

// ---------- 配方3：锡锭 → 锡粉 ----------
RecipeBuilder.newBuilder("mekfactory_tin_to_dust", "mekFactory", 10)
    .addEnergyPerTickInput(1000000)
    .addItemInput(<ore:ingotTin>*64).setChance(1.0)
    .addItemOutput(<thermalfoundation:material:129>*64)
    .build();

// ---------- 配方4：阿迪特粉 ----------
RecipeBuilder.newBuilder("mekfactory_ardite_dust", "mekFactory", 10)
    .addEnergyPerTickInput(1000000)
    .addItemInput(<enderio:item_material:30>*64).setChance(1.0)
    .addItemOutput(<jaopca:item_dustardite>*64)
    .build();

// ---------- 配方5：钴粉 ----------
RecipeBuilder.newBuilder("mekfactory_cobalt_dust", "mekFactory", 10)
    .addEnergyPerTickInput(1000000)
    .addItemInput(<enderio:item_material:31>*64).setChance(1.0)
    .addItemOutput(<jaopca:item_dustcobalt>*64)
    .build();

// ---------- 配方6：铅锭 → 铅粉 ----------
RecipeBuilder.newBuilder("mekfactory_lead_to_dust", "mekFactory", 10)
    .addEnergyPerTickInput(1000000)
    .addItemInput(<ore:ingotLead>*64).setChance(1.0)
    .addItemOutput(<thermalfoundation:material:131>*64)
    .build();
