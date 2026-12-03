#loader crafttweaker reloadable

import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;

val MACHINE = "lx_lyjhy";
var counter = 0;

//================== 控制器本体 ==================

// 工厂控制器 = 控制器 + 科技金卡（与本包其它机器一致）
recipes.remove(<modularmachinery:lx_lyjhy_factory_controller>);
recipes.addShaped("verx_r_41_1", <modularmachinery:lx_lyjhy_factory_controller> * 1, [
    [<modularmachinery:lx_lyjhy_controller>, <contenttweaker:meng_kp1>, null],
    [null, null, null],
    [null, null, null]
]);
//================= 线程 / 并行 ==================
MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§5龙研聚合"));




// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_lyjhy", "vxp_lx_lyjhy", "lyjhyParallelUpgrades", 512, 4, 516, "龙研聚合仪");

//================== 控制器 GUI ==================
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [];
    info += "§5╔══════ §d龙 研 聚 合 仪 §5══════╗";
    if (ctrl.isWorking) {
        info += "§5║ §7状态: §b工作中";
    } else {
        info += "§5║ §7状态: §c空闲中";
    }
    var pmap = ctrl.customData.asMap();
    info += "§5╚═════════════════════════╝";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_lyjhy"), event.controller, true);
});

//===========================================================================================
//  一、龙芯主干链  lx1 → lx2 → ... → lx9 → lx_a1
//     注：主干链加工已由 四相龙脉枢纽.zs 承接，本段仅保留索引。
//===========================================================================================

//===========================================================================================
//  二、龙研所扩展配方（2026-12-03 从 龙研所.zs 合并）
//     龙能晶格 / 能量栓 / 电路元件 / 虚空生命核芯 / 四相龙脉控制器
//===========================================================================================

