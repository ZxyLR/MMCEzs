//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

// ME机械流体输出总线
recipes.remove(<modularmachinery:blockmefluidoutputbus>);
recipes.addShaped("verx_r_16_1", <modularmachinery:blockmefluidoutputbus> * 1, [[null, null, null], [null, <modularmachinery:blockmefluidinputbus>, null],[null, null, null]]);

// ME机械物品输出总线
recipes.remove(<modularmachinery:blockmeitemoutputbus>);
recipes.addShaped("verx_r_16_2", <modularmachinery:blockmeitemoutputbus> * 1, [[null, null, null], [null, <modularmachinery:blockmeiteminputbus>, null],[null, null, null]]);

// 机械齿轮箱
recipes.remove(<modularmachinery:blockcasing:3>);
recipes.addShaped("verx_r_16_3", <modularmachinery:blockcasing:3> * 1, [[<thermalfoundation:material:24>, <modularmachinery:itemmodularium>, <thermalfoundation:material:24>], [<modularmachinery:itemmodularium>, <thermalfoundation:material:26>, <modularmachinery:itemmodularium>],[<thermalfoundation:material:24>, <modularmachinery:itemmodularium>, <thermalfoundation:material:24>]]);

// 微型物品输入仓
recipes.remove(<modularmachinery:blockinputbus:0>);
recipes.addShaped("verx_r_16_4", <modularmachinery:blockinputbus:0> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <minecraft:chest>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 小型物品输入仓
recipes.remove(<modularmachinery:blockinputbus:1>);
recipes.addShaped("verx_r_16_5", <modularmachinery:blockinputbus:1> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:0>, <modularmachinery:itemmodularium>], [<modularmachinery:blockinputbus:0>, <appliedenergistics2:material:35>, <modularmachinery:blockinputbus:0>],[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:0>, <modularmachinery:itemmodularium>]]);

// 中型物品输入仓
recipes.remove(<modularmachinery:blockinputbus:2>);
recipes.addShaped("verx_r_16_6", <modularmachinery:blockinputbus:2> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:1>, <modularmachinery:itemmodularium>], [<modularmachinery:blockinputbus:1>, <appliedenergistics2:material:36>, <modularmachinery:blockinputbus:1>],[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:1>, <modularmachinery:itemmodularium>]]);

// 强化物品输入仓
recipes.remove(<modularmachinery:blockinputbus:3>);
recipes.addShaped("verx_r_16_7", <modularmachinery:blockinputbus:3> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:2>, <modularmachinery:itemmodularium>], [<modularmachinery:blockinputbus:2>, <appliedenergistics2:material:37>, <modularmachinery:blockinputbus:2>],[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:2>, <modularmachinery:itemmodularium>]]);

// 大型物品输入仓
recipes.remove(<modularmachinery:blockinputbus:4>);
recipes.addShaped("verx_r_16_8", <modularmachinery:blockinputbus:4> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:3>, <modularmachinery:itemmodularium>], [<modularmachinery:blockinputbus:3>, <appliedenergistics2:material:38>, <modularmachinery:blockinputbus:3>],[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:3>, <modularmachinery:itemmodularium>]]);

// 巨型物品输入仓
recipes.remove(<modularmachinery:blockinputbus:5>);
recipes.addShaped("verx_r_16_9", <modularmachinery:blockinputbus:5> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:4>, <modularmachinery:itemmodularium>], [<modularmachinery:blockinputbus:4>, <nae2:material:1>, <modularmachinery:blockinputbus:4>],[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:4>, <modularmachinery:itemmodularium>]]);

// 超级物品输入仓
recipes.remove(<modularmachinery:blockinputbus:6>);
recipes.addShaped("verx_r_16_10", <modularmachinery:blockinputbus:6> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:5>, <modularmachinery:itemmodularium>], [<modularmachinery:blockinputbus:5>, <nae2:material:2>, <modularmachinery:blockinputbus:5>],[<modularmachinery:itemmodularium>, <modularmachinery:blockinputbus:5>, <modularmachinery:itemmodularium>]]);

