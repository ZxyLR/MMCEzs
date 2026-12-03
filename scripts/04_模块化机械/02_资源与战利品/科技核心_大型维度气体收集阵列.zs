#loader crafttweaker reloadable
// 科技核心多模块
// 结构 JSON: config/modularmachinery/machinery/科技核心/

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;

// ============================================================
// [工业]大型维度气体收集阵列 (gongye_dimensional_collector)
// ============================================================
RecipeBuilder.newBuilder("techcore_gongye_dimensional_collector_unstable", "gongye_dimensional_collector", 10)
    .setParallelized(false)
    .addEnergyPerTickInput(1000000)
    .addGasOutput(<gas:unstabledimensional> * 16384)
    .addRecipeTooltip("§7每10 tick产出16,384 mB不稳定维度气体")
    .addRecipeTooltip("§7每秒32,768 mB；耗电1M RF/t")
    .addRecipeTooltip("§7每批耗电10M RF")
    .addRecipeTooltip("§7气体输出仓需有16,384 mB空位")
    .build();

// 控制器本体
recipes.remove(<modularmachinery:gongye_dimensional_collector_controller>);
recipes.addShaped("verx_r_26_1", <modularmachinery:gongye_dimensional_collector_controller>, [
    [<mekanism:basicblock:8>, <mekanism:machineblock3:14>, <mekanism:basicblock:8>],
    [<mekanism:atomicalloy>, <contenttweaker:meng_hexin>, <mekanism:atomicalloy>],
    [<mekanism:basicblock:7>, <mekanism:controlcircuit:3>, <mekanism:basicblock:7>]
]);

