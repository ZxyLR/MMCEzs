//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

#loader crafttweaker reloadable

recipes.remove(<quantumstorage:trashcan>);
recipes.remove(<quantumstorage:trashcanfluid>);
recipes.remove(<modularmachinery:blockmegasoutputbus>);
recipes.addShaped("verx_r_21_1", <modularmachinery:blockmegasoutputbus> * 1, [[null, null, null], [null, <modularmachinery:blockmegasinputbus>, null],[null, null, null]]);

// ME气体输出
recipes.remove(<modularmachinery:blockmegasoutputbus>);
recipes.addShaped("verx_r_21_2", <modularmachinery:blockmegasoutputbus> * 1, [[null, null, null], [null, <modularmachinery:blockmegasinputbus>, null],[null, null, null]]);

// ME气体输入
recipes.remove(<modularmachinery:blockmegasinputbus>);
recipes.addShaped("verx_r_21_3", <modularmachinery:blockmegasinputbus> * 1, [[<contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>], [<contenttweaker:meng_chilun>, <mekeng:gas_core_64k>, <contenttweaker:meng_chilun>],[<contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>]]);

// 星辉 块
recipes.remove(<jaopca:block_blockastralstarmetal>);
recipes.addShaped("verx_r_21_4", <jaopca:block_blockastralstarmetal> * 1, [[<astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:1>], [<astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:2>, <astralsorcery:itemcraftingcomponent:1>],[<astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:1>]]);

// 钋球
recipes.remove(<mekanism:poloniumpellet>);
recipes.addShaped("verx_r_21_5", <mekanism:poloniumpellet> * 1, [[<mekanism:controlcircuit:3>, <mekanism:atomicalloy>, <mekanism:controlcircuit:3>], [<mekanism:atomicalloy>, <mekanism:cosmicalloy>, <mekanism:atomicalloy>],[<mekanism:controlcircuit:3>, <mekanism:atomicalloy>, <mekanism:controlcircuit:3>]]);

// ME输入总线
recipes.remove(<appliedenergistics2:part:240>);
recipes.addShaped("verx_r_21_6", <appliedenergistics2:part:240> * 1, [[null, null, null], [<appliedenergistics2:material:7>, <appliedenergistics2:material:9>, <appliedenergistics2:material:7>],[<minecraft:iron_ingot>, <appliedenergistics2:material:44>, <minecraft:iron_ingot>]]);

// 源质输入仓
recipes.remove(<gugu-utils:aspecthatch:0>);
recipes.addShaped("verx_r_21_7", <gugu-utils:aspecthatch:0> * 1, [[null, null, null], [null, <modularmachinery:blockaspectproviderinput>, null],[null, null, null]]);

// 源质输出仓
recipes.remove(<gugu-utils:aspecthatch:1>);
recipes.addShaped("verx_r_21_8", <gugu-utils:aspecthatch:1> * 1, [[null, null, null], [null, <modularmachinery:blockaspectprovideroutput>, null],[null, null, null]]);

// 火花魔力输入仓
recipes.remove(<gugu-utils:sparkmanahatch:0>);
recipes.addShaped("verx_r_21_9", <gugu-utils:sparkmanahatch:0> * 1, [[null, <extrabotany:material:1>, null], [null, <modularmachinery:blockmanaproviderinput>, null],[null, <extrabotany:material:1>, null]]);

// 火花魔力输出仓
recipes.remove(<gugu-utils:sparkmanahatch:1>);
recipes.addShaped("verx_r_21_10", <gugu-utils:sparkmanahatch:1> * 1, [[null, <extrabotany:material:1>, null], [null, <modularmachinery:blockmanaprovideroutput>, null],[null, <extrabotany:material:1>, null]]);

// 回旋式气液转换机
recipes.remove(<mekanism:machineblock2:0>);
recipes.addShaped("verx_r_21_11", <mekanism:machineblock2:0> * 1, [[<mekanism:basicblock:10>, <mekanism:enrichedalloy>, <mekanism:basicblock:10>], [<mekanism:controlcircuit:0>, <mekanism:energytablet>, <mekanism:controlcircuit:0>],[<mekanism:basicblock:10>, <mekanism:enrichedalloy>, <mekanism:basicblock:10>]]);

// 机械电路板
recipes.remove(<modularmachinery:blockcasing:5>);
recipes.addShaped("verx_r_21_12", <modularmachinery:blockcasing:5> * 1, [[null, <ic2:crafting:2>, null], [<ic2:crafting:6>, <modularmachinery:blockcasing:0>, <ic2:crafting:6>],[<ic2:crafting:1>, <ic2:crafting:1>, <ic2:crafting:1>]]);