// 微型物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:0>);
recipes.addShaped("verx_r_16_11", <modularmachinery:blockoutputbus:0> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:0>, null],[null, null, null]]);

// 小型物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:1>);
recipes.addShaped("verx_r_16_12", <modularmachinery:blockoutputbus:1> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:1>, null],[null, null, null]]);

// 中型物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:2>);
recipes.addShaped("verx_r_16_13", <modularmachinery:blockoutputbus:2> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:2>, null],[null, null, null]]);

// 强化物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:3>);
recipes.addShaped("verx_r_16_14", <modularmachinery:blockoutputbus:3> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:3>, null],[null, null, null]]);

// 大型物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:4>);
recipes.addShaped("verx_r_16_15", <modularmachinery:blockoutputbus:4> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:4>, null],[null, null, null]]);

// 巨型物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:5>);
recipes.addShaped("verx_r_16_16", <modularmachinery:blockoutputbus:5> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:5>, null],[null, null, null]]);

// 超级物品输出仓
recipes.remove(<modularmachinery:blockoutputbus:6>);
recipes.addShaped("verx_r_16_17", <modularmachinery:blockoutputbus:6> * 1, [[null, null, null], [null, <modularmachinery:blockinputbus:6>, null],[null, null, null]]);

// 微型流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:0>);
recipes.addShaped("verx_r_16_18", <modularmachinery:blockfluidinputhatch:0> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <minecraft:water_bucket>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 小型流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:1>);
recipes.addShaped("verx_r_16_19", <modularmachinery:blockfluidinputhatch:1> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:0>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:0>, <appliedenergistics2:material:54>, <modularmachinery:blockfluidinputhatch:0>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:0>, <modularmachinery:itemmodularium>]]);

// 中型流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:2>);
recipes.addShaped("verx_r_16_20", <modularmachinery:blockfluidinputhatch:2> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:1>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:1>, <appliedenergistics2:material:55>, <modularmachinery:blockfluidinputhatch:1>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:1>, <modularmachinery:itemmodularium>]]);

// 强化流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:3>);
recipes.addShaped("verx_r_16_21", <modularmachinery:blockfluidinputhatch:3> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:2>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:2>, <appliedenergistics2:material:56>, <modularmachinery:blockfluidinputhatch:2>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:2>, <modularmachinery:itemmodularium>]]);

// 大型流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:4>);
recipes.addShaped("verx_r_16_22", <modularmachinery:blockfluidinputhatch:4> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:3>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:3>, <appliedenergistics2:material:57>, <modularmachinery:blockfluidinputhatch:3>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:3>, <modularmachinery:itemmodularium>]]);

// 巨型流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:5>);
recipes.addShaped("verx_r_16_23", <modularmachinery:blockfluidinputhatch:5> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:4>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:4>, <nae2:material:5>, <modularmachinery:blockfluidinputhatch:4>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:4>, <modularmachinery:itemmodularium>]]);

// 超级流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:6>);
recipes.addShaped("verx_r_16_24", <modularmachinery:blockfluidinputhatch:6> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:5>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:5>, <nae2:material:6>, <modularmachinery:blockfluidinputhatch:5>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:5>, <modularmachinery:itemmodularium>]]);

// 真空流体输入仓
recipes.remove(<modularmachinery:blockfluidinputhatch:7>);
recipes.addShaped("verx_r_16_25", <modularmachinery:blockfluidinputhatch:7> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:6>, <modularmachinery:itemmodularium>], [<modularmachinery:blockfluidinputhatch:6>, <nae2:material:7>, <modularmachinery:blockfluidinputhatch:6>],[<modularmachinery:itemmodularium>, <modularmachinery:blockfluidinputhatch:6>, <modularmachinery:itemmodularium>]]);

// 微型流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:0>);
recipes.addShaped("verx_r_16_26", <modularmachinery:blockfluidoutputhatch:0> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:0>, null],[null, null, null]]);

