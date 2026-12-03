#loader crafttweaker reloadable
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.Sync;
import crafttweaker.world.IBlockPos;
import crafttweaker.world.IWorld;
import crafttweaker.item.IItemStack;
import crafttweaker.data.IData;
import crafttweaker.item.IIngredient;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.WeightedItemStack;
import mod.mekanism.gas.IGasStack;
import mods.astralsorcery.Altar;
import crafttweaker.item.IWeightedIngredient;
//==================化工复合处理站==================

//集成控制器
recipes.remove(<modularmachinery:lx_hxclq_factory_controller>);
recipes.addShaped("verx_r_36_1", <modularmachinery:lx_hxclq_factory_controller> * 1, [[<modularmachinery:lx_hxclq_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

val MACHINE = "lx_hxclq";          //机器ID
var counter = 0;

MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.setMachinePrefix(MACHINE, "§b等级: §13.5");
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学反应"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学氧化"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学溶解"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b加压反应"));



// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_hxclq", "vxp_lx_hxclq", "HXCLQparallelUpgrades", 512, 1, 5120, "化工复合处理站");
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 化工复合处理站 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§b空闲中";
    }
    info += verxLib.overclockHudLine(ctrl);
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_hxclq"), event.controller, true);
});

RecipeAdapterBuilder.create(MACHINE, "nuclearcraft:chemical_reactor_idle")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.03, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
.addInput(<nuclearcraft:chemical_reactor_idle>).setChance(0).setParallelizeUnaffected(true)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
})
    .setThreadName("§b化学反应")
.addRecipeTooltip("§b➡️化学反应")
.build();

RecipeAdapterBuilder.create(MACHINE, "nuclearcraft:infuser_idle")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.03, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
.addInput(<nuclearcraft:infuser_idle>).setChance(0).setParallelizeUnaffected(true)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
})
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
.build();

//矿处控制器
RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:pcb5>,<contenttweaker:casing4>*64,<contenttweaker:realm_conviction>* 8,<contenttweaker:world_logic_core>*64])
.addOutput(<modularmachinery:lx_gdkc_factory_controller>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
.addInput(<ore:dustFluorite>*5)
    .addInput(<mekanism:machineblock2:6>).setChance(0).setParallelizeUnaffected(true)
    .addGasInput(<gas:sulfuricacid>*500)
    .addGasOutput(<gas:hydrofluoricacid>*1000)          //氢氟酸
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
.addRecipeTooltip("§b➡️化学反应")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:fluorite_water>*333)
    .addGasInput(<gas:sulfuricacid>*500)
    .addInput(<nuclearcraft:chemical_reactor_idle>).setChance(0).setParallelizeUnaffected(true)
    .addFluidOutput(<liquid:calcium_sulfate_solution>*333)//硫酸钙
    .addFluidOutput(<liquid:hydrofluoric_acid>*1000)          //氢氟酸
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
.addRecipeTooltip("§b➡️化学反应")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:hydrogen>*200)
    .addGasInput(<gas:chlorine>*200)
    .addGasOutput(<gas:hydrogenchloride>*200)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:oxygen>*400)
    .addGasInput(<gas:water>*200)
    .addGasOutput(<gas:oxygenenrichedwater>*200)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:oxygenenrichedwater>*200)
    .addGasInput(<gas:nutritionalpaste>*2000)
    .addGasOutput(<gas:nutrientsolution>*200)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:oxygen>*1000)
    .addGasInput(<gas:sulfurdioxide>*2000)
    .addGasOutput(<gas:sulfurtrioxide>*2000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:hydrofluoricacid>*1000)
    .addGasInput(<gas:uraniumoxide>*1000)
    .addGasOutput(<gas:uraniumhexafluoride>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:sulfurtrioxide>*1000)
    .addGasInput(<gas:water>*1000)
    .addGasOutput(<gas:sulfuricacid>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:deuterium>*1000)
    .addGasInput(<gas:tritium>*1000)
    .addGasOutput(<gas:fusionfuel>*2000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<ore:dustSulfur>*10)
    .addGasOutput(<gas:sulfurdioxide>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<ore:dustSalt>*10)
    .addOutput(<liquid:brine>*150)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<ore:dustLithium>*10)
    .addGasOutput(<gas:lithium>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<mekanism:yellowcakeuranium>*10)
    .addGasOutput(<gas:uraniumoxide>*2500)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<mekanism:reprocessedfissilefragment>)
    .addGasOutput(<gas:fissilefuel>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:water>*2000)
    .addItemInput(<mekanism:biofuel>)
    .addGasInput(<gas:hydrogen>*1000)
    .addGasOutput(<gas:ethene>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b加压反应")
	.addRecipeTooltip("§b➡️加压反应")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:water>*2000)
    .addItemInput(<mekanism:substrate>)
    .addGasInput(<gas:ethene>*1000)
    .addItemOutput(<mekanism:substrate>*80)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b加压反应")
	.addRecipeTooltip("§b➡️加压反应")
    .build();
counter += 1;
//核废水 
	RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addGasInput(<gas:uraniumhexafluoride>*1000)
    .addGasOutput(<gas:fissilefuel>*1000)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️核配方")
    .build();
counter += 1;
//异变金属
RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:lifeessence>*100000)
.addInputs(<mets:nano_living_metal>*1000,<mekanism:antimatterpellet>) 
.addOutput(<contenttweaker:item157>) 
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️核配方")
    .build();
counter += 1;
RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:water>*1000)
    .addGasInput(<gas:fissilefuel>*2000)
    .addGasOutput(<gas:nuclearwaste>*10)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️核配方")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addItemInput(<contenttweaker:plutonium_sj>*1)
    .addGasInput(<gas:nuclearwaste>*1000)
    .addGasOutput(<gas:plutonium>*500)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️钚配方")
    .build();
counter += 1;

RecipeBuilder.newBuilder("HX_" + counter, MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addItemInput(<contenttweaker:polonium_sj>*1)
    .addGasInput(<gas:nuclearwaste>*1000)
    .addGasOutput(<gas:polonium>*500)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        
    verxParallel.sync(event.controller, event.activeRecipe, "lx_hxclq");
    })
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️钋配方")
    .build();
counter += 1;

// §9钚诱剂
recipes.remove(<contenttweaker:plutonium_sj>);
recipes.addShaped("verx_r_36_2", <contenttweaker:plutonium_sj> * 1, [[<mekanism:otherdust:5>, <mekanism:otherdust:5>, <mekanism:otherdust:5>], [<mekanism:otherdust:5>, <appliedenergistics2:paint_ball:31>, <mekanism:otherdust:5>],[<mekanism:otherdust:5>, <mekanism:otherdust:5>, <mekanism:otherdust:5>]]);

// §3钋诱剂
recipes.remove(<contenttweaker:polonium_sj>);
recipes.addShaped("verx_r_36_3", <contenttweaker:polonium_sj> * 1, [[<mekanismecoenergistics:moredust:2>, <mekanismecoenergistics:moredust:2>, <mekanismecoenergistics:moredust:2>], [<mekanismecoenergistics:moredust:2>, <appliedenergistics2:paint_ball:29>, <mekanismecoenergistics:moredust:2>],[<mekanismecoenergistics:moredust:2>, <mekanismecoenergistics:moredust:2>, <mekanismecoenergistics:moredust:2>]]);