// 机械通风口
recipes.remove(<modularmachinery:blockcasing:1>);
recipes.addShaped("verx_r_21_13", <modularmachinery:blockcasing:1> * 1, [[<ic2:crafting:5>, <ic2:crafting:5>, <ic2:crafting:5>], [<minecraft:bucket>, <modularmachinery:blockcasing:0>, <minecraft:bucket>],[<ic2:ingot:6>, <ic2:ingot:6>, <ic2:ingot:6>]]);

// 无线设置工具
recipes.remove(<ae2stuff:wireless_kit>);
recipes.addShaped("verx_r_21_14", <ae2stuff:wireless_kit> * 1, [[<appliedenergistics2:material:24>, <appliedenergistics2:material:41>, <appliedenergistics2:material:24>], [<appliedenergistics2:material:23>, <appliedenergistics2:material:9>, <appliedenergistics2:material:23>],[<appliedenergistics2:material:22>, <appliedenergistics2:material:42>, <appliedenergistics2:material:22>]]);

// 魔力检测器
recipes.remove(<botania:manadetector>);
recipes.addShaped("verx_r_21_15", <botania:manadetector> * 1, [[<minecraft:redstone>, <botania:livingrock:0>, <minecraft:redstone>], [<botania:livingrock:0>, <botania:manaresource:2>, <botania:livingrock:0>],[<minecraft:redstone>, <botania:livingrock:0>, <minecraft:redstone>]]);

// 物品检查器
recipes.remove(<rftools:invchecker_block>);
recipes.addShaped("verx_r_21_16", <rftools:invchecker_block> * 1, [[<minecraft:redstone>, <mets:diamond_lens>, <minecraft:redstone>], [<minecraft:redstone>, <rftools:machine_base>, <minecraft:redstone>],[<minecraft:redstone>, <mets:diamond_lens>, <minecraft:redstone>]]);

// 模拟器
recipes.remove(<rftools:analog_block>);
recipes.addShaped("verx_r_21_17", <rftools:analog_block> * 1, [[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>], [<minecraft:redstone>, <rftools:machine_base>, <minecraft:redstone>],[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>]]);

// 等级发射器
recipes.remove(<rftools:level_emitter>);
recipes.addShaped("verx_r_21_18", <rftools:level_emitter> * 1, [[<minecraft:ender_pearl>, <minecraft:ender_pearl>, <minecraft:ender_pearl>], [<minecraft:redstone>, <rftools:machine_base>, <minecraft:redstone>],[<minecraft:redstone>, <mets:super_circuit>, <minecraft:redstone>]]);

// 逻辑门
recipes.remove(<rftools:logic_block>);
recipes.addShaped("verx_r_21_19", <rftools:logic_block> * 1, [[<ic2:crafting:1>, <ic2:crafting:1>, <ic2:crafting:1>], [<minecraft:redstone>, <rftools:machine_base>, <minecraft:redstone>],[<ic2:crafting:1>, <ic2:crafting:1>, <ic2:crafting:1>]]);

// 传感器
recipes.remove(<rftools:sensor_block>);
recipes.addShaped("verx_r_21_20", <rftools:sensor_block> * 1, [[<minecraft:quartz>, <mets:diamond_lens>, <minecraft:quartz>], [<minecraft:redstone>, <rftools:machine_base>, <minecraft:redstone>],[<minecraft:quartz>, <mets:diamond_lens>, <minecraft:quartz>]]);

// 红石信号接收器
recipes.remove(<rftools:redstone_receiver_block>);
recipes.addShaped("verx_r_21_21", <rftools:redstone_receiver_block> * 1, [[<minecraft:redstone>, <minecraft:ender_pearl>, <minecraft:redstone>], [<ic2:crafting:2>, <rftools:machine_base>, <ic2:crafting:2>],[<minecraft:redstone>, <minecraft:redstone_block>, <minecraft:redstone>]]);

// 保鲜室
recipes.remove(<cookingforblockheads:preservation_chamber>);
recipes.addShaped("verx_r_21_22", <cookingforblockheads:preservation_chamber> * 1, [[null, <minecraft:ender_pearl>, null], [<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>],[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>]]);

// 冷却单元
recipes.remove(<cookingforblockheads:ice_unit>);
recipes.addShaped("verx_r_21_23", <cookingforblockheads:ice_unit> * 1, [[null, <minecraft:ender_pearl>, null], [<minecraft:snowball>, <minecraft:snowball>, <minecraft:snowball>],[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>]]);

// 加热单元
recipes.remove(<cookingforblockheads:heating_unit>);
recipes.addShaped("verx_r_21_24", <cookingforblockheads:heating_unit> * 1, [[null, <minecraft:ender_pearl>, null], [<minecraft:coal:0>, <minecraft:coal:0>, <minecraft:coal:0>],[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>]]);