// 小型流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:1>);
recipes.addShaped("verx_r_16_27", <modularmachinery:blockfluidoutputhatch:1> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:1>, null],[null, null, null]]);

// 中型流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:2>);
recipes.addShaped("verx_r_16_28", <modularmachinery:blockfluidoutputhatch:2> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:2>, null],[null, null, null]]);

// 强化流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:3>);
recipes.addShaped("verx_r_16_29", <modularmachinery:blockfluidoutputhatch:3> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:3>, null],[null, null, null]]);

// 大型流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:4>);
recipes.addShaped("verx_r_16_30", <modularmachinery:blockfluidoutputhatch:4> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:4>, null],[null, null, null]]);

// 巨型流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:5>);
recipes.addShaped("verx_r_16_31", <modularmachinery:blockfluidoutputhatch:5> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:5>, null],[null, null, null]]);

// 超级流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:6>);
recipes.addShaped("verx_r_16_32", <modularmachinery:blockfluidoutputhatch:6> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:6>, null],[null, null, null]]);

// 真空流体输出仓
recipes.remove(<modularmachinery:blockfluidoutputhatch:7>);
recipes.addShaped("verx_r_16_33", <modularmachinery:blockfluidoutputhatch:7> * 1, [[null, null, null], [null, <modularmachinery:blockfluidinputhatch:7>, null],[null, null, null]]);

// 微型能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:0>);
recipes.addShaped("verx_r_16_34", <modularmachinery:blockenergyinputhatch:0> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanism:controlcircuit:0>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 小型能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:1>);
recipes.addShaped("verx_r_16_35", <modularmachinery:blockenergyinputhatch:1> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanism:controlcircuit:1>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 中型能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:2>);
recipes.addShaped("verx_r_16_36", <modularmachinery:blockenergyinputhatch:2> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanism:controlcircuit:2>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 强化能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:3>);
recipes.addShaped("verx_r_16_37", <modularmachinery:blockenergyinputhatch:3> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanismecoenergistics:morecontrolcircuit:0>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 大型能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:4>);
recipes.addShaped("verx_r_16_38", <modularmachinery:blockenergyinputhatch:4> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanismecoenergistics:morecontrolcircuit:1>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 巨型能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:5>);
recipes.addShaped("verx_r_16_39", <modularmachinery:blockenergyinputhatch:5> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanismecoenergistics:morecontrolcircuit:2>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 超级能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:6>);
recipes.addShaped("verx_r_16_40", <modularmachinery:blockenergyinputhatch:6> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanismecoenergistics:morecontrolcircuit:3>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 终极能源输入仓
recipes.remove(<modularmachinery:blockenergyinputhatch:7>);
recipes.addShaped("verx_r_16_41", <modularmachinery:blockenergyinputhatch:7> * 1, [[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>], [<modularmachinery:itemmodularium>, <mekanismecoenergistics:morecontrolcircuit:4>, <modularmachinery:itemmodularium>],[<modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>, <modularmachinery:itemmodularium>]]);

// 微型能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:0>);
recipes.addShaped("verx_r_16_42", <modularmachinery:blockenergyoutputhatch:0> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:0>, null],[null, null, null]]);

// 小型能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:1>);
recipes.addShaped("verx_r_16_43", <modularmachinery:blockenergyoutputhatch:1> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:1>, null],[null, null, null]]);

// 中型能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:2>);
recipes.addShaped("verx_r_16_44", <modularmachinery:blockenergyoutputhatch:2> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:2>, null],[null, null, null]]);

// 强化能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:3>);
recipes.addShaped("verx_r_16_45", <modularmachinery:blockenergyoutputhatch:3> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:3>, null],[null, null, null]]);

// 大型能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:4>);
recipes.addShaped("verx_r_16_46", <modularmachinery:blockenergyoutputhatch:4> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:4>, null],[null, null, null]]);

// 巨型能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:5>);
recipes.addShaped("verx_r_16_47", <modularmachinery:blockenergyoutputhatch:5> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:5>, null],[null, null, null]]);

