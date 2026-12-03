import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.data.IData;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.SmartInterfaceData;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.UpgradeEventHandlerWrapper;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.MachineUpgradeHelper;

//集成控制器
recipes.remove(<modularmachinery:lx_jhzzs_factory_controller>);
recipes.addShaped("verx_r_39_1", <modularmachinery:lx_jhzzs_factory_controller> * 1, [[<modularmachinery:lx_jhzzs_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// §7匠魂铸造室控制器
recipes.remove(<modularmachinery:lx_jhzzs_controller>);
recipes.addShaped("verx_r_39_2", <modularmachinery:lx_jhzzs_controller> * 1, [[<thermalfoundation:upgrade:35>, <nuclearcraft:ingot_former_idle>, <thermalfoundation:upgrade:35>], [<enderio:item_liquid_conduit:2>, <contenttweaker:meng_hexin>, <enderio:item_liquid_conduit:2>],[<enderio:item_liquid_conduit:2>, <nuclearcraft:active_cooler>, <enderio:item_liquid_conduit:2>]]);


//==================匠魂铸造室==================

val MACHINE = "lx_jhzzs";   

MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b浇铸台"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b浇铸盆"));
MachineModifier.setInternalParallelism(MACHINE, 2);
MachineModifier.setMachinePrefix(MACHINE, "§b等级: §31.5");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 匠魂铸造室 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

RecipeAdapterBuilder.create(MACHINE, "mctsmelteryio:whimcraft_smeltery_table_casting")
	.addInput(<tconstruct:casting>).setChance(0).setParallelizeUnaffected(true)
    .setThreadName("§b浇铸台")
    .setMaxThreads(1)
    .build();

    RecipeAdapterBuilder.create(MACHINE, "mctsmelteryio:whimcraft_smeltery_basin_casting")
	.addInput(<tconstruct:casting:1>).setChance(0).setParallelizeUnaffected(true)
    .setThreadName("§b浇铸盆")
    .setMaxThreads(1)
    .build();
    
// 粉色史莱姆泥土
recipes.remove(<tconevo:earth_material_block:0>);
recipes.addShaped("verx_r_39_3", <tconevo:earth_material_block:0> * 1, [[<tconstruct:materials:9>, <tconstruct:materials:9>, <tconstruct:materials:9>], [<tconstruct:materials:10>, <moretcon:ingotsolarsteel>, <tconstruct:materials:10>],[<tconstruct:materials:11>, <tconstruct:materials:11>, <tconstruct:materials:11>]]);