// 流体阀门
recipes.remove(<draconicevolution:flow_gate:8>);
recipes.addShaped("verx_r_21_25", <draconicevolution:flow_gate:8> * 1, [[<minecraft:iron_ingot>, <minecraft:ender_pearl>, <minecraft:iron_ingot>], [<minecraft:bucket>, <draconicevolution:draconic_core>, <minecraft:bucket>],[<minecraft:iron_ingot>, <draconicevolution:potentiometer>, <minecraft:iron_ingot>]]);

// 能量阀门
recipes.remove(<draconicevolution:flow_gate:0>);
recipes.addShaped("verx_r_21_26", <draconicevolution:flow_gate:0> * 1, [[<minecraft:iron_ingot>, <draconicevolution:potentiometer>, <minecraft:iron_ingot>], [<minecraft:redstone_block>, <draconicevolution:draconic_core>, <minecraft:redstone_block>],[<minecraft:iron_ingot>, <minecraft:quartz>, <minecraft:iron_ingot>]]);

// 控制器
recipes.remove(<xnet:controller>);
recipes.addShaped("verx_r_21_27", <xnet:controller> * 1, [[<ic2:crafting:2>, <ic2:crafting:1>, <ic2:crafting:2>], [<minecraft:redstone>, <rftools:machine_frame>, <minecraft:redstone>],[<minecraft:iron_ingot>, <minecraft:gold_ingot>, <minecraft:iron_ingot>]]);

// 路由器
recipes.remove(<xnet:router>);
recipes.addShaped("verx_r_21_28", <xnet:router> * 1, [[<appliedenergistics2:material:7>, <appliedenergistics2:material:7>, <appliedenergistics2:material:7>], [<minecraft:redstone>, <rftools:machine_frame>, <minecraft:redstone>],[<minecraft:iron_ingot>, <minecraft:ender_pearl>, <minecraft:iron_ingot>]]);

// 无线路由器
recipes.remove(<xnet:wireless_router>);
recipes.addShaped("verx_r_21_29", <xnet:wireless_router> * 1, [[<appliedenergistics2:material:7>, <appliedenergistics2:material:7>, <appliedenergistics2:material:7>], [<ic2:crafting:1>, <xnet:router>, <ic2:crafting:1>],[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>]]);

// 定位器
recipes.remove(<rftools:locator>);
recipes.addShaped("verx_r_21_30", <rftools:locator> * 1, [[<minecraft:iron_ingot>, <minecraft:ender_pearl>, <minecraft:iron_ingot>], [<minecraft:quartz>, <rftools:machine_frame>, <minecraft:quartz>],[<rftools:infused_diamond>, <minecraft:redstone>, <rftools:infused_diamond>]]);

// 封包配方编码器
recipes.remove(<packagedauto:encoder>);
recipes.addShaped("verx_r_21_31", <packagedauto:encoder> * 1, [[<minecraft:iron_ingot>, <packagedauto:package_component>, <minecraft:iron_ingot>], [<minecraft:crafting_table>, <mets:diamond_lens>, <minecraft:crafting_table>],[<minecraft:iron_ingot>, <mets:super_circuit>, <minecraft:iron_ingot>]]);

// 计数器模块
recipes.remove(<rftools:counter_module>);
recipes.addShaped("verx_r_21_32", <rftools:counter_module> * 1, [[null, <minecraft:gold_ingot>, null], [<minecraft:redstone>, <rftools:text_module>, <minecraft:redstone>],[null, <minecraft:iron_ingot>, null]]);

// 调节拓展
recipes.remove(<modularrouters:augment:5>);
recipes.addShaped("verx_r_21_33", <modularrouters:augment:5> * 1, [[<minecraft:quartz>, <modularrouters:blank_upgrade>, <minecraft:quartz>], [<modularrouters:blank_upgrade>, <modularrouters:augment_core>, <modularrouters:blank_upgrade>],[<minecraft:quartz>, <modularrouters:blank_upgrade>, <minecraft:quartz>]]);

// 检测模块
recipes.remove(<modularrouters:module:12>);
recipes.addShaped("verx_r_21_34", <modularrouters:module:12> * 1, [[<minecraft:iron_ingot>, <minecraft:gold_ingot>, <minecraft:iron_ingot>], [<minecraft:redstone>, <modularrouters:blank_module>, <minecraft:redstone>],[<minecraft:redstone>, <modularrouters:augment_core>, <minecraft:redstone>]]);

// 正则表达式过滤名单
recipes.remove(<modularrouters:filter:2>);
recipes.addShaped("verx_r_21_35", <modularrouters:filter:2> * 1, [[<minecraft:quartz>, <modularrouters:blank_upgrade>, <minecraft:quartz>], [<modularrouters:blank_upgrade>, <modularrouters:filter:0>, <modularrouters:blank_upgrade>],[<minecraft:quartz>, <modularrouters:blank_upgrade>, <minecraft:quartz>]]);

