// --- eternal_tweaks.zs ---
mods.avaritia.ExtremeCrafting.remove(<eternalsingularity:eternal_singularity>);
mods.extendedcrafting.TableCrafting.addShaped(4, <eternalsingularity:eternal_singularity>, [
	[<avaritia:singularity>, <avaritia:singularity:1>, <avaritia:singularity:2>, <avaritia:singularity:3>, <avaritia:singularity:4>, <avaritia:singularity:5>, <avaritia:singularity:6>, <avaritia:singularity:7>, <avaritia:singularity:8>], 
	[<avaritia:singularity:9>, <jaopca:item_singularityaluminium>, <jaopca:item_singularityardite>, <jaopca:item_singularityastralstarmetal>, <jaopca:item_singularitycobalt>, <jaopca:item_singularitydraconium>, <jaopca:item_singularitymithril>, <jaopca:item_singularityosmium>, <jaopca:item_singularitytitanium>], 
	[<jaopca:item_singularityuranium>, <jaopca:item_singularityamber>, <jaopca:item_singularityamethyst>, <jaopca:item_singularityapatite>, <jaopca:item_singularityaquamarine>, <jaopca:item_singularitycertusquartz>, <jaopca:item_singularitychargedcertusquartz>, <jaopca:item_singularitycoal>, <jaopca:item_singularitydimensionalshard>], 
	[null, null, null, null, null, null, null, null, null], 
	[null, null, null, null, null, null, null, null, null], 
	[null, null, null, null, null, null, null, null, null]
]);

// --- add/无尽煲.zs ---
// 超级煲
recipes.remove(<avaritia:ultimate_stew>);
mods.avaritia.ExtremeCrafting.remove(<avaritia:ultimate_stew>);

mods.avaritia.ExtremeCrafting.addShaped("NAMEPLACEHOLDER23213", <avaritia:ultimate_stew> * 9, [[<minecraft:golden_apple:0>, <minecraft:fish:0>, <minecraft:fish:1>, <minecraft:fish:2>, <minecraft:fish:3>, <minecraft:poisonous_potato>, <minecraft:carrot>, <minecraft:golden_carrot>, <minecraft:potato>], [<minecraft:wheat>, <minecraft:beetroot>, <minecraft:melon_block>, <minecraft:pumpkin>, <minecraft:cactus>, <minecraft:reeds>, <minecraft:apple>, <minecraft:bread>, <minecraft:cookie>],[<minecraft:porkchop>, <minecraft:beef>, <minecraft:pumpkin_pie>, <harvestcraft:blackberryitem>, <harvestcraft:blueberryitem>, <harvestcraft:raspberryitem>, <harvestcraft:strawberryitem>, <harvestcraft:barleyitem>, <harvestcraft:oatsitem>],[<harvestcraft:ryeitem>, <harvestcraft:bambooshootitem>, <harvestcraft:cornitem>, <harvestcraft:cucumberitem>, <harvestcraft:zucchiniitem>, <harvestcraft:beetitem>, <harvestcraft:onionitem>, <harvestcraft:caulifloweritem>, <harvestcraft:sweetpotatoitem>],[<harvestcraft:garlicitem>, <harvestcraft:gingeritem>, <harvestcraft:peanutitem>, <harvestcraft:broccoliitem>, <harvestcraft:lettuceitem>, <harvestcraft:eggplantitem>, <harvestcraft:tomatoitem>, <harvestcraft:bellpepperitem>, <harvestcraft:grapeitem>],[<harvestcraft:amaranthitem>, <harvestcraft:cranberryitem>, <harvestcraft:pineappleitem>, <harvestcraft:greengrapeitem>, <harvestcraft:huckleberryitem>, <harvestcraft:figitem>, <harvestcraft:grapefruititem>, <harvestcraft:papayaitem>, <harvestcraft:mulberryitem>],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null]]);

// --- 模块化配方/奇点.zs ---
//output = 生成的物品
//input = 输入的物品
//inputCount = 所需要的输入物品数量
//catalyst = 所需要的催化剂
//rfCost = 压缩机制作物品所消耗的能量
//rfRate =（可选）在制作阶段消耗RF的速率
//rfCost / rfRate = 制作所需要的时间；如果没有指定，将采用默认值。

//压缩物质
mods.extendedcrafting.CompressionCrafting.addRecipe
(<contenttweaker:item40>, <appliedenergistics2:material:47>, 10000, <extendedcrafting:material:12>, 10000);

// --- avaritia_block_ninetoone.zs ---
recipes.addShaped("verx_r_6_1", <avaritia:resource:6> * 9, [[null, null, null],[null, <avaritia:block_resource:1>, null], [null, null, null]]);
