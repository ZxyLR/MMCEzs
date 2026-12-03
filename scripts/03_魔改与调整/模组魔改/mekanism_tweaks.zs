//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

#loader crafttweaker reloadable

// 激光牵引光束
recipes.remove(<mekanism:machineblock2:15>);
recipes.addShaped("verx_r_15_1", <mekanism:machineblock2:15> * 1, [[<mekanism:controlcircuit:3>, <mekanism:controlcircuit:4>, <mekanism:controlcircuit:3>], [<mekanism:cosmicalloy>, <mekanism:machineblock2:14>, <mekanism:cosmicalloy>],[<mekanism:controlcircuit:3>, <mekanism:atomicalloy>, <mekanism:controlcircuit:3>]]);

// 热力蒸馏方块
recipes.remove(<mekanism:basicblock2:0>);
recipes.addShaped("verx_r_15_2", <mekanism:basicblock2:0> * 1, [[<mekanism:basicblock:0>, <mekanism:ingot:4>, <mekanism:basicblock:0>], [<mekanism:ingot:4>, <mekanism:atomicalloy>, <mekanism:ingot:4>],[<mekanism:basicblock:0>, <mekanism:ingot:4>, <mekanism:basicblock:0>]]);

// 化学氧化机
recipes.remove(<mekanism:machineblock2:1>);
recipes.addShaped("verx_r_15_3", <mekanism:machineblock2:1> * 1, [[<mekanism:enrichedalloy>, <mekanism:controlcircuit:1>, <mekanism:enrichedalloy>], [<mekanism:gastank:0>, <mekanism:basicblock:9>, <mekanism:gastank:0>],[<mekanism:enrichedalloy>, <mekanism:controlcircuit:1>, <mekanism:enrichedalloy>]]);