// 红石控制升级
recipes.remove(<tinker_io:upg:5>);
recipes.addShaped("verx_r_21_36", <tinker_io:upg:5> * 1, [[<minecraft:redstone_block>, <minecraft:gold_ingot>, <minecraft:redstone_block>], [<minecraft:quartz>, <tinker_io:upg:0>, <minecraft:quartz>],[<minecraft:redstone_block>, <minecraft:iron_ingot>, <minecraft:redstone_block>]]);

// 物品感应器
recipes.remove(<enderio:block_inventory_panel_sensor>);
recipes.addShaped("verx_r_21_37", <enderio:block_inventory_panel_sensor> * 1, [[<enderio:item_alloy_ingot:0>, <enderio:item_material:64>, <enderio:item_alloy_ingot:0>], [<enderio:item_alloy_ingot:3>, <enderio:item_material:1>, <enderio:item_alloy_ingot:3>],[<enderio:item_alloy_ingot:0>, <enderio:item_basic_capacitor:1>, <enderio:item_alloy_ingot:0>]]);

// 感应红石过滤器
recipes.remove(<enderio:item_redstone_sensor_filter:0>);
recipes.addShaped("verx_r_21_38", <enderio:item_redstone_sensor_filter:0> * 1, [[null, <enderio:item_alloy_ingot:0>, null], [<enderio:item_alloy_ingot:3>, <enderio:item_material:60>, <enderio:item_alloy_ingot:3>],[null, <enderio:item_alloy_ingot:0>, null]]);

// 限制物品过滤器
recipes.remove(<enderio:item_limited_item_filter:0>);
recipes.addShaped("verx_r_21_39", <enderio:item_limited_item_filter:0> * 1, [[null, <enderio:item_alloy_ingot:0>, null], [<enderio:item_alloy_ingot:3>, <enderio:item_advanced_item_filter:0>, <enderio:item_alloy_ingot:3>],[null, <enderio:item_alloy_ingot:0>, null]]);

// 现有物品过滤器
recipes.remove(<enderio:item_existing_item_filter:0>);
recipes.addShaped("verx_r_21_40", <enderio:item_existing_item_filter:0> * 1, [[<enderio:item_alloy_ingot:0>, <enderio:item_alloy_ingot:3>, <enderio:item_alloy_ingot:0>], [<enderio:item_alloy_ingot:3>, <enderio:item_advanced_item_filter:0>, <enderio:item_alloy_ingot:3>],[<enderio:item_alloy_ingot:0>, <enderio:item_alloy_ingot:3>, <enderio:item_alloy_ingot:0>]]);

// 细胞分离机
recipes.remove(<mekanism:machineblock4:7>);
recipes.addShaped("verx_r_21_41", <mekanism:machineblock4:7> * 1, [[<mekanism:speedupgrade>, <mekanism:controlcircuit:3>, <mekanism:energyupgrade>], [<mekanism:atomicalloy>, <mekanism:basicblock:8>, <mekanism:atomicalloy>],[<mekanism:ingot:4>, <mekanism:ingot:4>, <mekanism:ingot:4>]]);

// 细胞提取机
recipes.remove(<mekanism:machineblock4:6>);
recipes.addShaped("verx_r_21_42", <mekanism:machineblock4:6> * 1, [[<mekanism:compressedredstone>, <mekanism:atomicalloy>, <mekanism:compressedredstone>], [<mekanism:compressedredstone>, <mekanism:basicblock:8>, <mekanism:compressedredstone>],[<mekanism:controlcircuit:3>, <mekanism:controlcircuit:3>, <mekanism:controlcircuit:3>]]);


// §d力场发生器
recipes.remove(<mets:field_generator>);
recipes.addShaped("verx_r_21_43", <mets:field_generator> * 1, [[<mets:superconducting_cable>, <mets:super_circuit>, <mets:superconducting_cable>], [<mets:super_circuit>, <mets:diamond_lens>, <mets:super_circuit>],[<mets:superconducting_cable>, <mets:super_circuit>, <mets:superconducting_cable>]]);

// §5粒子聚合发生器
recipes.remove(<mets:te:22>);
recipes.addShaped("verx_r_21_44", <mets:te:22> * 1, [[<mets:field_generator>, <mets:te:33>, <mets:field_generator>], [<mets:diamond_lens>, <mets:te:2>, <mets:diamond_lens>],[<mets:field_generator>, <mets:te:33>, <mets:field_generator>]]);

