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

// ===================== 配方定义 =====================
// 机器ID: FHXCNS
// 基础工作时间: 20 ticks (1秒)
// 基础每tick能耗: 20,000,000 FE
// 通用催化剂: 4x 反应堆组件 (不消耗)
// 催化剂效果: 能量需求 ×0.1 (减少90%), 工作时间 ×0.5 (缩短50%)

// ---------- 1. 末影珍珠 → 谐振末影粉 ----------
RecipeBuilder.newBuilder("fhxcns_enderpearl", "FHXCNS", 20)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<minecraft:ender_pearl>*8).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:46>*8)
    .addCatalystInput(<draconicevolution:reactor_component>*4,
        ["减少90%能量消耗", "工作时间缩短50%"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.1, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)                       // 催化剂不消耗
    .build();

// ---------- 2. 陨石 → 陨石粉  ----------
RecipeBuilder.newBuilder("fhxcns_skystone", "FHXCNS", 20)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<ore:blockSkyStone>*8).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:45>*8)
    .addCatalystInput(<draconicevolution:reactor_component>*4,
        ["减少90%能量消耗", "工作时间缩短50%"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.1, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .build();

// ---------- 3.赛特斯快-充能  ----------
RecipeBuilder.newBuilder("fhxcns_quartzblock", "FHXCNS", 20)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<appliedenergistics2:quartz_block>*2).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:1>*8)
    .addCatalystInput(<draconicevolution:reactor_component>*4,
        ["减少90%能量消耗", "工作时间缩短50%"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.1, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .build();

// ---------- 4.石英-高纯石英  ----------
RecipeBuilder.newBuilder("fhxcns_quartz", "FHXCNS", 20)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<minecraft:quartz>*8).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:11>*16)
    .addCatalystInput(<draconicevolution:reactor_component>*4,
        ["减少90%能量消耗", "工作时间缩短50%"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.1, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .build();

// ---------- 5.赛特斯-高纯赛特斯  ----------
RecipeBuilder.newBuilder("fhxcns_fluix", "FHXCNS", 20)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<appliedenergistics2:material>*1).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:10>*2)
    .addCatalystInput(<draconicevolution:reactor_component>*4,
        ["减少90%能量消耗", "工作时间缩短50%"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.1, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .build();

// ---------- 6.伊斯科-高纯  ----------
RecipeBuilder.newBuilder("fhxcns_charged", "FHXCNS", 20)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<appliedenergistics2:material:7>*8).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:12>*16)
    .addCatalystInput(<draconicevolution:reactor_component>*4,
        ["减少90%能量消耗", "工作时间缩短50%"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.1, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .build();
//修复了bug太少的问题doge
// §b复合型聚能式离心机控制器
mods.avaritia.ExtremeCrafting.addShaped("fhxcns_1", <modularmachinery:fhxcns_controller> * 1, [[<contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>], [<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, null, null, null, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, null, null, null, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_chilun>, <contenttweaker:meng_hexin>, <contenttweaker:meng_chilun>, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, null, null, null, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>, null, null, null, <contenttweaker:meng_hx2>, <avaritia:block_resource:2>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>]]);

// §b复合型聚能式离心机集成控制器
mods.avaritia.ExtremeCrafting.addShaped("fhxcns_2", <modularmachinery:fhxcns_factory_controller> * 1, [[null, null, null, null, <contenttweaker:meng_hexin>, null, null, null, null], [null, null, null, null, null, <contenttweaker:meng_hexin>, null, null, null],[null, null, null, null, null, null, <contenttweaker:meng_hexin>, null, null],[<contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hexin>, null],[<modularmachinery:fhxcns_controller>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hexin>],[<contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hexin>, null],[null, null, null, null, null, null, <contenttweaker:meng_hexin>, null, null],[null, null, null, null, null, <contenttweaker:meng_hexin>, null, null, null],[null, null, null, null, <contenttweaker:meng_hexin>, null, null, null, null]]);