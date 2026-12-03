// --- oredict_fix.zs ---
mods.mekanism.crusher.removeRecipe(<actuallyadditions:item_dust:3>);
mods.mekanism.crusher.addRecipe(<minecraft:emerald>, <mekanismecoenergistics:moredust:1>);
mods.mekanism.crusher.addRecipe(<minecraft:dye:4>, <mekanismecoenergistics:moredust>);
mods.mekanism.enrichment.addRecipe(<minecraft:emerald>, <mekanismecoenergistics:morecompressed:1>);
mods.mekanism.enrichment.addRecipe(<minecraft:dye:4>, <mekanismecoenergistics:morecompressed>);
mods.mekanism.enrichment.addRecipe(<minecraft:gold_ingot>, <mekanismecoenergistics:morecompressed:3>);

// --- qjs_oredict_convert.zs ---
<ore:dustLapis>.add(<mekanismecoenergistics:moredust>);

// --- flux_cluster_recipe.zs ---
recipes.addShaped("verx_r_11_1", <fluxnetworks:flux> * 8, [[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>],[<minecraft:redstone>, <minecraft:obsidian>, <minecraft:redstone>], [<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>]]);

// --- non_recipes_fix.zs ---
recipes.addShaped("verx_r_17_1", <modularmachineryaddons:blockdimensionproviderinput>, [[<minecraft:iron_ingot>, <minecraft:dye:4>, <minecraft:emerald>],[<minecraft:dye:4>, <minecraft:emerald>, <minecraft:dye:4>], [<minecraft:emerald>, <minecraft:dye:4>, <minecraft:iron_ingot>]]);
recipes.addShaped("verx_r_17_2", <mekanism:basicblock3:1>, [[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>],[<minecraft:iron_ingot>, <minecraft:emerald>, <minecraft:iron_ingot>], [<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>]]);

// --- steller_container_add_recipes.zs ---
recipes.addShaped("verx_r_19_1", <modularmachinery:blockconstellationprovider>, [[<minecraft:dye:4>, <minecraft:emerald>, <minecraft:iron_ingot>],[<minecraft:iron_ingot>, <contenttweaker:ji_xie_bi_1>, <minecraft:dye:4>], [<minecraft:dye:4>, <minecraft:emerald>, <minecraft:iron_ingot>]]);

// --- vanilla_ignot.zs ---
recipes.addShaped("verx_r_20_1", <ic2:resource:15>, [[<thermalfoundation:material:130>, <thermalfoundation:material:130>, <thermalfoundation:material:130>],[<thermalfoundation:material:130>, <thermalfoundation:material:130>, <thermalfoundation:material:130>], [<thermalfoundation:material:130>, <thermalfoundation:material:130>, <thermalfoundation:material:130>]]);
recipes.addShaped("verx_r_20_2", <ic2:resource:9>, [[<thermalfoundation:material:129>, <thermalfoundation:material:129>, <thermalfoundation:material:129>],[<thermalfoundation:material:129>, <thermalfoundation:material:129>, <thermalfoundation:material:129>], [<thermalfoundation:material:129>, <thermalfoundation:material:129>, <thermalfoundation:material:129>]]);
recipes.addShaped("verx_r_20_3", <ic2:resource:7>, [[<thermalfoundation:material:131>, <thermalfoundation:material:131>, <thermalfoundation:material:131>],[<thermalfoundation:material:131>, <thermalfoundation:material:131>, <thermalfoundation:material:131>], [<thermalfoundation:material:131>, <thermalfoundation:material:131>, <thermalfoundation:material:131>]]);
recipes.addShaped("verx_r_20_4", <ic2:resource:6>, [[<thermalfoundation:material:128>, <thermalfoundation:material:128>, <thermalfoundation:material:128>],[<thermalfoundation:material:128>, <thermalfoundation:material:128>, <thermalfoundation:material:128>], [<thermalfoundation:material:128>, <thermalfoundation:material:128>, <thermalfoundation:material:128>]]);

// --- BAN/addpam.zs ---
recipes.addShaped("verx_r_7_1", <mekanism:salt>, [[<harvestcraft:freshwateritem>, <harvestcraft:saucepanitem>, null],[null, null, null], [null, null, null]]);
recipes.remove(<modularrouters:module:13>);
// 2换2：1个格子放2个材料，输出2个成品
recipes.addShaped("verx_r_7_2", <super_solar_panels:crafting:11> * 2, [[<thermalfoundation:material:135>, <thermalfoundation:material:135>, null],[null, null, null], [null, null, null]]);
recipes.addShaped("verx_r_7_3", <thermalfoundation:material:135>, [[<super_solar_panels:crafting:11>, null, null],[null, null, null], [null, null, null]]);

// --- recipes.zs ---
recipes.remove(<tconevo:material>);
recipes.addShaped("verx_r_18_1", <tconevo:material>, [[<taiga:solarium_ingot>, <taiga:nucleum_ingot>, <taiga:lumix_ingot>],[<extrabotany:material:1>, <thaumictinkerer:kamiresource:3>, <taiga:nihilite_ingot>], [<avaritia:resource:1>, <avaritia:resource:4>, null]]);
//File End