// 量子电池
recipes.remove(<quantumstorage:quantum_battery>);
recipes.addShaped("verx_r_21_45", <quantumstorage:quantum_battery> * 1, [[<mets:super_iridium_alloy>, <mets:super_iridium_alloy>, <mets:super_iridium_alloy>], [<mets:super_iridium_alloy>, <mets:charging_super_lapotron_crystal>, <mets:super_iridium_alloy>],[<mets:super_iridium_alloy>, <mets:super_iridium_alloy>, <mets:super_iridium_alloy>]]);

// 存储器外壳
recipes.remove(<quantumstorage:multistorage:0>);
recipes.addShaped("verx_r_21_46", <quantumstorage:multistorage:0> * 1, [[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>], [<minecraft:iron_ingot>, <ic2:resource:13>, <minecraft:iron_ingot>],[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>]]);

// 散热器
recipes.remove(<quantumstorage:multistorage:1>);
recipes.addShaped("verx_r_21_47", <quantumstorage:multistorage:1> * 1, [[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>], [<mets:super_circuit>, <ic2:resource:13>, <mets:super_circuit>],[<mets:advanced_heat_vent>, <mets:advanced_heat_vent>, <mets:advanced_heat_vent>]]);

// 存储器核心
recipes.remove(<quantumstorage:multistorage:2>);
recipes.addShaped("verx_r_21_48", <quantumstorage:multistorage:2> * 1, [[<mets:nano_living_metal>, <mets:nano_living_metal>, <mets:nano_living_metal>], [<mets:nano_living_metal>, <quantumstorage:quantum_battery>, <mets:nano_living_metal>],[<mets:nano_living_metal>, <mets:nano_living_metal>, <mets:nano_living_metal>]]);

// 存储器访问接口
recipes.remove(<quantumstorage:multistorage:3>);
recipes.addShaped("verx_r_21_49", <quantumstorage:multistorage:3> * 1, [[<mets:super_iridium_alloy>, <mets:living_circuit>, <mets:nano_living_metal>], [<mets:super_iridium_alloy>, <ic2:resource:13>, <mets:nano_living_metal>],[<mets:super_iridium_alloy>, <mets:living_circuit>, <mets:nano_living_metal>]]);

// 量子储罐
recipes.remove(<quantumstorage:quantum_tank>);
recipes.addShaped("verx_r_21_50", <quantumstorage:quantum_tank> * 1, [[<mekanism:basicblock:9>, <mekanism:basicblock:9>, <mekanism:basicblock:9>], [<mekanism:basicblock:9>, <mets:nano_living_metal>, <mekanism:basicblock:9>],[<mekanism:basicblock:9>, <mekanism:basicblock:9>, <mekanism:basicblock:9>]]);

// 钛粉
recipes.addShaped("verx_r_21_51", <mets:titanium_dust> * 1, [[null, null, null], [null, null, null],[<mekanismecoenergistics:dust:0>, <mekanismecoenergistics:dust:0>, null]]);

// 金板
recipes.remove(<ic2:plate:2>);
recipes.addShaped("verx_r_21_52", <ic2:plate:2> * 1, [[null, null, null], [null, null, null],[<minecraft:gold_ingot>, <minecraft:gold_ingot>, <minecraft:gold_ingot>]]);

// 铅板
recipes.remove(<ic2:plate:5>);
recipes.addShaped("verx_r_21_53", <ic2:plate:5> * 1, [[null, null, null], [null, null, null],[<ic2:ingot:3>, <ic2:ingot:3>, <ic2:ingot:3>]]);

// 铁板
recipes.remove(<ic2:plate:3>);
recipes.addShaped("verx_r_21_54", <ic2:plate:3> * 1, [[null, null, null], [null, null, null],[<minecraft:iron_ingot>, <minecraft:iron_ingot>, <minecraft:iron_ingot>]]);

// 钢板
recipes.remove(<ic2:plate:7>);
recipes.addShaped("verx_r_21_55", <ic2:plate:7> * 1, [[null, null, null], [null, null, null],[<ic2:ingot:5>, <ic2:ingot:5>, <ic2:ingot:5>]]);

// 青铜板
recipes.remove(<ic2:plate:0>);
recipes.addShaped("verx_r_21_56", <ic2:plate:0> * 1, [[null, null, null], [null, null, null],[<ic2:ingot:1>, <ic2:ingot:1>, <ic2:ingot:1>]]);
recipes.addShaped("verx_r_21_57", <ic2:plate:0> * 1, [[null, null, null], [null, null, null],[<thermalfoundation:material:163>, <thermalfoundation:material:163>, <thermalfoundation:material:163>]]);

