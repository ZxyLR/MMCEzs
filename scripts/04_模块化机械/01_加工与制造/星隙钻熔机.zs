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

// §l§5星隙钻熔重械控制器
recipes.remove(<modularmachinery:xxzrj_controller>);
recipes.addShaped("verx_r_51_1", <modularmachinery:xxzrj_controller> * 1, [[<contenttweaker:meng_hexin>, <contenttweaker:meng_ny1>, <contenttweaker:meng_hexin>], [<thermalexpansion:augment:352>, <thermalexpansion:augment:656>, <thermalexpansion:augment:672>],[<thaumicbases:crystalblockfire>, <thaumicbases:crystalblockfire>, <thaumicbases:crystalblockfire>]]);
// §l§5星隙钻熔重械集成控制器
recipes.remove(<modularmachinery:xxzrj_factory_controller>);
recipes.addShaped("verx_r_51_2", <modularmachinery:xxzrj_factory_controller> * 1, [[<modularmachinery:xxzrj_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);



// ===================== 线程配置 =====================
val MACHINE = "xxzrj";                        
 
MachineModifier.setMaxThreads( "xxzrj", 4);       
 
// ===================== 并行升级配方 =====================
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("xxzrj", "vxp_xxzrj", "XXparallelUpgrades", 512, 1, 2048, "星隙钻熔机");
     
// ===================== GUI显示并行升级 =====================
MMEvents.onControllerGUIRender( "xxzrj", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    var info as string[] = [];
    info += "§9————— §9§l星隙钻熔机 —————";
    info += "§9——————少女祈祷中 ——————";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "xxzrj"), event.controller, true);
});

RecipeBuilder.newBuilder("ry", "xxzrj", 20)
.addEnergyPerTickInput(2560)
.addItemInput(<thermalexpansion:augment:352>*16).setChance(0.0).setParallelizeUnaffected(true)
.addFluidInput(<liquid:ic2coolant> * 10)
.addFluidOutput(<liquid:lava>*100)
.addFluidOutput(<liquid:ic2distilled_water>*10)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "xxzrj");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("sy", "xxzrj", 20)
.addEnergyPerTickInput(2560)
.addItemInput(<mets:te:41>*16).setChance(0.0).setParallelizeUnaffected(true)
.addFluidInput(<liquid:fluidedmana> * 1000)
.addFluidOutput(<liquid:crude_oil>*100)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "xxzrj");
})
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("ryry", "xxzrj", 20)
.addEnergyPerTickInput(2560)
.addItemInput(<minecraft:magma>*16).setChance(0.0).setParallelizeUnaffected(true)
.addFluidInput(<liquid:lava>*1000)
.addFluidOutput(<liquid:ic2pahoehoe_lava>*100)
.addFluidOutput(<liquid:ic2superheated_steam>*100)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "xxzrj");
})
.setMaxThreads(1)
.build();
