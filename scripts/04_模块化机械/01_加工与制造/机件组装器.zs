#loader crafttweaker reloadable
import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import novaeng.hypernet.HyperNetHelper;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;

//==================机件组装器==================

val MACHINE = "lx_jjzzq";          //机器ID
var counter = 0;
MachineModifier.setMaxThreads(MACHINE, 6);
MachineModifier.setMachinePrefix(MACHINE, "§9等级: §f1.5");



// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_jjzzq", "vxp_lx_jjzzq", "JJZZQparallelUpgrades", 4, 1, 512, "机件组装器");
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 机件组装器 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_jjzzq"), event.controller, true);
});

RecipeBuilder.newBuilder("jjzzq_0", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<mekanism:basicblock:8> * 4,
<immersiveengineering:stone_decoration>* 27,
<ic2:resource:13> * 2,
<modularmachinery:blockcasing:4> * 15
])
.addItemOutput(<modularmachinery:lx_rss_controller>)	
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)		
.build();
RecipeBuilder.newBuilder("jjzzq_1", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<fluxnetworks:fluxcore> * 4,
<appliedenergistics2:material:23> * 2,
<ic2:resource:13> * 2,
<botania:cosmetic:24>.withTag({})])
.addItemOutput(<novaeng_core:hypernet_terminal_controller>)	
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)		
.build();

RecipeBuilder.newBuilder("jjzzq_2", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<fluxnetworks:fluxcore> * 4,
<appliedenergistics2:material:22> * 2,
<ic2:resource:13> * 2,
<threng:material:4>])
.addItemOutput(<modularmachinery:research_station_t1_factory_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("jjzzq_3", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<fluxnetworks:fluxcore> * 4,
<appliedenergistics2:material:24> * 2,
<ic2:resource:13> * 2,
<enderio:item_basic_capacitor>])
.addItemOutput(<modularmachinery:computation_center_t1_factory_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("jjzzq_4", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<fluxnetworks:fluxcore> * 4,
<appliedenergistics2:material:32> * 2,
<ic2:resource:13> * 2,
<appliedenergistics2:crafting_monitor>])
.addItemOutput(<modularmachinery:database_t1_factory_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
RecipeBuilder.newBuilder("jjzzq" + counter, MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<fluxnetworks:fluxcore> * 4,
<threng:material:6> * 2,
<ic2:resource:13> * 2,
<rftools:computer_module>])
.addItemOutput(<modularmachinery:computing_matrix_t1_factory_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
counter += 1;
//元件制造仓
RecipeBuilder.newBuilder("jjzzq" + counter, MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<mekanism:basicblock:8> * 4,<contenttweaker:meng_hexin>,
<appliedenergistics2:quartz_vibrant_glass>* 2,
<contenttweaker:ji_xie_bi_1> * 2,
<super_solar_panels:crafting:42>])
.addItemOutput(<modularmachinery:lx_yjzzc_factory_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
counter += 1;
//机械臂
RecipeBuilder.newBuilder("jjzzq" + counter, MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<moreplates:invar_stick> * 4,
<immersiveengineering:material:27> * 4,<ic2:crafting:1>,
<immersiveengineering:connector:13>* 2,
<ic2:cable:4>.withTag({type: 4 as byte, insulation: 1 as byte})* 2,
<immersiveengineering:wirecoil>* 2])
.addItemOutput(<contenttweaker:ji_xie_bi_1>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
counter += 1;
//涡离分馏
RecipeBuilder.newBuilder("jjzzq_5", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<mekanism:basicblock:8> * 4,<contenttweaker:meng_hexin>,
<immersiveengineering:material:9>* 32,
<thermalexpansion:augment:640>* 4,
<thermalfoundation:upgrade:35>])
.addItemOutput(<modularmachinery:lx_olflc_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
counter += 1;

//高新科研场集成控制器 → 已挪到「元件制作仓」（元件制作仓.zs），并加「高新科研」研究门槛

//工匠锻炉
RecipeBuilder.newBuilder("jjzzq" + counter, MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<mekanism:basicblock:8> * 4,<contenttweaker:meng_hexin>,
<tconstruct:seared> * 16,
<chisel:concrete_black> * 8,
<immersiveengineering:metal_decoration0> * 8])
.addItemOutput(<modularmachinery:lx_gjdl_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
counter += 1;

//粉碎机
RecipeBuilder.newBuilder("jjzzq" + counter, MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<mekanism:basicblock:8> * 4,<contenttweaker:meng_hexin>,
<immersiveengineering:sheetmetal:8> * 16,
<immersiveengineering:material:9> * 4,
<immersiveengineering:metal_decoration0:3> * 4])
.addItemOutput(<modularmachinery:lx_fsj_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
counter += 1;

//模块化数字组装机控制器
RecipeBuilder.newBuilder("jjzzq_mkmek_ctrl", MACHINE, 400)
.addEnergyPerTickInput(600)
.addItemInputs([
    <modularmachinery:blockcasing:4> * 4,
    <mekanism:basicblock:8> * 4,
    <contenttweaker:meng_hexin>,
    <contenttweaker:ji_xie_bi_1> * 2,
    <ore:alloyUltimate> * 8,
    <contenttweaker:meng_chilun> * 4
])
.addItemOutput(<modularmachinery:mkmek_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jjzzq");
})
.setMaxThreads(1)
.build();
