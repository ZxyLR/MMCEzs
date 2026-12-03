#loader crafttweaker reloadable
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;

//==================超频感应炉==================

val MACHINE = "gyl";
var counter = 0;
MachineModifier.setMaxThreads(MACHINE, 16);
MachineModifier.setInternalParallelism(MACHINE, 64);
MachineModifier.setMachinePrefix(MACHINE, "§9等级: §33.7");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [];	
    info += "§9========== 超频感应炉 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += verxLib.overclockHudLine(ctrl);
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});
RecipeBuilder.newBuilder("gyl_gd" + counter, MACHINE, 100)
.addEnergyPerTickInput(20000)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<extendedcrafting:material:24>,<super_solar_panels:crafting:4>,<enderio:item_alloy_endergy_ingot:5>,<thermalfoundation:material:135>,
<thermalfoundation:material:134>,<mekanismecoenergistics:moreingot>,<avaritia:resource:1>,<contenttweaker:gd1>,<mets:super_iridium_alloy>])
.addOutput(<contenttweaker:gd4>)    
.setMaxThreads(1)  
.build();
counter += 1;
RecipeBuilder.newBuilder("gyl_gd" + counter, MACHINE, 100)
.addEnergyPerTickInput(20000)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<advanced_botany:itemabresource>*2,<mythicbotany:alfsteel_ingot>* 3,<botania:manaresource:14>*4])
.addOutput(<contenttweaker:gr2>*2)    
.setMaxThreads(1)  
.build();
counter += 1;

