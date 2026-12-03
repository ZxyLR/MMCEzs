#loader crafttweaker reloadable
import mods.emcadapter.RecipeAdapter;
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
import mods.modularmachinery.RecipeStartEvent;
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

//集成控制器
recipes.remove(<modularmachinery:lx_gyjt_factory_controller>);
recipes.addShaped("verx_r_34_1", <modularmachinery:lx_gyjt_factory_controller> * 1, [[<modularmachinery:lx_gyjt_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 1 ⇒ 最大并行 513
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_gyjt";          //机器ID
var counter = 0;

RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<mythicbotany:asgard_rune>,<mythicbotany:vanaheim_rune>,<mythicbotany:alfheim_rune>,<mythicbotany:midgard_rune>,<mythicbotany:joetunheim_rune>,
<mythicbotany:muspelheim_rune>,<mythicbotany:niflheim_rune>,<mythicbotany:nidavellir_rune>,<mythicbotany:helheim_rune>])
.addInput(<contenttweaker:hx2>).setChance(0).setParallelizeUnaffected(true)
.addOutput(<contenttweaker:four_realm_crystal>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:seven_sin_crystal>,<contenttweaker:nature_prayer_leaf>* 4,<contenttweaker:four_realm_crystal>,<contenttweaker:dlb5>* 4])
.addOutput(<contenttweaker:world_logic_core>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:zw4>,<minecraft:nether_star>,<actuallyadditions:item_misc:19>,<advanced_botany:itemabresource:2>,
<extendedcrafting:material:40>,<advanced_botany:itemabresource:5>,<contenttweaker:jdb2>])
.addOutput(<contenttweaker:bs4>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:lhsj1>,<contenttweaker:mlhx3>])
.addOutput(<contenttweaker:gd8>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:lhsj2>,<contenttweaker:mlhx3>])
.addOutput(<contenttweaker:gd7>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:lhsj3>,<contenttweaker:mlhx3>])
.addOutput(<contenttweaker:gd9>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
//自然祈叶⬅️植物符文祭坛
RecipeBuilder.newBuilder("zwfwjt_a" + counter, "zwfwjt", 5)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<botania:rune:4>,<botania:rune:5>,<botania:rune:6>,<botania:rune:7>,<contenttweaker:meng_jh4>,<botania:cosmetic:16>,<contenttweaker:zw5>])
.addOutput(<contenttweaker:nature_prayer_leaf>)  
.setMaxThreads(1)    
.build();
counter += 1;
//汇聚草种⬅️植物符文祭坛
RecipeBuilder.newBuilder("zwfwjt_a" + counter, "zwfwjt", 5)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<botania:grassseeds>,<botania:grassseeds:1>,<botania:grassseeds:2>,<botania:grassseeds:3>,<botania:grassseeds:4>,
<botania:grassseeds:5>,<botania:grassseeds:6>,<botania:grassseeds:7>,<botania:grassseeds:8>])
.addOutput(<contenttweaker:zw5>)      
.setMaxThreads(1)
.build();
counter += 1;
//七罪源晶⬅️植物符文祭坛
RecipeBuilder.newBuilder("zwfwjt_a" + counter, "zwfwjt", 5)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<botania:rune:9>,<botania:rune:10>,<botania:rune:11>,<botania:rune:12>,
<botania:rune:13>,<botania:rune:14>,<botania:rune:15>,<advanced_botany:itemabresource:6>])
.addOutput(<contenttweaker:seven_sin_crystal>)     
.setMaxThreads(1) 
.build();
counter += 1;
//盖亚祭坛控制器⬅️植物符文祭坛
RecipeBuilder.newBuilder("zwfwjt_a" + counter, "zwfwjt", 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 10000)  
.addInputs([<botania:divacharm>,<contenttweaker:dlb5>* 10,<contenttweaker:nature_prayer_leaf>* 16,<contenttweaker:seven_sin_crystal>*4,
<botania:pool:3>,<extrabotany:blockorichalcos>])
.addOutput(<modularmachinery:lx_gyjt_controller>)     
.setMaxThreads(1) 
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
//灵宝块
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<thaumictinkerer:kamiresource:3>* 9,<avaritia:block_resource:2>])
.addOutput(<contenttweaker:lbk>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
//彩虹访世环控制器
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 500)  
.addInputs([<contenttweaker:ycnbs1>* 9,<contenttweaker:meng_ny1>,<contenttweaker:meng_jh1>* 4,<contenttweaker:bs4>,<modularmachinery:zwjlm_controller>])
.addOutput(<modularmachinery:lx_chfsh_controller>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
//超魔聚合祭坛控制器（魔法侧 · 消耗流体魔力）
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 5000)
.addInputs([<contenttweaker:seven_sin_crystal>*4,<contenttweaker:nature_prayer_leaf>*16,
<contenttweaker:four_realm_crystal>,<contenttweaker:world_logic_core>,<contenttweaker:lbk>,
<contenttweaker:lh2>*4,<extrabotany:material:1>*9,<mythicbotany:alfsteel_ingot>*8])
.addOutput(<modularmachinery:lx_cmjhjt_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;

//御火座控制器（魔法侧 · 消耗流体生命源质）
RecipeBuilder.newBuilder("gyjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:lifeessence> * 1000)
.addInputs([<bloodmagic:blood_rune>*8,<bloodmagic:demon_brick_2>*8,<contenttweaker:seven_sin_crystal>*4,
<contenttweaker:nature_prayer_leaf>*16,<contenttweaker:four_realm_crystal>,<contenttweaker:dlb5>*8,
<contenttweaker:lh2>*4,<contenttweaker:lbk>])
.addOutput(<modularmachinery:lx_yhz_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_gyjt");
})
.build();
counter += 1;
// 魔力钢储魔宝石
recipes.remove(<botanianeedsit:mana_capacitor_manasteel:1>);
recipes.addShaped("verx_r_34_2", <botanianeedsit:mana_capacitor_manasteel:1> * 1, [[<botania:manaresource:0>, <botania:manaresource:16>, <botania:manaresource:0>], [<botania:manaresource:1>, <contenttweaker:cnbs1>, <botania:manaresource:1>],[<botania:manaresource:2>, <botania:manaresource:16>, <botania:manaresource:2>]]);

// 魔源质钢储魔宝石
recipes.remove(<botanianeedsit:mana_capacitor_elementium:1>);
recipes.addShaped("verx_r_34_3", <botanianeedsit:mana_capacitor_elementium:1> * 1, [[<botania:manaresource:8>, <botanianeedsit:mana_capacitor_manasteel:0>, <botania:manaresource:7>], [<botanianeedsit:mana_capacitor_manasteel:0>, <botania:manaresource:9>, <botanianeedsit:mana_capacitor_manasteel:0>],[<botania:manaresource:7>, <botanianeedsit:mana_capacitor_manasteel:0>, <botania:manaresource:8>]]);

// 泰拉钢储魔宝石
recipes.remove(<botanianeedsit:mana_capacitor_terrasteel:1>);
recipes.addShaped("verx_r_34_4", <botanianeedsit:mana_capacitor_terrasteel:1> * 1, [[<botania:manaresource:4>, <botanianeedsit:mana_capacitor_elementium:0>, <botania:manaresource:4>], [<botanianeedsit:mana_capacitor_elementium:0>, <extrabotany:gildedmashedpotato>, <botanianeedsit:mana_capacitor_elementium:0>],[<botania:manaresource:4>, <botanianeedsit:mana_capacitor_elementium:0>, <botania:manaresource:4>]]);

// 精灵储能宝石
recipes.remove(<contenttweaker:cnbs2>);
recipes.addShaped("verx_r_34_5", <contenttweaker:cnbs2> * 1, [[<mythicbotany:alfsteel_ingot>, <botanianeedsit:mana_capacitor_terrasteel:0>, <mythicbotany:alfsteel_ingot>], [<botanianeedsit:mana_capacitor_terrasteel:0>, <extrabotany:material:2>, <botanianeedsit:mana_capacitor_terrasteel:0>],[<mythicbotany:alfsteel_ingot>, <botanianeedsit:mana_capacitor_terrasteel:0>, <mythicbotany:alfsteel_ingot>]]);

// 神话储能宝石
recipes.remove(<contenttweaker:cnbs3>);
recipes.addShaped("verx_r_34_6", <contenttweaker:cnbs3> * 1, [[<contenttweaker:gd7>, <contenttweaker:cnbs2>, <contenttweaker:gd2>], [<contenttweaker:cnbs2>, <contenttweaker:hx2>, <contenttweaker:cnbs2>],[<extrabotany:material:1>, <contenttweaker:cnbs2>, <contenttweaker:gd7>]]);

//魔力尘魄
recipes.remove(<contenttweaker:lh1>);
recipes.addShaped("verx_r_34_7", <contenttweaker:lh1> * 1, [[<botania:manaresource:5>, <botania:manaresource:5>, <botania:manaresource:5>], [<botania:manaresource:5>, <botania:manaresource:23>, <botania:manaresource:5>],[<botania:manaresource:5>, <botania:manaresource:5>, <botania:manaresource:5>]]);

// 暝辉尘魄
recipes.remove(<contenttweaker:lh2>);
recipes.addShaped("verx_r_34_8", <contenttweaker:lh2> * 1, [[<contenttweaker:lh1>, <contenttweaker:lh1>, <contenttweaker:lh1>], [<contenttweaker:lh1>, <contenttweaker:zw4>, <contenttweaker:lh1>],[<contenttweaker:lh1>, <contenttweaker:lh1>, <contenttweaker:lh1>]]);

// 元始尘魂
recipes.remove(<contenttweaker:lh3>);
recipes.addShaped("verx_r_34_9", <contenttweaker:lh3> * 1, [[<contenttweaker:lh2>, <contenttweaker:lh2>, <contenttweaker:lh2>], [<contenttweaker:lh2>, <thermalfoundation:material:1028>, <contenttweaker:lh2>],[<contenttweaker:lh2>, <contenttweaker:lh2>, <contenttweaker:lh2>]]);

//自我灵魂
recipes.remove(<contenttweaker:lh4>);
recipes.addShaped("verx_r_34_10", <contenttweaker:lh4> * 1, [[<contenttweaker:lh1>, <contenttweaker:zw4>, <contenttweaker:lh1>], [<contenttweaker:zw4>, <extrabotany:bottledpixie>, <contenttweaker:zw4>],[<contenttweaker:lh1>, <contenttweaker:zw4>, <contenttweaker:lh1>]]);

//本我灵魂
recipes.remove(<contenttweaker:lh5>);
recipes.addShaped("verx_r_34_11", <contenttweaker:lh5> * 1, [[<contenttweaker:lh2>, <thermalfoundation:material:1028>, <contenttweaker:lh2>], [<thermalfoundation:material:1028>, <contenttweaker:lh4>, <thermalfoundation:material:1028>],[<contenttweaker:lh2>, <thermalfoundation:material:1028>, <contenttweaker:lh2>]]);

//真我灵魂
recipes.remove(<contenttweaker:lh6>);
recipes.addShaped("verx_r_34_12", <contenttweaker:lh6> * 1, [[<contenttweaker:lh3>, <contenttweaker:lh5>, <contenttweaker:lh3>], [<contenttweaker:lh5>, <thermalfoundation:geode:0>, <contenttweaker:lh5>],[<contenttweaker:lh3>, <contenttweaker:lh5>, <contenttweaker:lh3>]]);

// §l§e敛界之证
recipes.remove(<contenttweaker:realm_conviction>);
mods.avaritia.ExtremeCrafting.addShaped("NAMEPLACEHOLDER1347", <contenttweaker:realm_conviction> * 1, [[null, <moreplates:mirion_plate>, <contenttweaker:tungsten_plate>, null, null, null, <contenttweaker:tungsten_plate>, <moreplates:mirion_plate>, null], [<moreplates:mirion_plate>, <contenttweaker:tungsten_plate>, <contenttweaker:dlb1>, <contenttweaker:jdb2>, <contenttweaker:starlight_tome>, <contenttweaker:jdb2>, <contenttweaker:dlb1>, <contenttweaker:tungsten_plate>, <moreplates:mirion_plate>],[<contenttweaker:tungsten_plate>, <contenttweaker:dlb1>, <contenttweaker:starlight_tome>, null, <contenttweaker:world_logic_core>, null, <contenttweaker:starlight_tome>, <contenttweaker:dlb1>, <contenttweaker:tungsten_plate>],[null, <contenttweaker:jdb2>, null, null, <contenttweaker:world_logic_core>, null, null, <contenttweaker:jdb2>, null],[null, <contenttweaker:starlight_tome>, <contenttweaker:world_logic_core>, <contenttweaker:world_logic_core>, <custommc:item471>, <contenttweaker:world_logic_core>, <contenttweaker:world_logic_core>, <contenttweaker:starlight_tome>, null],[null, <contenttweaker:jdb2>, null, null, <contenttweaker:world_logic_core>, null, null, <contenttweaker:jdb2>, null],[<contenttweaker:tungsten_plate>, <contenttweaker:dlb1>, <contenttweaker:starlight_tome>, null, <contenttweaker:world_logic_core>, null, <contenttweaker:starlight_tome>, <contenttweaker:dlb1>, <contenttweaker:tungsten_plate>],[<moreplates:mirion_plate>, <contenttweaker:tungsten_plate>, <contenttweaker:dlb1>, <contenttweaker:jdb2>, <contenttweaker:starlight_tome>, <contenttweaker:jdb2>, <contenttweaker:dlb1>, <contenttweaker:tungsten_plate>, <moreplates:mirion_plate>],[null, <moreplates:mirion_plate>, <contenttweaker:tungsten_plate>, null, null, null, <contenttweaker:tungsten_plate>, <moreplates:mirion_plate>, null]]);

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_gyjt", "vxp_lx_gyjt", "GYJTparallelUpgrades", 512, 1, 513, "盖亚祭坛");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b盖亚祭坛 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_gyjt"), event.controller, true);
});
