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
recipes.remove(<modularmachinery:lx_jgskj_factory_controller>);
recipes.addShaped("verx_r_37_1", <modularmachinery:lx_jgskj_factory_controller> * 1, [[<modularmachinery:lx_jgskj_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

val MACHINE = "lx_jgskj";          //机器ID
var counter = 0;



// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_jgskj", "vxp_lx_jgskj", "jgskjparallelUpgrades", 512, 1, 1024, "激光蚀刻机");
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "╔══════ §4激 光 蚀 刻 机§8══════╗";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_jgskj"), event.controller, true);
});
//注血电路板
RecipeBuilder.newBuilder("lx_jgskj" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<contenttweaker:jdb3>,<ic2:crafting:2>,<ic2:plate:13>])
.addOutput(<contenttweaker:dlb3>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jgskj");
})
.build();
counter += 1;
//魔能电路板
RecipeBuilder.newBuilder("lx_jgskj" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<contenttweaker:jdb1>,<thaumcraft:morphic_resonator>,<mekanism:controlcircuit:2>])
.addOutput(<contenttweaker:dlb1>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jgskj");
})
.build();
counter += 1;
//暗影电路板
RecipeBuilder.newBuilder("lx_jgskj" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<contenttweaker:item50>,<contenttweaker:dlb4>,<threng:material:14>,<contenttweaker:item54>])
.addOutput(<contenttweaker:item26>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jgskj");
})
.build();
counter += 1;
//光子电路板
RecipeBuilder.newBuilder("lx_jgskj" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<contenttweaker:item50>,<contenttweaker:dlb4>,<threng:material:14>,<contenttweaker:item55>])
.addOutput(<contenttweaker:item138>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jgskj");
})
.build();
counter += 1;
//模块化电路板
RecipeBuilder.newBuilder("lx_jgskj" + counter, MACHINE, 20)
.addEnergyPerTickInput(25600)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<appliedenergistics2:material:22>* 3,<appliedenergistics2:material:23>* 3,<appliedenergistics2:material:24>* 3,<contenttweaker:dlb3>* 3])
.addOutput(<contenttweaker:dlb5>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jgskj");
})
.build();
counter += 1;
// 运算模块
recipes.addShaped("verx_r_37_2", <contenttweaker:compute_module:0> * 1, [[<mekanismecoenergistics:controlcircuitavaritia:1>, <contenttweaker:item26>, <mekanismecoenergistics:controlcircuitavaritia:1>], [<contenttweaker:item26>, <modularmachinery:blocksmartinterface:0>, <contenttweaker:item26>],[<mekanismecoenergistics:controlcircuitavaritia:1>, <contenttweaker:item26>, <mekanismecoenergistics:controlcircuitavaritia:1>]]);
// 精英电路板
recipes.remove(<contenttweaker:wxdlb4>);
recipes.addShaped("verx_r_37_3", <contenttweaker:wxdlb4> * 1, [[<mekanismecoenergistics:energytabletquantum>, <mekanism:controlcircuit:2>, <mekanismecoenergistics:energytabletquantum>], [<mekanism:controlcircuit:2>, <modularmachinery:blockcasing:5>, <mekanism:controlcircuit:2>],[<mekanismecoenergistics:energytabletquantum>, <mekanism:controlcircuit:2>, <mekanismecoenergistics:energytabletquantum>]]);
//终极电路板
recipes.remove(<contenttweaker:wxdlb7>);
recipes.addShaped("verx_r_37_4", <contenttweaker:wxdlb7> * 1, [[<mekanismecoenergistics:energytabletspectral>, <contenttweaker:wxdlb4>, <mekanismecoenergistics:energytabletspectral>], [<contenttweaker:wxdlb4>, <contenttweaker:jdb2>, <contenttweaker:wxdlb4>],[<mekanismecoenergistics:energytabletspectral>, <contenttweaker:wxdlb4>, <mekanismecoenergistics:energytabletspectral>]]);
//超级电路板
recipes.remove(<contenttweaker:wxdlb3>);
recipes.addShaped("verx_r_37_5", <contenttweaker:wxdlb3> * 1, [[<mekanismecoenergistics:energytabletprotonic>, <contenttweaker:wxdlb7>, <mekanismecoenergistics:energytabletprotonic>], [<contenttweaker:wxdlb7>, <contenttweaker:dlb4>, <contenttweaker:wxdlb7>],[<mekanismecoenergistics:energytabletprotonic>, <contenttweaker:wxdlb7>, <mekanismecoenergistics:energytabletprotonic>]]);