// 铜板
recipes.remove(<ic2:plate:1>);
recipes.addShaped("verx_r_21_58", <ic2:plate:1> * 1, [[null, null, null], [null, null, null],[<ic2:ingot:2>, <ic2:ingot:2>, <ic2:ingot:2>]]);
recipes.addShaped("verx_r_21_59", <ic2:plate:1> * 1, [[null, null, null], [null, null, null],[<thermalfoundation:material:128>, <thermalfoundation:material:128>, <thermalfoundation:material:128>]]);

// 锡板
recipes.remove(<ic2:plate:8>);
recipes.addShaped("verx_r_21_60", <ic2:plate:8> * 1, [[null, null, null], [null, null, null],[<ic2:ingot:6>, <ic2:ingot:6>, <ic2:ingot:6>]]);

// 抽入升级
recipes.remove(<ic2:upgrade:6>);
recipes.addShaped("verx_r_21_61", <ic2:upgrade:6> * 1, [[<thermalfoundation:material:321>, null, <thermalfoundation:material:321>], [null, <ic2:crafting:1>, null],[<thermalfoundation:material:321>, null, <thermalfoundation:material:321>]]);

// 抽入升级
recipes.remove(<ic2:upgrade:6>);
recipes.addShaped("verx_r_21_62", <ic2:upgrade:6> * 9, [[<ic2:plate:17>, null, <ic2:plate:17>], [null, <ic2:crafting:1>, null],[<ic2:plate:17>, null, <ic2:plate:17>]]);

// 压印器
recipes.remove(<appliedenergistics2:inscriber>);
recipes.addShaped("verx_r_21_63", <appliedenergistics2:inscriber> * 1, [[null, <minecraft:iron_ingot>, <minecraft:iron_ingot>], [<appliedenergistics2:material:7>, <appliedenergistics2:material:1>, <minecraft:iron_ingot>],[null, <minecraft:iron_ingot>, <minecraft:iron_ingot>]]);

// 抽取模块
recipes.remove(<modularrouters:module:8>);
recipes.addShaped("verx_r_21_64", <modularrouters:module:8> * 1, [[<modularrouters:blank_module>, <ic2:upgrade:6>, null], [null, null, null],[null, null, null]]);

// 发射器旋转台
recipes.remove(<botania:turntable>);
recipes.addShaped("verx_r_21_65", <botania:turntable> * 1, [[<botania:livingwood:0>, <botania:livingwood:0>, <botania:livingwood:0>], [<botania:livingwood:0>, <botania:manaresource:4>, <botania:livingwood:0>],[<botania:livingwood:0>, <botania:livingwood:0>, <botania:livingwood:0>]]);


// 防腐木台阶
recipes.remove(<immersiveengineering:treated_wood_slab:0>);
recipes.addShaped("verx_r_21_66", <immersiveengineering:treated_wood_slab:0> * 1, [[null, null, null], [null, <immersiveengineering:storage_slab:1>, null],[null, <minecraft:wooden_slab:0>, null]]);

// 书桌
recipes.remove(<touhou_little_maid:maid_joy>);
recipes.addShaped("verx_r_21_67", <touhou_little_maid:maid_joy> * 1, [[<minecraft:bookshelf>, <minecraft:bookshelf>, <minecraft:bookshelf>], [<minecraft:planks:0>, <minecraft:planks:0>, <minecraft:planks:0>],[<minecraft:planks:0>, <minecraft:emerald>, <minecraft:planks:0>]]);

// 蜂房
recipes.remove(<harvestcraft:apiary>);
recipes.addShaped("verx_r_21_68", <harvestcraft:apiary> * 1, [[<minecraft:planks:0>, <minecraft:bookshelf>, <minecraft:planks:0>], [<minecraft:planks:0>, <minecraft:ghast_tear>, <minecraft:planks:0>],[<minecraft:planks:0>, <minecraft:bookshelf>, <minecraft:planks:0>]]);

// 末影水晶
recipes.remove(<enderio:item_material:16>);
recipes.addShaped("verx_r_21_69", <enderio:item_material:16> * 1, [[null, null, null], [<enderio:item_material:15>, <minecraft:ender_pearl>, <enderio:item_material:15>],[null, null, null]]);

// 真空管
recipes.remove(<immersiveengineering:material:26>);
recipes.addShaped("verx_r_21_70", <immersiveengineering:material:26> * 1, [[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>], [<immersiveengineering:material:20>, <thermalfoundation:material:325>, <immersiveengineering:material:20>],[<minecraft:redstone>, <minecraft:redstone>, <minecraft:redstone>]]);


// §b进阶量子胸甲
recipes.remove(<mets:advanced_quantum_chest>);
recipes.addShaped("verx_r_21_71", <mets:advanced_quantum_chest> * 1, [[<mets:super_iridium_compress_plate>, <mets:super_lapotron_crystal>, <mets:super_iridium_compress_plate>], [<mets:living_circuit>, <ic2:quantum_chestplate>, <mets:living_circuit>],[<mets:super_iridium_compress_plate>, <mets:super_circuit>, <mets:super_iridium_compress_plate>]]);

