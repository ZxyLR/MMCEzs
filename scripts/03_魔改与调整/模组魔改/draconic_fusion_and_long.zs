//此资源为《科技之境》服务器官方资源。
//禁止盗用此资源，感谢您的配合。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//部分魔改来自科技先行组成员，感谢此玩家的贡献。

#loader crafttweaker reloadable
import moretweaker.draconicevolution.FusionCrafting;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.data.IData;
import mods.jei.JEI;
import mods.immersiveengineering.BlastFurnace;



FusionCrafting.remove(<draconicevolution:wyvern_helm>);
FusionCrafting.remove(<draconicevolution:wyvern_chest>);
FusionCrafting.remove(<draconicevolution:wyvern_legs>);
FusionCrafting.remove(<draconicevolution:wyvern_boots>);
FusionCrafting.remove(<draconicevolution:draconic_helm>);
FusionCrafting.remove(<draconicevolution:draconic_chest>);
FusionCrafting.remove(<draconicevolution:draconic_legs>);
FusionCrafting.remove(<draconicevolution:draconic_boots>);
FusionCrafting.remove(<draconicevolution:draconic_pick>);
FusionCrafting.remove(<draconicevolution:draconic_bow>);
FusionCrafting.remove(<draconicevolution:draconium_chest>);
FusionCrafting.remove(<draconicadditions:chaotic_bow>);
FusionCrafting.remove(<draconicadditions:chaotic_helm>);
FusionCrafting.remove(<draconicadditions:chaotic_chest>);
FusionCrafting.remove(<draconicadditions:chaotic_legs>);
FusionCrafting.remove(<draconicevolution:draconic_staff_of_power>);
FusionCrafting.remove(<draconicadditions:chaotic_staff_of_power>);



FusionCrafting.remove(<draconicevolution:wyvern_axe>);
FusionCrafting.remove(<draconicevolution:wyvern_bow>);
FusionCrafting.remove(<draconicevolution:wyvern_pick>);
FusionCrafting.remove(<draconicevolution:wyvern_shovel>);
FusionCrafting.remove(<draconicevolution:wyvern_sword>);



recipes.remove(<draconicevolution:wyvern_axe>);
recipes.remove(<draconicevolution:wyvern_bow>);
recipes.remove(<draconicevolution:wyvern_pick>);
recipes.remove(<draconicevolution:wyvern_shovel>);
recipes.remove(<draconicevolution:wyvern_sword>);

FusionCrafting.remove(<draconicevolution:draconic_bow>);
FusionCrafting.remove(<draconicevolution:draconic_staff_of_power>);


FusionCrafting.remove(<draconicevolution:draconic_helm>);
FusionCrafting.remove(<draconicevolution:draconic_chest>);
FusionCrafting.remove(<draconicevolution:draconic_legs>);
FusionCrafting.remove(<draconicevolution:draconic_boots>);


//稳定刷怪笼

recipes.remove(<draconicevolution:draconic_spawner>);

// 反应堆
FusionCrafting.remove(<draconicevolution:reactor_core>);
FusionCrafting.remove(<draconicevolution:chaos_shard>);
FusionCrafting.add(<draconicevolution:reactor_core>, <appliedenergistics2:material:47>, FusionCrafting.CHAOTIC, 102400000, 
[<ic2:nuclear:3>, <ic2:nuclear:3>, <draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>, <avaritia:resource:4>, <avaritia:resource:4>, <draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>, <ic2:nuclear:3>, <ic2:nuclear:3>]);

// 稳定反应堆
FusionCrafting.remove(<draconicadditions:chaos_stabilizer_core>);
FusionCrafting.add(<draconicadditions:chaos_stabilizer_core>, <draconicevolution:reactor_core>, FusionCrafting.CHAOTIC, 10240000000, 
[<draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>, <enderio:item_material:73>, <enderio:item_material:73>, <ic2:iridium_reflector>, <ic2:iridium_reflector>, <enderio:item_material:73>, <enderio:item_material:73>, <draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>]);


