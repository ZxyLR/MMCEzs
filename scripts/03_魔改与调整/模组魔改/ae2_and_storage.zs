//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

#loader crafttweaker reloadable

// 分子装配室
recipes.remove(<appliedenergistics2:molecular_assembler>);
recipes.addShaped("verx_r_5_1", <appliedenergistics2:molecular_assembler> * 1, [[<ore:ingotSteel>, <appliedenergistics2:quartz_vibrant_glass>, <ore:ingotSteel>], [<appliedenergistics2:material:44>, <minecraft:crafting_table>, <appliedenergistics2:material:43>],[<ore:ingotSteel>, <appliedenergistics2:quartz_vibrant_glass>, <ore:ingotSteel>]]);


//安全终端
recipes.addShaped("verx_r_5_2", <appliedenergistics2:security_station> * 1, [
[<minecraft:iron_ingot>, <appliedenergistics2:drive>, <minecraft:iron_ingot>],
[<appliedenergistics2:part:16>, <appliedenergistics2:material:37>, <appliedenergistics2:part:16>],
[<minecraft:iron_ingot>, <appliedenergistics2:material:24>, <minecraft:iron_ingot>]]);

// 大型分子IO端口
recipes.remove(<threng:big_assembler:5>);
recipes.addShaped("verx_r_5_3", <threng:big_assembler:5> * 1, [
[<threng:big_assembler>, <minecraft:hopper>, <threng:big_assembler>], 
[<appliedenergistics2:part:16>, <appliedenergistics2:crafting_storage_64k>, <appliedenergistics2:part:16>],
[<threng:big_assembler>, <minecraft:chest>, <threng:big_assembler>]]);


// 热能离心机
recipes.remove(<ic2:te:52>);
recipes.addShaped("verx_r_5_4", <ic2:te:52> * 1, [[<ic2:crafting:5>, <ic2:crafting:1>, <ic2:crafting:5>], [<minecraft:iron_ingot>, <ic2:resource:12>, <minecraft:iron_ingot>],[<minecraft:iron_ingot>, <ic2:crafting:6>, <minecraft:iron_ingot>]]);

// Infinitato
recipes.remove(<avaritia:infinitato>);
mods.avaritia.ExtremeCrafting.addShaped("NAMEPLACEHOLDER222", <avaritia:infinitato> * 1, [[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>], [<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <avaritia:resource:5>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <avaritia:resource:5>, <avaritia:resource:5>, <avaritia:resource:5>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <avaritia:resource:5>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>],[<botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>, <botania:tinypotato>]]);

// 物质生成机
recipes.remove(<ic2:te:61>);
recipes.addShaped("verx_r_5_5", <ic2:te:61> * 1, [[<mets:super_circuit>, <super_solar_panels:crafting:23>, <mets:living_circuit>], [<super_solar_panels:crafting:44>, <ic2:resource:13>, <super_solar_panels:crafting:44>],[<mets:living_circuit>, <super_solar_panels:crafting:23>, <mets:super_circuit>]]);

// 模式存储机
recipes.remove(<ic2:te:62>);
recipes.addShaped("verx_r_5_6", <ic2:te:62> * 1, [[<avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>], [<super_solar_panels:crafting:23>, <ic2:resource:13>, <super_solar_panels:crafting:23>],[<super_solar_panels:crafting:44>, <mets:super_circuit>, <super_solar_panels:crafting:44>]]);

// 复制机
recipes.remove(<ic2:te:63>);
recipes.addShaped("verx_r_5_7", <ic2:te:63> * 1, [[<super_solar_panels:crafting:23>, <super_solar_panels:crafting:23>, <super_solar_panels:crafting:23>], [<mets:nano_living_metal>, <ic2:resource:13>, <mets:nano_living_metal>],[<avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>]]);

// 模式扫描机
recipes.remove(<ic2:te:64>);
recipes.addShaped("verx_r_5_8", <ic2:te:64> * 1, [[<mets:nano_living_metal>, <mets:super_lapotron_crystal>, <mets:nano_living_metal>], [<super_solar_panels:crafting:44>, <ic2:resource:13>, <super_solar_panels:crafting:44>],[<mets:super_circuit>, <mekanism:cosmicalloy>, <mets:super_circuit>]]);

// 宇宙合金
recipes.remove(<mekanism:cosmicalloy>);
recipes.addShaped("verx_r_5_9", <mekanism:cosmicalloy> * 1, [[null, null, null], [<mekanismecoenergistics:morecontrolcircuit:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morecontrolcircuit:9>],[null, null, null]]);

// §e创造控制电路
recipes.remove(<mekanism:controlcircuit:4>);
recipes.addShaped("verx_r_5_10", <mekanism:controlcircuit:4> * 1, [[null, null, null], [<mekanism:cosmicalloy>, <mekanismecoenergistics:morecontrolcircuit:9>, <mekanism:cosmicalloy>],[null, null, null]]);