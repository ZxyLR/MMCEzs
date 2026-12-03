#loader crafttweaker reloadable
// 科技核心多模块
// 结构 JSON: config/modularmachinery/machinery/科技核心/

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;

// ============================================================
// [工业]大型反物质聚合器 (gongye_antimatter)
// ============================================================
RecipeBuilder.newBuilder("techcore_gongye_antimatter_batch", "gongye_antimatter", 1200)
    .addEnergyPerTickInput(200000000)
    .addItemInput(<mekanism:cosmicmatter> * 64)
    .addItemInput(<mekanism:scrapbox> * 262144)
    .addGasInput(<gas:fusionfuel> * 100000)
    .addFluidInput(<liquid:liquidsuperheatedsodium> * 100000)
    .addGasInput(<gas:unstabledimensional> * 25000)
    .addGasOutput(<gas:antimatter> * 1000)
    .addRecipeTooltip("§7宇宙物质64个、废料盒262,144个实际消耗；耗时60秒；200M RF/t")
    .addRecipeTooltip("§c废料盒需求为4096组，建议使用废料增殖机与ME物品输入总线供给")
    .addRecipeTooltip("§7两路100,000输入请使用巨型及以上仓，或对应ME总线")
    .build();

// 控制器本体
recipes.remove(<modularmachinery:gongye_antimatter_controller>);
recipes.addShaped("verx_r_25_1", <modularmachinery:gongye_antimatter_controller>, [
    [<mekanism:basicblock:8>, <mekanism:machineblock3:14>, <mekanism:basicblock:8>],
    [<mekanismecoenergistics:morealloy:7>, <contenttweaker:meng_hexin>, <mekanismecoenergistics:morealloy:7>],
    [<thermalfoundation:glass_alloy:7>, <mekanism:controlcircuit:3>, <thermalfoundation:glass_alloy:7>]
]);