// 混沌核心
FusionCrafting.remove(<draconicevolution:chaotic_core>);
FusionCrafting.add(<draconicevolution:chaotic_core>, <draconicevolution:chaos_shard>, FusionCrafting.DRACONIC, 10240000, 
[<draconicevolution:draconic_block>, <draconicevolution:draconic_block>, <draconicevolution:draconic_block>, <draconicevolution:draconic_block>, <draconicevolution:draconic_block>, <draconicevolution:draconic_block>, <draconicevolution:awakened_core>, <draconicevolution:awakened_core>, <draconicevolution:awakened_core>, <draconicevolution:awakened_core>]);

// 觉醒龙芯
FusionCrafting.remove(<draconicevolution:awakened_core>);
FusionCrafting.remove(<minecraft:nether_star>);
FusionCrafting.add(<draconicevolution:awakened_core>, <super_solar_panels:crafting:13>, FusionCrafting.WYVERN, 10240000, 
[<draconicevolution:wyvern_core>, <draconicevolution:wyvern_core>, <draconicevolution:draconic_ingot>, <draconicevolution:draconic_ingot>, <minecraft:nether_star>, <minecraft:nether_star>, <draconicevolution:draconic_ingot>, <draconicevolution:draconic_ingot>, <draconicevolution:wyvern_core>, <draconicevolution:wyvern_core>]);


//腐化龙龙心
FusionCrafting.remove(<draconicadditions:chaos_heart>);




// 基础注入合成装置
recipes.remove(<draconicevolution:crafting_injector:0>);
recipes.addShaped("verx_r_14_1", <draconicevolution:crafting_injector:0> * 1, [[<ic2:resource:9>, <draconicevolution:draconic_core>, <ic2:resource:9>], [<minecraft:iron_block>, <ic2:misc_resource:1>, <minecraft:iron_block>],[<minecraft:iron_block>, <minecraft:iron_block>, <minecraft:iron_block>]]);

// 末影水晶
recipes.remove(<minecraft:end_crystal>);
recipes.addShaped("verx_r_14_2", <minecraft:end_crystal> * 1, [[<botania:storage:1>, <avaritia:block_resource:0>, <botania:storage:1>], [<extendedcrafting:storage:2>, <draconicevolution:awakened_core>, <extendedcrafting:storage:2>],[<botania:storage:1>, <avaritia:block_resource:0>, <botania:storage:1>]]);

// 神残魂
recipes.remove(<negorerouse:soul_soulmix>);
recipes.addShaped("verx_r_14_3", <negorerouse:soul_soulmix> * 1, [[<minecraft:beacon>, <minecraft:beacon>, <minecraft:beacon>], [<negorerouse:soul_erebus>, <minecraft:dragon_egg>, <negorerouse:soul_hercules>],[<negorerouse:soul_aritemis>, <draconicevolution:dragon_heart>, <negorerouse:soul_chronos>]]);

// 无尽磨珠
recipes.remove(<avaritiaio:grindingballinfinity>);
recipes.addShaped("verx_r_14_4", <avaritiaio:grindingballinfinity> * 10, [[null, <avaritia:resource:6>, null], [<avaritia:resource:6>, <avaritia:resource:6>, <avaritia:resource:6>],[null, <avaritia:resource:6>, null]]);

// 寰宇肉丸
mods.avaritia.ExtremeCrafting.remove(<avaritia:cosmic_meatballs>);
mods.avaritia.ExtremeCrafting.addShaped("NAMEPLACEHOLDER2132", <avaritia:cosmic_meatballs> * 1, [[<avaritia:resource:2>, <minecraft:porkchop>, <minecraft:beef>, <minecraft:mutton>, <minecraft:rabbit>, <minecraft:chicken>, <harvestcraft:cornedbeefitem>, <harvestcraft:bakedhamitem>, <twilightforest:raw_venison>], [<harvestcraft:garlicchickenitem>, <harvestcraft:fishdinneritem>, <harvestcraft:spicymustardporkitem>, <harvestcraft:maplecandiedbaconitem>, <harvestcraft:pineapplehamitem>, <harvestcraft:coconutshrimpitem>, <harvestcraft:hotdogitem>, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null]]);
