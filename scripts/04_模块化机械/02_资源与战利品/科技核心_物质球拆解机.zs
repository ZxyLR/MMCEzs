#loader crafttweaker reloadable
// 科技核心多模块
// 结构 JSON: config/modularmachinery/machinery/科技核心/物质球拆解机.json
// 需要 mods 中的 TechCore-1.0.0.jar（TechCore 模组）

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.techcore.MatterUnpacker;

MatterUnpacker.register();


// 控制器本体
recipes.remove(<modularmachinery:matter_unpacker_controller>);
recipes.addShaped("verx_r_28_1", <modularmachinery:matter_unpacker_controller>, [
    [<minecraft:iron_block>, <minecraft:piston>, <minecraft:iron_block>],
    [<minecraft:hopper>, <mekanism:controlcircuit:1>, <minecraft:hopper>],
    [<minecraft:iron_block>, <minecraft:piston>, <minecraft:iron_block>]
]);

// JEI 展示条目；实际拆包由 TechCore 的 MatterUnpacker 处理
RecipeBuilder.newBuilder("techcore_matter_unpacker_jei", "matter_unpacker", 1)
    .setParallelized(false)
    .addItemInput(<avaritia:matter_cluster>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        event.setFailed("投入物质球即可自动拆解");
    })
    .addRecipeTooltip("§7投入物质球后自动拆包，无需供电")
    .addRecipeTooltip("§7球内物品送入输出仓，保留原物品数据")
    .build();