// 数字组装机
//recipes.remove(<mekanismmultiblockmachine:multiblockmachine:3>);
//recipes.addShaped(<mekanismmultiblockmachine:multiblockmachine:3> * 1, [[<mekanismecoenergistics:morealloy:2>, <mekanismecoenergistics:morealloy:3>, <mekanismecoenergistics:morealloy:2>], [<mekanism:basicblock:8>, <mekanism:energycube:0>, <mekanism:basicblock:8>],[<mekanism:gastank:0>, <mekanismecoenergistics:morecontrolcircuit:5>, <mekanism:gastank:0>]]);

// 五级虚空植物采掘机控制器
recipes.remove(<environmentaltech:void_botanic_miner_cont_3>);
recipes.remove(<environmentaltech:void_botanic_miner_cont_4>);
recipes.remove(<environmentaltech:void_botanic_miner_cont_5>);
#recipes.addShaped(<environmentaltech:void_botanic_miner_cont_5> * 1, [[<environmentaltech:solar_cell_pladium>, <environmentaltech:void_botanic_miner_cont_4>, <environmentaltech:solar_cell_pladium>], [<environmentaltech:void_botanic_miner_cont_4>, <avaritia:block_resource:0>, <environmentaltech:void_botanic_miner_cont_4>],[<environmentaltech:solar_cell_pladium>, <environmentaltech:void_botanic_miner_cont_4>, <environmentaltech:solar_cell_pladium>]]);

// 五级太阳能发电机控制器
recipes.remove(<environmentaltech:solar_cont_3>);
recipes.remove(<environmentaltech:solar_cont_4>);
recipes.remove(<environmentaltech:solar_cont_5>);
#recipes.addShaped(<environmentaltech:solar_cont_5> * 1, [[<environmentaltech:solar_cell_pladium>, <environmentaltech:solar_cont_4>, <environmentaltech:solar_cell_pladium>], [<environmentaltech:solar_cont_4>, <avaritia:block_resource:0>, <environmentaltech:solar_cont_4>],[<environmentaltech:solar_cell_pladium>, <environmentaltech:solar_cont_4>, <environmentaltech:solar_cell_pladium>]]);

// 五级虚空资源采掘机控制器
recipes.remove(<environmentaltech:void_res_miner_cont_3>);
recipes.remove(<environmentaltech:void_res_miner_cont_4>);
recipes.remove(<environmentaltech:void_res_miner_cont_5>);
#recipes.addShaped(<environmentaltech:void_res_miner_cont_5> * 1, [[<environmentaltech:solar_cell_pladium>, <environmentaltech:void_res_miner_cont_4>, <environmentaltech:solar_cell_pladium>], [<environmentaltech:void_res_miner_cont_4>, <avaritia:block_resource:0>, <environmentaltech:void_res_miner_cont_4>],[<environmentaltech:solar_cell_pladium>, <environmentaltech:void_res_miner_cont_4>, <environmentaltech:solar_cell_pladium>]]);

// 六级虚空植物采掘机控制器
recipes.remove(<environmentaltech:void_botanic_miner_cont_6>);
#recipes.addShaped(<environmentaltech:void_botanic_miner_cont_6> * 1, [[<environmentaltech:solar_cell_ionite>, <environmentaltech:void_botanic_miner_cont_5>, <environmentaltech:solar_cell_ionite>], [<environmentaltech:void_botanic_miner_cont_5>, <avaritia:block_resource:0>, <environmentaltech:void_botanic_miner_cont_5>],[<environmentaltech:solar_cell_ionite>, <environmentaltech:void_botanic_miner_cont_5>, <environmentaltech:solar_cell_ionite>]]);

// 六级太阳能发电机控制器
recipes.remove(<environmentaltech:solar_cont_6>);
#recipes.addShaped(<environmentaltech:solar_cont_6> * 1, [[<environmentaltech:solar_cell_ionite>, <environmentaltech:solar_cont_5>, <environmentaltech:solar_cell_ionite>], [<environmentaltech:solar_cont_5>, <avaritia:block_resource:0>, <environmentaltech:solar_cont_5>],[<environmentaltech:solar_cell_ionite>, <environmentaltech:solar_cont_5>, <environmentaltech:solar_cell_ionite>]]);