RecipeBuilder.newBuilder("gr1", MACHINE, 20)
.addEnergyPerTickInput(20000)
.addItemInput(<nuclearcraft:compound:1>*2)       
.addItemInput(<jaopca:item_dustcobalt>*4)
.addItemInput(<contenttweaker:tungsten_dust>)
.addItemOutput(<contenttweaker:gr1>)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("blood_abyss_ingot", MACHINE, 20)
.addEnergyPerTickInput(20000)
.addItemInput(<taiga:abyssum_ingot>*2)       
.addItemInput(<tconstruct:ingots:4>)
.addFluidInput(<liquid:lifeessence>* 1000)
.addItemOutput(<contenttweaker:blood_abyss_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("jhfhslmd", MACHINE, 20)
.addEnergyPerTickInput(20000)
.addItemInput(<tconstruct:ingots:3>)       
.addItemInput(<biomesoplenty:terrestrial_artifact> * 64)
.addItemInput(<tconevo:material:1>)
.addItemOutput(<enderio:item_alloy_endergy_ingot:4>)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("heiyaoshi", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<ore:dustObsidian> * 4)
.addItemInput(<ore:dustLead>)
.addItemOutput(<thermalfoundation:glass:3>)
.addItemOutput(<thermalfoundation:material:865>).setChance(0.1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("gangding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<ore:dustCoal>)
.addItemInput(<ore:dustIron> * 3)
.addItemOutput(<ore:ingotSteel>)
.addItemOutput(<thermalfoundation:material:864>).setChance(0.1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("gangding1", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<ore:dustCoal> * 3)
.addItemInput(<minecraft:iron_ingot>)
.addItemOutput(<ore:ingotSteel>)
.addItemOutput(<thermalfoundation:material:864>).setChance(0.1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("Fe", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<minecraft:sand>)
.addItemInput(<minecraft:compass>)
.addItemOutput(<minecraft:iron_ingot> * 4)
.addItemOutput(<thermalfoundation:material:865>).setChance(0.25)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("Xh", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<minecraft:sand>)
.addItemInput(<astralsorcery:itemcraftingcomponent:2>)
.addItemOutput(<astralsorcery:itemcraftingcomponent:1>)
.addItemOutput(<thermalfoundation:material:864>).setChance(0.25)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("saitesishiying", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<minecraft:sand>)
.addItemInput(<moreplates:certus_quartz_gear>)
.addItemOutput(<appliedenergistics2:material> * 4)
.addItemOutput(<thermalfoundation:material:864>).setChance(0.1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("taiboliyading", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:tiberium_ore>)
.addItemOutput(<taiga:tiberium_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("poding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:prometheum_ore>)
.addItemOutput(<taiga:prometheum_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("dulanteding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:duranite_ore>)
.addItemOutput(<taiga:duranite_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("jiguangjinshuding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:aurorium_ore>)
.addItemOutput(<taiga:aurorium_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("ruoshitieding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:jauxum_ore>)
.addItemOutput(<taiga:jauxum_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("ouweimuding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:ovium_ore>)
.addItemOutput(<taiga:ovium_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("feihongtieding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:karmesine_ore>)
.addItemOutput(<taiga:karmesine_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("zhenjinding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:vibranium_ore>)
.addItemOutput(<taiga:vibranium_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("waleiliyading", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:valyrium_ore>)
.addItemOutput(<taiga:valyrium_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("bading", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:palladium_ore>)
.addItemOutput(<taiga:palladium_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("wuluding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:uru_ore>)
.addItemOutput(<taiga:uru_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("rongjingding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:osram_ore>)
.addItemOutput(<taiga:osram_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("lingsuding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:eezo_ore>)
.addItemOutput(<taiga:eezo_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("shenyuanjinshuding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:abyssum_ore>)
.addItemOutput(<taiga:abyssum_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("shuangliding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:dilithium_ore>)
.addItemOutput(<taiga:dilithium_ingot> * 1).setMinMaxAmount(1,3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("xuanwuyanding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:basalt_block>)
.addItemOutput(<taiga:basalt_ingot> * 9)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("yuntieding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:meteorite_block>)
.addItemOutput(<taiga:meteorite_ingot> * 9)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("heiyuntieding", MACHINE, 20)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:obsidiorite_block>)
.addItemOutput(<taiga:obsidiorite_ingot> * 9)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("dimuding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:karmesine_ingot>)
.addItemInput(<taiga:ovium_ingot>)
.addItemInput(<taiga:jauxum_ingot>)
.addItemOutput(<taiga:terrax_ingot> * 2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("taibolianding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:tiberium_ingot>*5)
.addItemInput(<taiga:basalt_ingot>)
.addItemOutput(<taiga:triberium_ingot>*1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("suijinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:triberium_ingot>*3)
.addItemInput(<ore:obsidian>*2)
.addItemInput(<taiga:abyssum_ingot>)
.addItemOutput(<taiga:fractum_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("selanding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:aurorium_ingot>*3)
.addItemInput(<tconstruct:ingots:1>*2)
.addItemOutput(<taiga:violium_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("puluokexiding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:prometheum_ingot>*3)
.addItemInput(<taiga:palladium_ingot>*3)
.addItemInput(<taiga:eezo_ingot>*1)
.addItemOutput(<taiga:proxii_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("xuanjinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<tconstruct:ingots:1>*2)
.addItemInput(<taiga:terrax_ingot>*2)
.addItemInput(<taiga:osram_ingot>*1)
.addItemOutput(<taiga:ignitz_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("dijinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:duranite_ingot>*3)
.addItemInput(<taiga:prometheum_ingot>*1)
.addItemInput(<taiga:abyssum_ingot>*1)
.addItemOutput(<taiga:imperomite_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("yangguanghejinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:valyrium_ingot>*2)
.addItemInput(<taiga:uru_ingot>*2)
.addItemInput(<taiga:nucleum_ingot>*1)
.addItemOutput(<taiga:solarium_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("xujinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:solarium_ingot>*1)
.addItemInput(<taiga:vibranium_ingot>*1)
.addItemOutput(<taiga:nihilite_ingot>*1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("liuguanghejinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:palladium_ingot>*1)
.addItemInput(<taiga:terrax_ingot>*1)
.addItemOutput(<taiga:lumix_ingot>*1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("didonghejinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<ore:obsidian>*2)
.addItemInput(<taiga:triberium_ingot>*2)
.addItemInput(<taiga:eezo_ingot>*1)
.addItemOutput(<taiga:seismum_ingot>*4)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("yaojinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:terrax_ingot>*3)
.addItemInput(<taiga:aurorium_ingot>*2)
.addItemOutput(<taiga:astrium_ingot>*2)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("niding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:palladium_ingot>*2)
.addItemInput(<taiga:duranite_ingot>*1)
.addItemInput(<taiga:osram_ingot>*1)
.addItemOutput(<taiga:niob_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("yuanjinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:uru_ingot>*3)
.addItemInput(<taiga:valyrium_ingot>*3)
.addItemInput(<taiga:osram_ingot>*1)
.addItemOutput(<taiga:yrdeen_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("yuanjinding2", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:uru_ingot>*3)
.addItemInput(<taiga:valyrium_ingot>*3)
.addItemInput(<taiga:eezo_ingot>*1)
.addItemOutput(<taiga:yrdeen_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("yuanjinding3", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:uru_ingot>*3)
.addItemInput(<taiga:valyrium_ingot>*3)
.addItemInput(<taiga:abyssum_ingot>*1)
.addItemOutput(<taiga:yrdeen_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("lijinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:eezo_ingot>*2)
.addItemInput(<taiga:abyssum_ingot>*2)
.addItemInput(<taiga:osram_ingot>*2)
.addItemInput(<taiga:obsidiorite_ingot>*9)
.addItemOutput(<taiga:iox_ingot>*1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("qiangjinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:vibranium_ingot>*1)
.addItemInput(<taiga:solarium_ingot>*1)
.addItemInput(<taiga:iox_ingot>*3)
.addItemOutput(<taiga:adamant_ingot>*1)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("liejinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:triberium_ingot>*3)
.addItemInput(<taiga:fractum_ingot>*1)
.addItemInput(<taiga:seismum_ingot>*1)
.addItemInput(<taiga:osram_ingot>*1)
.addItemOutput(<taiga:dyonite_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("fuguanghejinding", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:proxii_ingot>*3)
.addItemInput(<taiga:abyssum_ingot>*1)
.addItemInput(<taiga:osram_ingot>*1)
.addItemOutput(<taiga:nucleum_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("fuguanghejinding2", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:imperomite_ingot>*3)
.addItemInput(<taiga:prometheum_ingot>*1)
.addItemInput(<taiga:osram_ingot>*1)
.addItemOutput(<taiga:nucleum_ingot>*3)
.setMaxThreads(1) 
.build();
RecipeBuilder.newBuilder("fuguanghejinding3", MACHINE, 40)
.addEnergyPerTickInput(20000)          
.addItemInput(<taiga:niob_ingot>*3)
.addItemInput(<taiga:prometheum_ingot>*1)
.addItemInput(<taiga:abyssum_ingot>*1)
.addItemOutput(<taiga:nucleum_ingot>*3)
.setMaxThreads(1) 
.build();
