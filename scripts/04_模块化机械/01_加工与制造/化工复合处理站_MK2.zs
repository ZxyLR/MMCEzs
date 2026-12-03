import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;

val MACHINE = "lx_hxclq_mk2";

MachineModifier.setInternalParallelism(MACHINE, 1024);
MachineModifier.setMaxParallelism(MACHINE, 16384);
MachineModifier.setMaxThreads(MACHINE, 16);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学反应"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学氧化"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b化学溶解"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b加压反应"));

// [已迁移] 化工复合处理站 MKII 集成控制器配方已迁至 高新科研场.zs（Research_GXKY + 40.0 算力）

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [];
    info += "§3§l化工复合处理站 MKII";
    info += ctrl.isWorking ? "§7工作状态: §a工作中" : "§7工作状态: §c空闲中";
    info += "§7并行: §b1024–16384";
    info += verxLib.overclockHudLine(ctrl);
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, ctrl, true);
});

RecipeAdapterBuilder.create(MACHINE, "nuclearcraft:chemical_reactor_idle")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.03, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
.addInput(<nuclearcraft:chemical_reactor_idle>).setChance(0).setParallelizeUnaffected(true)
.setMaxThreads(1)
    .setThreadName("§b化学反应")
.addRecipeTooltip("§b➡️化学反应")
.build();

RecipeAdapterBuilder.create(MACHINE, "nuclearcraft:infuser_idle")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.03, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 500, 1, false).build())
.addInput(<nuclearcraft:infuser_idle>).setChance(0).setParallelizeUnaffected(true)
.setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
.build();

//矿处控制器
RecipeBuilder.newBuilder("hxclq2_0", MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:pcb5>,<contenttweaker:casing4>*64,<contenttweaker:realm_conviction>* 8,<contenttweaker:world_logic_core>*64])
.addOutput(<modularmachinery:lx_gdkc_factory_controller>)    
.setMaxThreads(1)  
.build();

RecipeBuilder.newBuilder("hxclq2_1", MACHINE, 40)
    .addEnergyPerTickInput(256000)
.addInput(<ore:dustFluorite>*5)
    .addInput(<mekanism:machineblock2:6>).setChance(0).setParallelizeUnaffected(true)
    .addGasInput(<gas:sulfuricacid>*500)
    .addGasOutput(<gas:hydrofluoricacid>*1000)          //氢氟酸
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
.addRecipeTooltip("§b➡️化学反应")
    .build();

RecipeBuilder.newBuilder("hxclq2_2", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:fluorite_water>*333)
    .addGasInput(<gas:sulfuricacid>*500)
    .addInput(<nuclearcraft:chemical_reactor_idle>).setChance(0).setParallelizeUnaffected(true)
    .addFluidOutput(<liquid:calcium_sulfate_solution>*333)//硫酸钙
    .addFluidOutput(<liquid:hydrofluoric_acid>*1000)          //氢氟酸
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
.addRecipeTooltip("§b➡️化学反应")
    .build();

RecipeBuilder.newBuilder("hxclq2_3", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:hydrogen>*200)
    .addGasInput(<gas:chlorine>*200)
    .addGasOutput(<gas:hydrogenchloride>*200)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_4", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:oxygen>*400)
    .addGasInput(<gas:water>*200)
    .addGasOutput(<gas:oxygenenrichedwater>*200)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_5", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:oxygenenrichedwater>*200)
    .addGasInput(<gas:nutritionalpaste>*2000)
    .addGasOutput(<gas:nutrientsolution>*200)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_6", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:oxygen>*1000)
    .addGasInput(<gas:sulfurdioxide>*2000)
    .addGasOutput(<gas:sulfurtrioxide>*2000)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_7", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:hydrofluoricacid>*1000)
    .addGasInput(<gas:uraniumoxide>*1000)
    .addGasOutput(<gas:uraniumhexafluoride>*1000)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_8", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:sulfurtrioxide>*1000)
    .addGasInput(<gas:water>*1000)
    .addGasOutput(<gas:sulfuricacid>*1000)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_9", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addGasInput(<gas:deuterium>*1000)
    .addGasInput(<gas:tritium>*1000)
    .addGasOutput(<gas:fusionfuel>*2000)
    .setMaxThreads(1)
    .setThreadName("§b化学灌注")
