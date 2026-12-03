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

// §9§l落星量产机控制器
recipes.remove(<modularmachinery:luoxing_controller>);
recipes.addShaped("verx_r_30_1", <modularmachinery:luoxing_controller> * 1, [[<immersiveengineering:drillhead:1>, <modularmachinery:blockcasing:2>, <modularmachinery:blockcasing:4>], [<modularmachinery:blockcasing:2>, <rftools:environmental_controller>, <modularmachinery:blockcasing:4>],[<modularmachinery:blockcasing:4>, <modularmachinery:blockcasing:4>, <modularmachinery:blockcasing:4>]]);
// §9§l落星量产机集成控制器
recipes.remove(<modularmachinery:luoxing_factory_controller>);
recipes.addShaped("verx_r_30_2", <modularmachinery:luoxing_factory_controller> * 1, [[<modularmachinery:luoxing_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);


 
// ===================== 线程配置 =====================
val MACHINE = "luoxing";                       
 
MachineModifier.setMaxThreads( "luoxing", 3);       
 
// ===================== 并行升级配方 =====================
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("luoxing", "vxp_luoxing", "LXparallelUpgrades", 512, 1, 512, "落星量产机");
     
// ===================== GUI显示并行升级 =====================
MMEvents.onControllerGUIRender( "luoxing", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    var info as string[] = [];
    info += "§9————— §9§l落星量产机 —————";
    info += "§9——————少女祈祷中 ——————";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "luoxing"), event.controller, true);
});

RecipeBuilder.newBuilder("yunshi", "luoxing", 20)
.addEnergyPerTickInput(256)
.addFluidInput(<liquid:lava> * 1000)
.addItemInput(<appliedenergistics2:sky_compass>).setChance(0.0).setParallelizeUnaffected(true)
.addItemOutput(<appliedenergistics2:sky_stone_block>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "luoxing");
})
.setMaxThreads(1)
.build();
RecipeBuilder.newBuilder("xwy", "luoxing", 20)
.addEnergyPerTickInput(256)
.addFluidInput(<liquid:ic2pahoehoe_lava> * 1000)
.addFluidInput(<liquid:water> * 1000)
.addItemInput(<ae2stuff:grower>).setChance(0.0).setParallelizeUnaffected(true)
.addItemOutput(<ic2:resource>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {      
verxParallel.sync(event.controller, event.activeRecipe, "luoxing");
})
.setMaxThreads(1)
.build();
