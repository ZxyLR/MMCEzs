#loader crafttweaker reloadable
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;  
import mods.modularmachinery.ControllerGUIRenderEvent;

recipes.remove(<deepmoblearning:data_model_blaze>); //烈焰人数据模型
recipes.remove(<deepmoblearning:data_model_creeper>); //苦力怕数据模型
recipes.remove(<deepmoblearning:data_model_dragon>); //末影龙数据模型
recipes.remove(<deepmoblearning:data_model_enderman>); //末影人数据模型
recipes.remove(<deepmoblearning:data_model_ghast>); //恶魂数据模型
recipes.remove(<deepmoblearning:data_model_guardian>); //守卫者数据模型
recipes.remove(<deepmoblearning:data_model_shulker>); //潜影贝数据模型
recipes.remove(<deepmoblearning:data_model_skeleton>); //骷髅数据模型
recipes.remove(<deepmoblearning:data_model_slime>); //史莱姆数据模型
recipes.remove(<deepmoblearning:data_model_spider>); //蜘蛛数据模型
recipes.remove(<deepmoblearning:data_model_witch>); //女巫数据模型
recipes.remove(<deepmoblearning:data_model_wither>); //凋灵数据模型
recipes.remove(<deepmoblearning:data_model_wither_skeleton>); //凋灵骷髅数据模型
recipes.remove(<deepmoblearning:data_model_zombie>); //僵尸数据模型
recipes.remove(<deepmoblearning:data_model_thermal_elemental>); //热力元素数据模型（Thermal Foundation）
recipes.remove(<deepmoblearning:data_model_twilight_forest>); //暮色森林生物数据模型（Twilight Forest）
recipes.remove(<deepmoblearning:data_model_twilight_swamp>); //暮色沼泽生物数据模型（Twilight Forest）
recipes.remove(<deepmoblearning:data_model_twilight_glacier>); //暮色冰川生物数据模型（Twilight Forest）
recipes.remove(<deepmoblearning:data_model_twilight_darkwood>); //暮色暗木生物数据模型（Twilight Forest）
recipes.remove(<deepmoblearning:data_model_tinker_slime>); //蓝色史莱姆数据模型（Tinkers' Construct）

//集成控制器
recipes.remove(<modularmachinery:lx_mxyyj_factory_controller>);
recipes.addShaped("verx_r_43_1", <modularmachinery:lx_mxyyj_factory_controller> * 1, [[<modularmachinery:lx_mxyyj_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

//==================数据模型压制站==================

val MACHINE = "lx_mxyyj";
var counter = 0;

MachineModifier.setMaxThreads(MACHINE, 8);


MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 数据模型压制站 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:spider_eye> *64)
.addItemOutput(<deepmoblearning:data_model_spider>).setChance(0.5)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<minecraft:skull:4> *4)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:gunpowder> *64)
.addItemOutput(<deepmoblearning:data_model_creeper>).setChance(0.5)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:skull> *4)
.addItemInput(<minecraft:bone> *64)
.addItemOutput(<deepmoblearning:data_model_skeleton>).setChance(0.5)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:skull:2> *4)
.addItemInput(<minecraft:rotten_flesh> *64)
.addItemOutput(<deepmoblearning:data_model_zombie>).setChance(0.5)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:slime_ball> *64)
.addItemOutput(<deepmoblearning:data_model_slime>).setChance(0.4)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<tconstruct:edible:1> *64)
.addItemOutput(<deepmoblearning:data_model_tinker_slime>).setChance(0.4)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<thermalfoundation:material:2048> *64)
.addItemOutput(<deepmoblearning:data_model_thermal_elemental>).setChance(0.4)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:prismarine_shard> *64)
.addItemOutput(<deepmoblearning:data_model_guardian>).setChance(0.4)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(2000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:glowstone_dust> *64)
.addItemInput(<minecraft:redstone> *64)
.addItemOutput(<deepmoblearning:data_model_witch>).setChance(0.35)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(3000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:ghast_tear> *64)
.addItemOutput(<deepmoblearning:data_model_ghast>).setChance(0.35)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(3000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:blaze_rod> *64)
.addItemOutput(<deepmoblearning:data_model_blaze>).setChance(0.35)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 600, 0)
.addEnergyPerTickInput(3000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:shulker_shell> *64)
.addItemOutput(<deepmoblearning:data_model_shulker>).setChance(0.35)
.build();
counter += 1;
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 1200, 0)
.addEnergyPerTickInput(500000000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<minecraft:nether_star> *32)
.addItemInput(<enderio:block_enderman_skull> *64)
.addItemOutput(<deepmoblearning:data_model_enderman>).setChance(0.05)
.build();

