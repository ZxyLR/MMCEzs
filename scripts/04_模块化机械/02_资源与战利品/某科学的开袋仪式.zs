#loader crafttweaker reloadable

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;


// §9§l某科学的开袋仪式集成控制器
recipes.remove(<modularmachinery:kjys_factory_controller>);
recipes.addShaped("verx_r_50_1", <modularmachinery:kjys_factory_controller> * 1, [[<modularmachinery:kjys_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// §9§l某科学的开袋仪式控制器
recipes.remove(<modularmachinery:kjys_controller>);
recipes.addShaped("verx_r_50_2", <modularmachinery:kjys_controller> * 1, [[<minecraft:bread>, <botania:elfglass>, <minecraft:bread>], [<harvestcraft:cuttingboarditem>, <contenttweaker:meng_jh1>, <thermalfoundation:tool.shears_gold>],[<mets:living_circuit>, <botania:alfheimportal>, <mets:living_circuit>]]); 


 
// ===================== 线程配置 =====================
val MACHINE = "KJYS";                       
 
// 设置最大线程数
MachineModifier.setMaxThreads(MACHINE, 7);       

// 为每个配方创建独立的核心线程
// ===================== 并行升级配方 =====================
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("KJYS", "vxp_kjys", "parallelUpgrades", 512, 10, 20480, "某科学的开袋仪式");
     
// ===================== GUI显示并行升级 =====================
MMEvents.onControllerGUIRender( "KJYS", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    var info as string[] = [];
    info += "§9————— 某科学的开袋仪式 —————";
    info += "§9———————少女祈祷中 ——————";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "KJYS"), event.controller, true);
});

