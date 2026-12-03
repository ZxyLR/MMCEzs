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

MachineModifier.setInternalParallelism("engineering_inscriber", 8);


//==============================工程压印器==============================
//工程压印器_控制器
// [P1 死配方清理 2026-12] 机器 "mach_crafter" 在 config\modularmachinery\machinery 中不存在，
//   MMCE 启动报 "MachineRecipe loaded for unknown machine: modularmachinery:mach_crafter"，本条从未生效。
//   控制器的合法获取途径：YunMenghx.zs 工作台配方 "verx_r_22_44"（8 压印器 + 萌核心），故注释本条。
//RecipeBuilder.newBuilder("engineering_inscriber_controller", "mach_crafter", 1200)
//    .addEnergyPerTickInput(1536)
//    .addItemInputs([
//        <threng:material:4> * 16,
//        <appliedenergistics2:inscriber> * 8,
//        <modularmachinery:blockcasing>,
//    ])
//    .addOutput(<modularmachinery:engineering_inscriber_controller>)
//    .build();

MachineModifier.setMaxParallelism("engineering_inscriber", 512);

val inscriberModels as IItemStack[] = [
    <appliedenergistics2:material:13>,
    <appliedenergistics2:material:14>,
    <appliedenergistics2:material:15>,
    <appliedenergistics2:material:19>,
];

val circultConsumables as IOreDictEntry[] = [
    <ore:crystalPureCertusQuartz>,
    <ore:gemDiamond>,
    <ore:ingotGold>,
    <ore:itemSilicon>,
];

val circults as IItemStack[] = [
    <appliedenergistics2:material:16>,
    <appliedenergistics2:material:17>,
    <appliedenergistics2:material:18>,
    <appliedenergistics2:material:20>,
];

val processors as IItemStack[] = [
    <appliedenergistics2:material:23>,
    <appliedenergistics2:material:24>,
    <appliedenergistics2:material:22>,
];

val energyUsage = 1000;
val workTime = 30;
var recipeCount = 0;

//推测处理器
RecipeBuilder.newBuilder("engineering_inscriber_speculation_processor", "engineering_inscriber", workTime, recipeCount += 1, false)
    .addEnergyPerTickInput(energyUsage * 2)
    .addInput(<threng:material:13>)
    .addIngredientArrayInput(IngredientArrayBuilder.newBuilder().addIngredients([circults[3],circultConsumables[3]]))
    .addInput(<ore:dustRedstone> * 1)
    .addOutput(<threng:material:14>)
    .build();

//大规模并行处理器
RecipeBuilder.newBuilder("engineering_inscriber_parallel_processor", "engineering_inscriber", workTime, recipeCount += 1, false)
    .addEnergyPerTickInput(energyUsage * 2)
    .addInput(<threng:material:5>)
    .addIngredientArrayInput(IngredientArrayBuilder.newBuilder().addIngredients([circults[3],circultConsumables[3]]))
    .addInput(<ore:dustRedstone>)
    .addOutput(<threng:material:6>)
    .build();

for i, processor in processors {
    RecipeBuilder.newBuilder("engineering_inscriber_circult_to_processor_" + i, "engineering_inscriber", workTime, recipeCount += 1, false)
        .addEnergyPerTickInput(energyUsage)
        .addIngredientArrayInput(IngredientArrayBuilder.newBuilder().addIngredients([circults[i],circultConsumables[i]]))
        .addIngredientArrayInput(IngredientArrayBuilder.newBuilder().addIngredients([circults[3],circultConsumables[3]]))
        .addInput(<ore:dustRedstone>)
        .addOutput(processor)
        .build();
}

for i, circult in circults {
    RecipeBuilder.newBuilder("engineering_inscriber_circult_" + i, "engineering_inscriber", workTime, recipeCount += 1, false)
        .addEnergyPerTickInput(energyUsage)
        .addInput(inscriberModels[i]).setChance(0).setParallelizeUnaffected(true)
        .addInput(circultConsumables[i])
        .addOutput(circult)
        .build();
}