// 超级能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:6>);
recipes.addShaped("verx_r_16_48", <modularmachinery:blockenergyoutputhatch:6> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:6>, null],[null, null, null]]);

// 终极能源输出仓
recipes.remove(<modularmachinery:blockenergyoutputhatch:7>);
recipes.addShaped("verx_r_16_49", <modularmachinery:blockenergyoutputhatch:7> * 1, [[null, null, null], [null, <modularmachinery:blockenergyinputhatch:7>, null],[null, null, null]]);


// §a并行控制器
recipes.remove(<modularmachinery:blockparallelcontroller:0>);
recipes.addShaped("verx_r_16_50", <modularmachinery:blockparallelcontroller:0> * 1, [[<ic2:upgrade:0>, <appliedenergistics2:crafting_accelerator>, <ic2:upgrade:0>], [<appliedenergistics2:crafting_accelerator>, <contenttweaker:meng_hexin>, <appliedenergistics2:crafting_accelerator>],[<ic2:upgrade:0>, <appliedenergistics2:crafting_accelerator>, <ic2:upgrade:0>]]);

// §6强化并行控制器
recipes.remove(<modularmachinery:blockparallelcontroller:1>);
recipes.addShaped("verx_r_16_51", <modularmachinery:blockparallelcontroller:1> * 1, [[<appliedenergistics2:material:30>, <modularmachinery:blockparallelcontroller:0>, <mekanism:speedupgrade>], [<modularmachinery:blockparallelcontroller:0>, <threng:material:6>, <modularmachinery:blockparallelcontroller:0>],[<nae2:coprocessor_4x>, <modularmachinery:blockparallelcontroller:0>, <nae2:coprocessor_4x>]]);

// §b精英并行控制器
recipes.remove(<modularmachinery:blockparallelcontroller:2>);
recipes.addShaped("verx_r_16_52", <modularmachinery:blockparallelcontroller:2> * 1, [[<appliedenergistics2:material:30>, <modularmachinery:blockparallelcontroller:1>, <mekanism:speedupgrade>], [<modularmachinery:blockparallelcontroller:1>, <threng:material:6>, <modularmachinery:blockparallelcontroller:1>],[<nae2:coprocessor_16x>, <modularmachinery:blockparallelcontroller:1>, <nae2:coprocessor_16x>]]);

// §5超级并行控制器
recipes.remove(<modularmachinery:blockparallelcontroller:3>);
recipes.addShaped("verx_r_16_53", <modularmachinery:blockparallelcontroller:3> * 1, [[<appliedenergistics2:material:30>, <modularmachinery:blockparallelcontroller:2>, <mekanism:speedupgrade>], [<modularmachinery:blockparallelcontroller:2>, <threng:material:6>, <modularmachinery:blockparallelcontroller:2>],[<nae2:coprocessor_64x>, <modularmachinery:blockparallelcontroller:2>, <nae2:coprocessor_64x>]]);

// §c终极并行控制器
recipes.remove(<modularmachinery:blockparallelcontroller:4>);
recipes.addShaped("verx_r_16_54", <modularmachinery:blockparallelcontroller:4> * 1, [[<modularmachinery:blockparallelcontroller:3>, <mekanism:speedupgrade>, <modularmachinery:blockparallelcontroller:3>], [<appliedenergistics2:material:30>, <threng:material:6>, <appliedenergistics2:material:30>],[<modularmachinery:blockparallelcontroller:3>, <mekanism:speedupgrade>, <modularmachinery:blockparallelcontroller:3>]]);

// §a升级总线
recipes.remove(<modularmachinery:blockupgradebus:0>);
recipes.addShaped("verx_r_16_55", <modularmachinery:blockupgradebus:0> * 1, [[<mekanism:speedupgrade>, <mekanismecoenergistics:morealloy:0>, <mekanism:energyupgrade>], [<mekanismecoenergistics:morealloy:0>, <contenttweaker:meng_hexin>, <mekanismecoenergistics:morealloy:0>],[<mekanism:speedupgrade>, <mekanismecoenergistics:morealloy:0>, <mekanism:energyupgrade>]]);