RecipeBuilder.newBuilder("pdlmh", "KJYS", 20)
.addItemInput(<extrabotany:treasurebox> )
.addEnergyPerTickInput(1000)
.addFluidInput(<liquid:sulfuricacid> * 10)
.addItemOutput(<extrabotany:rewardbag>.withTag({weight: 96})*20)
.addItemOutput(<extrabotany:rewardbag:1>.withTag({weight: 76})*12)
.addItemOutput(<extrabotany:rewardbag:2>.withTag({weight: 113})*9)
.addItemOutput(<extrabotany:rewardbag:3>.withTag({weight: 189})*9)
.addItemOutput(<extrabotany:material:3>*1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("jysfzs", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<contenttweaker:box943>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
       .addIngredient(<extrabotany:rewardbag>.withTag({weight: 96}) * 16).setChance(0.1930)
       .addIngredient(<extrabotany:rewardbag:1>.withTag({weight: 76}) * 10).setChance(0.1345)
       .addIngredient(<extrabotany:rewardbag:2>.withTag({weight: 113}) * 6).setChance(0.0760)
       .addIngredient(<extrabotany:rewardbag:3>.withTag({weight: 189}) * 6).setChance(0.0760)
       .addIngredient(<botania:manaresource:14>).setChance(0.1345)
       .addIngredient(<botania:manaresource:4> * 5).setChance(0.1170)
       .addIngredient(<extrabotany:material:6>).setChance(0.2632)
       .addIngredient(<extrabotany:material:3>).setChance(0.0058)
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("eins", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<extrabotany:rewardbag>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<botania:petal> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:1> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:2> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:3> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:4> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:5> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:6> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:7> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:8> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:9> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:10> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:11> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:12> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:13> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:14> * 6).setChance(0.0625)
        .addIngredient(<botania:petal:15> * 6).setChance(0.0625)
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("zwei", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<extrabotany:rewardbag:1>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<botania:rune> * 2).setChance(0.1053)
        .addIngredient(<botania:rune:1> * 2).setChance(0.1053)
        .addIngredient(<botania:rune:2> * 2).setChance(0.1053)
        .addIngredient(<botania:rune:3> * 2).setChance(0.1053)
        .addIngredient(<botania:rune:4>).setChance(0.0658)
        .addIngredient(<botania:rune:5>).setChance(0.0658)
        .addIngredient(<botania:rune:6>).setChance(0.0658)
        .addIngredient(<botania:rune:7>).setChance(0.0658)
        .addIngredient(<botania:rune:8>).setChance(0.0395)
        .addIngredient(<botania:rune:9>).setChance(0.0395)
        .addIngredient(<botania:rune:10>).setChance(0.0395)
        .addIngredient(<botania:rune:11>).setChance(0.0395)
        .addIngredient(<botania:rune:12>).setChance(0.0395)
        .addIngredient(<botania:rune:13>).setChance(0.0395)
        .addIngredient(<botania:rune:14>).setChance(0.0395)
        .addIngredient(<botania:rune:15>).setChance(0.0395)
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("drei", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<extrabotany:rewardbag:2>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
	   .addIngredient(<botania:manaresource> * 4).setChance(0.1327)
       .addIngredient(<botania:manaresource:1> * 4).setChance(0.1327)
       .addIngredient(<botania:manaresource:2> * 4).setChance(0.1327)
       .addIngredient(<botania:manaresource:4>).setChance(0.0796)
       .addIngredient(<botania:manaresource:23> * 8).setChance(0.0885)
       .addIngredient(<botania:manaresource:14>).setChance(0.0619)
       .addIngredient(<botania:manaresource:5> * 3).setChance(0.0708)
       .addIngredient(<botania:manaresource:7> * 3).setChance(0.0973)
       .addIngredient(<botania:manaresource:8> * 3).setChance(0.0973)
       .addIngredient(<botania:manaresource:9> * 3).setChance(0.0973)
       .addIngredient(<extrabotany:material:3>).setChance(0.0088)
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("vier", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<extrabotany:rewardbag:3>*4)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<minecraft:iron_ingot> * 4).setChance(0.1905)
        .addIngredient(<minecraft:diamond>).setChance(0.0952)
        .addIngredient(<minecraft:coal> * 6).setChance(0.2116)
        .addIngredient(<minecraft:gold_ingot> * 4).setChance(0.1270)
        .addIngredient(<minecraft:ender_pearl> * 4).setChance(0.1058)
        .addIngredient(<minecraft:redstone> * 8).setChance(0.1164)
        .addIngredient(<botania:blacklotus> * 2).setChance(0.0847)
        .addIngredient(<botania:overgrowthseed>).setChance(0.0635)
        .addIngredient(<extrabotany:buddhistrelics>).setChance(0.0053)
)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.build();

RecipeBuilder.newBuilder("KJYS_1", "KJYS", 20)
    .addEnergyPerTickInput(1000)
    .addItemInput(<extrabotany:specialbag>*25)
    .addFluidInput(<liquid:sulfuricacid> * 10)
    .addItemInput(<botania:lens>*1)
    .addItemOutput(<extrabotany:lens:6>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
    .build();
//静濑永恒
//RecipeBuilder.newBuilder("KJYS_2", "KJYS", 20)
//    .addEnergyPerTickInput(1000)
//    .addItemInput(<extrabotany:specialbag>*400)
//    .addFluidInput(<liquid:sulfuricacid> * 10)
//    .addItemInput(<enderio:item_capacitor_stellar>*1)
//    .addItemOutput(<extrabotany:silenteternity>)
//    .build();

RecipeBuilder.newBuilder("KJYS_3", "KJYS", 20)
    .addEnergyPerTickInput(1000)
    .addItemInput(<extrabotany:specialbag>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
    .addItemInput(<extrabotany:material:3>*1)
    .addItemOutput(<extrabotany:material:3>*2)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
    .build();

//盒子
RecipeBuilder.newBuilder("KJYS_4", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<aquaculture:loot:5>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<minecraft:iron_ingot>).setChance(0.08)     
        .addIngredient(<minecraft:gold_ingot>).setChance(0.07)      
        .addIngredient(<minecraft:golden_apple>).setChance(0.05)  
        .addIngredient(<minecraft:yellow_flower>).setChance(0.08)    
        .addIngredient(<minecraft:redstone>).setChance(0.08)       
        .addIngredient(<minecraft:book>).setChance(0.10)        
        .addIngredient(<minecraft:paper>).setChance(0.10)         
        .addIngredient(<minecraft:compass>).setChance(0.10)        
        .addIngredient(<minecraft:clock>).setChance(0.10)          
        .addIngredient(<minecraft:glowstone_dust>).setChance(0.07)    
        .addIngredient(<minecraft:gunpowder>).setChance(0.10)        
        .addIngredient(<minecraft:quartz>).setChance(0.07)    
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();
//财宝箱
RecipeBuilder.newBuilder("KJYS_5", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<aquaculture:loot:6>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<minecraft:iron_ingot>).setChance(0.40)    
        .addIngredient(<minecraft:gold_ingot>).setChance(0.30)    
        .addIngredient(<minecraft:diamond>).setChance(0.15)        
        .addIngredient(<minecraft:emerald>).setChance(0.15)       
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();

//海王恩惠
RecipeBuilder.newBuilder("KJYS_6", "KJYS", 20)
    .addEnergyPerTickInput(1000)
.addItemInput(<aquaculture:loot:7>)
    .addFluidInput(<liquid:sulfuricacid> * 10)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        // 工具类 5件，每件15.2%
        .addIngredient(<aquaculture:neptunium_sword>).setChance(0.05)
        .addIngredient(<aquaculture:neptunium_pickaxe>).setChance(0.60)
        .addIngredient(<aquaculture:neptunium_axe>).setChance(0.05)
        .addIngredient(<aquaculture:neptunium_shovel>).setChance(0.05)
        .addIngredient(<aquaculture:neptunium_hoe>).setChance(0.05)
        // 盔甲类 4件，每件6%，合计24% < 25%
        .addIngredient(<aquaculture:neptunium_helmet>).setChance(0.05)
        .addIngredient(<aquaculture:neptunium_chestplate>).setChance(0.05)
        .addIngredient(<aquaculture:neptunium_leggings>).setChance(0.05)
        .addIngredient(<aquaculture:neptunium_boots>).setChance(0.05)
)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "KJYS");
})
.setMaxThreads(1)
.build();