//counter += 1;
//RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 1200, 0)
//.addEnergyPerTickInput(500000000)
//.addItemInput(<deepmoblearning:data_model_blank>)
//.addItemInput(<tconstruct:materials:17> *64)
//.addItemInput(<minecraft:skull:1> *64)
//.addItemInput(<minecraft:nether_star>)
//.addItemOutput(<deepmoblearning:data_model_wither_skeleton>).setChance(0.05)
//.build();


//counter += 1;
//RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 1200, 0) 
//.addEnergyPerTickInput(800000000)
//.addItemInput(<deepmoblearning:data_model_blank>)
//.addItemInput(<minecraft:skull:5>)
//.addItemInput(<minecraft:dragon_egg> *2)
//.addItemInput(<draconicevolution:dragon_heart>)
//.addItemOutput(<deepmoblearning:data_model_dragon>).setChance(0.05)
//.build();


counter += 1;
//==================末期模型==================
// 系统故障 —— 总耗电 100G（1000 tick × 1e8 FE/t）
recipes.remove(<deepmoblearning:data_model_glitch>);
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 1000, 0)
.addEnergyPerTickInput(100000000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<deepmoblearning:glitch_heart> *16)
.addItemOutput(<deepmoblearning:data_model_glitch>).setChance(0.15)
.build();
counter += 1;
// 混沌守卫 —— 总耗电 1000G（1000 tick × 1e9 FE/t）
recipes.remove(<deepmoblearning:data_model_chaosguardian>);
RecipeBuilder.newBuilder("lx_mxyyj" + counter, MACHINE, 1000, 0)
.addEnergyPerTickInput(1000000000)
.addItemInput(<deepmoblearning:data_model_blank>)
.addItemInput(<draconicevolution:chaos_shard> *32)
.addItemInput(<draconicadditions:chaos_heart>)
.addItemOutput(<deepmoblearning:data_model_chaosguardian>).setChance(0.025)
.build();
counter += 1;

// 模拟室
recipes.remove(<deepmoblearning:simulation_chamber>);
// [P1 撞名修复 2026-12] 与 数据模型演算机.zs 的 "simulation" 逐字完全相同（同名，Avaritia 后加载者覆盖前者）；
//   保留机器主文件 数据模型演算机.zs 的那条，此处注释，有效配方不变。
//mods.avaritia.ExtremeCrafting.addShaped("simulation", <deepmoblearning:simulation_chamber> * 1, [[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>], [<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <contenttweaker:meng_hx1>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>]]);

// 战利品制造器
recipes.remove(<deepmoblearning:extraction_chamber>);
// [P1 撞名修复 2026-12] 与 物质萃取反应器.zs 的 "extraction" 同名但内容不同（此版 24 格为空，彼版填聚合粘土）。
//   Avaritia 以 Map.put 注册，后加载的 物质萃取反应器.zs 版本覆盖本条 —— 本条从未生效。
//   若改名启用将新增一条更便宜的战利品制造器配方（破坏平衡），故注释保留原样；如确需启用请改为唯一名称。
//mods.avaritia.ExtremeCrafting.addShaped("extraction", <deepmoblearning:extraction_chamber> * 1, [[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>], [<deepmoblearning:machine_casing>, null, null, null, <circulation_networks:endercore_crystal>, null, null, null, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, null, null, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, null, null, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, null, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <draconicevolution:wyvern_energy_core>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, null, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <draconicevolution:wyvern_energy_core>, <contenttweaker:realm_conviction>, <draconicevolution:wyvern_energy_core>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, null, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <draconicevolution:wyvern_energy_core>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, null, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, null, null, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, null, null, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, null, null, null, <circulation_networks:endercore_crystal>, null, null, null, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>]]);


// 测试楔石
recipes.remove(<deepmoblearning:trial_keystone>);
mods.avaritia.ExtremeCrafting.addShaped("trial", <deepmoblearning:trial_keystone> * 1, [[null, null, null, null, null, null, null, null, null], [null, null, null, null, null, null, null, null, null],[null, null, null, null, null, null, null, null, null],[null, null, null, <deepmoblearning:trial_key>, <custommc:item471>, <deepmoblearning:trial_key>, null, null, null],[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:trial_key>, <contenttweaker:meng_jh1>, <deepmoblearning:trial_key>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <mekanism:basicblock:8>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <mekanism:basicblock:8>, <deepmoblearning:machine_casing>],[<mekanism:basicblock:8>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <avaritiatweaks:gaia_block>, <mekanism:basicblock:8>],[<mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>, <mekanism:basicblock:8>]]);