// §6强化升级总线
recipes.remove(<modularmachinery:blockupgradebus:1>);
recipes.addShaped("verx_r_16_56", <modularmachinery:blockupgradebus:1> * 1, [[<mekanism:speedupgrade>, <modularmachinery:blockupgradebus:0>, <mekanism:energyupgrade>], [<modularmachinery:blockupgradebus:0>, <mekanismecoenergistics:morealloy:4>, <modularmachinery:blockupgradebus:0>],[<mekanism:speedupgrade>, <modularmachinery:blockupgradebus:0>, <mekanism:energyupgrade>]]);

// §b精英升级总线
recipes.remove(<modularmachinery:blockupgradebus:2>);
recipes.addShaped("verx_r_16_57", <modularmachinery:blockupgradebus:2> * 1, [[<mekanism:speedupgrade>, <modularmachinery:blockupgradebus:1>, <mekanism:energyupgrade>], [<modularmachinery:blockupgradebus:1>, <mekanismecoenergistics:morealloy:6>, <modularmachinery:blockupgradebus:1>],[<mekanism:speedupgrade>, <modularmachinery:blockupgradebus:1>, <mekanism:energyupgrade>]]);

// §5超级升级总线
recipes.remove(<modularmachinery:blockupgradebus:3>);
recipes.addShaped("verx_r_16_58", <modularmachinery:blockupgradebus:3> * 1, [[<mekanism:speedupgrade>, <modularmachinery:blockupgradebus:2>, <mekanism:energyupgrade>], [<modularmachinery:blockupgradebus:2>, <mekanismecoenergistics:morealloy:8>, <modularmachinery:blockupgradebus:2>],[<mekanism:speedupgrade>, <modularmachinery:blockupgradebus:2>, <mekanism:energyupgrade>]]);

// §e终极升级总线
recipes.remove(<modularmachinery:blockupgradebus:4>);
recipes.addShaped("verx_r_16_59", <modularmachinery:blockupgradebus:4> * 1, [[<mekanism:energyupgrade>, <mekanism:speedupgrade>, <mekanism:energyupgrade>], [<modularmachinery:blockupgradebus:3>, <mekanism:cosmicalloy>, <modularmachinery:blockupgradebus:3>],[<modularmachinery:blockupgradebus:3>, <mekanism:speedupgrade>, <modularmachinery:blockupgradebus:3>]]);

// 魔力输入仓
recipes.remove(<modularmachinery:blockmanaproviderinput>);
recipes.addShaped("verx_r_16_60", <modularmachinery:blockmanaproviderinput> * 1, [[<botania:manaresource:14>, <botania:spreader:3>, <botania:manaresource:4>], [<botania:spreader:3>, <botania:storage:2>, <botania:spreader:3>],[<botania:manaresource:4>, <botania:spreader:3>, <botania:manaresource:14>]]);

// 魔力输出仓
recipes.remove(<modularmachinery:blockmanaprovideroutput>);
recipes.addShaped("verx_r_16_61", <modularmachinery:blockmanaprovideroutput> * 1, [[<botania:manaresource:14>, <botania:pylon:2>, <botania:manaresource:14>], [<botania:pylon:2>, <botania:storage:2>, <botania:pylon:2>],[<botania:manaresource:14>, <botania:pylon:2>, <botania:manaresource:14>]]);

// 红线
recipes.remove(<botania:manaresource:12>);
recipes.addShaped("verx_r_16_62", <botania:manaresource:12> * 1, [[<minecraft:redstone_block>, <minecraft:string>, null], [<botania:manaresource:9>, <botania:manaresource:8>, null],[null, null, null]]);

recipes.remove(<botania:shimmerrock>);
recipes.addShaped("verx_r_16_63", <botania:shimmerrock> * 1, [[<botania:livingrock:0>, <botania:manaresource:1>, null], [<botania:manaresource:2>, <botania:manaresource:0>, null],[null, null, null]]);