// ===================== 龙能晶格 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
    .addEnergyPerTickInput(200000)
	    .addFluidInput(<liquid:stable_dragon_gene> * 100)
	    .addItemInput(<draconicevolution:wyvern_energy_core>)
    .addItemInput(<extendedcrafting:material:24> * 16)
    .addItemOutput(<contenttweaker:item179>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 觉醒龙能晶格 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
    .addEnergyPerTickInput(200000)
	    .addFluidInput(<liquid:awakened_dragon_gene> * 400)
    .addItemInput(<contenttweaker:item179>* 8)
    .addItemOutput(<contenttweaker:item182>* 8)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 飞龙能量栓 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
.addFluidInput(<liquid:neutron> *1000)
    .addEnergyPerTickInput(200000)
    .addItemInput(<contenttweaker:wxdlb1>)
    .addItemInput(<draconicevolution:particle_generator:2> * 4)
    .addItemInput(<contenttweaker:dx5> * 8)
    .addItemOutput(<contenttweaker:nls6>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 觉醒能量栓 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
.addFluidInput(<liquid:neutron> *1000)
    .addEnergyPerTickInput(400000)
    .addItemInput(<contenttweaker:nls6>)
    .addItemInput(<contenttweaker:wxdlb9> * 2)
	.addItemInput(<contenttweaker:item182> * 5)
    .addItemInput(<contenttweaker:dx5> * 8)
    .addItemOutput(<contenttweaker:nls7>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 混沌能量栓 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
.addFluidInput(<liquid:neutron> *1000)
    .addEnergyPerTickInput(800000)
    .addItemInput(<contenttweaker:nls7>)
	    .addItemInput(<contenttweaker:wxdlb8> * 2)
		    .addItemInput(<contenttweaker:item1> * 2)
			    .addItemInput(<contenttweaker:dx5> * 8)
    .addItemOutput(<contenttweaker:nls8>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 飞龙电路元件 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
    .addEnergyPerTickInput(200000)
    .addItemInput(<contenttweaker:wxdlb3> * 4)
    .addItemInput(<contenttweaker:item104> * 4)
    .addItemInput(<draconicevolution:wyvern_core> * 2)
    .addItemOutput(<contenttweaker:wxdlb1>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 觉醒电路元件 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
    .addEnergyPerTickInput(200000)
    .addItemInput(<contenttweaker:wxdlb1> * 4)
    .addItemInput(<draconicevolution:awakened_core> * 2)
    .addItemOutput(<contenttweaker:wxdlb9>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 混沌电路元件 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
    .addEnergyPerTickInput(200000)
    .addItemInput(<contenttweaker:wxdlb9> * 4)
    .addItemInput(<draconicevolution:chaotic_core> * 4)
    .addItemOutput(<contenttweaker:wxdlb8>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;
// ===================== 虚空生命核芯 =====================
RecipeBuilder.newBuilder("lyjhy_" + counter, MACHINE, 400)
    .addEnergyPerTickInput(200000)
    .addFluidInput(<liquid:neutron> * 3000)
    .addItemInput(<contenttweaker:item117> * 3)
    .addItemInput(<contenttweaker:item157>)
    .addItemOutput(<contenttweaker:lx1>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
counter += 1;


// ===================== 待启用：混沌材料 =====================
//RecipeBuilder.newBuilder("lyjhy_chaotic_plate", MACHINE, 600)
//    .addEnergyPerTickInput(500000)
//    .addItemOutput(<tconstruct:large_plate>.withTag({Material: "chaotic_metal"}) * 4)
//    .setThreadName("§5龙研聚合")
//    .setMaxThreads(1)
//    .addRecipeTooltip("§c混沌大板")
//    .build();
//RecipeBuilder.newBuilder("lyjhy_chaotic_pick_head", MACHINE, 600)
//    .addEnergyPerTickInput(500000)
//    .addItemOutput(<tconstruct:pick_head>.withTag({Material: "chaotic_metal"}) * 4)
//    .setThreadName("§5龙研聚合")
//    .setMaxThreads(1)
//    .addRecipeTooltip("§c混沌镐头")
//    .build();
//RecipeBuilder.newBuilder("lyjhy_chaotic_axe_head", MACHINE, 600)
//    .addEnergyPerTickInput(500000)
//    .addItemOutput(<tconstruct:axe_head>.withTag({Material: "chaotic_metal"}) * 4)
//    .setThreadName("§5龙研聚合")
//    .setMaxThreads(1)
//    .addRecipeTooltip("§c混沌斧刃")
//    .build();
//RecipeBuilder.newBuilder("lyjhy_chaotic_sword_blade", MACHINE, 600)
//    .addEnergyPerTickInput(500000)
//    .addItemOutput(<tconstruct:sword_blade>.withTag({Material: "chaotic_metal"}) * 4)
//    .setThreadName("§5龙研聚合")
//    .setMaxThreads(1)
//    .addRecipeTooltip("§c混沌剑刃")
//    .build();

// ===================== 四相龙脉枢纽集成控制器 =====================
RecipeBuilder.newBuilder("lyjhy_dragonvein_hub", MACHINE, 600)
    .addEnergyPerTickInput(2000000)
    .addItemInput(<contenttweaker:lx1> * 2)
    .addItemInput(<contenttweaker:nls8> * 2)
    .addItemInput(<contenttweaker:wxdlb9> * 4)
    .addItemInput(<contenttweaker:casing4> * 8)
    .addItemInput(<contenttweaker:energy_core> * 8)
    .addItemInput(<contenttweaker:pcb5> * 4)
    .addItemInput(<contenttweaker:item211> * 2)
    .addItemOutput(<modularmachinery:lx_dragonvein_hub_factory_controller>)
    .setThreadName("§5龙研聚合")
    .setMaxThreads(1)
    .addRecipeTooltip("§d四相龙脉枢纽：§f龙脉工程终局精炼厂，10 线程 / 并行 2048")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_lyjhy");
    })
    .build();