.addRecipeTooltip("§b➡️化学灌注")
    .build();

RecipeBuilder.newBuilder("hxclq2_10", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<ore:dustSulfur>*10)
    .addGasOutput(<gas:sulfurdioxide>*1000)
    .setMaxThreads(1)
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();

RecipeBuilder.newBuilder("hxclq2_11", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<ore:dustSalt>*10)
    .addOutput(<liquid:brine>*150)
    .setMaxThreads(1)
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();

RecipeBuilder.newBuilder("hxclq2_12", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<ore:dustLithium>*10)
    .addGasOutput(<gas:lithium>*1000)
    .setMaxThreads(1)
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();

RecipeBuilder.newBuilder("hxclq2_13", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<mekanism:yellowcakeuranium>*10)
    .addGasOutput(<gas:uraniumoxide>*2500)
    .setMaxThreads(1)
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();

RecipeBuilder.newBuilder("hxclq2_14", MACHINE, 40)
    .addEnergyPerTickInput(25600)
    .addItemInput(<mekanism:reprocessedfissilefragment>)
    .addGasOutput(<gas:fissilefuel>*1000)
    .setMaxThreads(1)
    .setThreadName("§b化学氧化")
	.addRecipeTooltip("§b➡️化学氧化")
    .build();

RecipeBuilder.newBuilder("hxclq2_15", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:water>*2000)
    .addItemInput(<mekanism:biofuel>)
    .addGasInput(<gas:hydrogen>*1000)
    .addGasOutput(<gas:ethene>*1000)
    .setMaxThreads(1)
    .setThreadName("§b加压反应")
	.addRecipeTooltip("§b➡️加压反应")
    .build();

RecipeBuilder.newBuilder("hxclq2_16", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:water>*2000)
    .addItemInput(<mekanism:substrate>)
    .addGasInput(<gas:ethene>*1000)
    .addItemOutput(<mekanism:substrate>*80)
    .setMaxThreads(1)
    .setThreadName("§b加压反应")
	.addRecipeTooltip("§b➡️加压反应")
    .build();
//核废水 
	RecipeBuilder.newBuilder("hxclq2_17", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addGasInput(<gas:uraniumhexafluoride>*1000)
    .addGasOutput(<gas:fissilefuel>*1000)
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️核配方")
    .build();
//异变金属
RecipeBuilder.newBuilder("hxclq2_18", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:lifeessence>*100000)
.addInputs(<mets:nano_living_metal>*1000,<mekanism:antimatterpellet>) 
.addOutput(<contenttweaker:item157>) 
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️核配方")
    .build();
RecipeBuilder.newBuilder("hxclq2_19", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addFluidInput(<liquid:water>*1000)
    .addGasInput(<gas:fissilefuel>*2000)
    .addGasOutput(<gas:nuclearwaste>*10)
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️核配方")
    .build();

RecipeBuilder.newBuilder("hxclq2_20", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addItemInput(<contenttweaker:plutonium_sj>*1)
    .addGasInput(<gas:nuclearwaste>*1000)
    .addGasOutput(<gas:plutonium>*500)
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️钚配方")
    .build();

RecipeBuilder.newBuilder("hxclq2_21", MACHINE, 40)
    .addEnergyPerTickInput(256000)
    .addItemInput(<contenttweaker:polonium_sj>*1)
    .addGasInput(<gas:nuclearwaste>*1000)
    .addGasOutput(<gas:polonium>*500)
    .setMaxThreads(1)
    .setThreadName("§b化学反应")
    .addRecipeTooltip("§b➡️钋配方")
    .build();