// 六级虚空资源采掘机控制器
recipes.remove(<environmentaltech:void_res_miner_cont_6>);
#recipes.addShaped(<environmentaltech:void_res_miner_cont_6> * 1, [[<environmentaltech:solar_cell_ionite>, <environmentaltech:void_res_miner_cont_5>, <environmentaltech:solar_cell_ionite>], [<environmentaltech:void_res_miner_cont_5>, <avaritia:block_resource:0>, <environmentaltech:void_res_miner_cont_5>],[<environmentaltech:solar_cell_ionite>, <environmentaltech:void_res_miner_cont_5>, <environmentaltech:solar_cell_ionite>]]);

// 源质输入仓
recipes.remove(<modularmachinery:blockaspectproviderinput>);
recipes.addShaped("verx_r_21_72", <modularmachinery:blockaspectproviderinput> * 1, [[<modularmachinery:itemmodularium>, <thaumcraft:salis_mundus>, <modularmachinery:itemmodularium>], [<thaumcraft:salis_mundus>, <thaumicenergistics:essentia_component_64k>, <thaumcraft:salis_mundus>],[<modularmachinery:itemmodularium>, <thaumcraft:salis_mundus>, <modularmachinery:itemmodularium>]]);

// 源质输出仓
recipes.remove(<modularmachinery:blockaspectprovideroutput>);
recipes.addShaped("verx_r_21_73", <modularmachinery:blockaspectprovideroutput> * 1, [[<modularmachinery:itemmodularium>, <thaumcraft:salis_mundus>, <modularmachinery:itemmodularium>], [<thaumcraft:salis_mundus>, <thaumicenergistics:infusion_provider>, <thaumcraft:salis_mundus>],[<modularmachinery:itemmodularium>, <thaumcraft:salis_mundus>, <modularmachinery:itemmodularium>]]);

mods.thaumcraft.Infusion.removeRecipe(<thaumcraft:mirror>);
recipes.remove(<thaumcraft:amber_block>);
recipes.addShapeless("verx_r_21_74", <thaumcraft:amber_block> *4, [<thaumcraft:amber_brick>, <thaumcraft:amber_brick>, <thaumcraft:amber_brick>, <thaumcraft:amber_brick>]);
recipes.addShaped("verx_r_21_75", <thaumcraft:amber_block>, [[<ore:gemAmber>, <ore:gemAmber>, null],[<ore:gemAmber>, <ore:gemAmber>, null], [null, null, null]]);
mods.thaumcraft.Infusion.removeRecipe(<forbiddenmagicre:wrath_cage>);
mods.thaumcraft.Infusion.removeRecipe(<thaumicwonders:timewinder>);
mods.thaumcraft.Infusion.removeRecipe(<thaumicwonders:meteorb>);
mods.thaumcraft.Infusion.removeRecipe(<thaumicwonders:portal_generator>);
mods.thaumcraft.Infusion.removeRecipe(<thaumicwonders:meaty_orb>);
mods.thaumcraft.ArcaneWorkbench.removeRecipe(<thaumicwonders:hexamite>);
mods.thaumcraft.Infusion.removeRecipe(<thaumicbases:void_anvil>);

mods.thaumcraft.ArcaneWorkbench.removeRecipe(<thaumcraft:mind>);
mods.thaumcraft.ArcaneWorkbench.registerShapedRecipe("mind", "", 25, [<aspect:ignis>, <aspect:ordo>], <thaumcraft:mind>, [[null,<thaumcraft:plate:2>, null], [<thaumcraft:plate:1>,<thaumcraft:mechanism_simple>,<thaumcraft:plate:1>], [<thaumcraft:plate>,<thaumcraft:salis_mundus>,<thaumcraft:plate>]]);

mods.thaumcraft.ArcaneWorkbench.registerShapedRecipe("xyzr", "", 200, [<aspect:aer>*16, <aspect:ignis>*16, <aspect:terra>*16, <aspect:aqua>*16, <aspect:perditio>*16, <aspect:ordo>*16], <thaumcraft:crimson_blade>, [[<thaumcraft:salis_mundus>,null, <thaumcraft:salis_mundus>], [<forbiddenmagicre:morph_sword>,<thaumcraft:plate:3>,<thaumcraft:elemental_sword>], [<thaumcraft:salis_mundus>,<thaumcraft:thaumium_sword>,<thaumcraft:salis_mundus>]]);

mods.thaumcraft.ArcaneWorkbench.registerShapedRecipe("yjfz", "", 100, [<aspect:aer>*16, <aspect:ignis>*16, <aspect:terra>*16, <aspect:aqua>*16, <aspect:perditio>*16, <aspect:ordo>*16], <thaumcraft:pech_wand>, [[<thaumcraft:ingot>,<thaumcraft:ingot>, <thaumcraft:ingot>], [<thaumcraft:curio:1>,<thaumcraft:salis_mundus>,<thaumcraft:curio:1>], [<thaumcraft:fabric>,<thaumcraft:fabric>,<thaumcraft:fabric>]]);


