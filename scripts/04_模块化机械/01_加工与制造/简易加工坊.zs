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

//简易加工坊.
recipes.remove(<modularmachinery:lx_jyjgf_factory_controller>);
recipes.addShaped("verx_r_38_1", <modularmachinery:lx_jyjgf_factory_controller> * 1, [[<forestry:ffarm:2>, <fluxnetworks:fluxcore>, <forestry:ffarm:2>], [<fluxnetworks:fluxcore>, <mekanism:seismicreader>, <fluxnetworks:fluxcore>],[<forestry:ffarm:2>, <contenttweaker:meng_chilun>, <forestry:ffarm:2>]]);

//==================简易加工坊==================

val MACHINE = "lx_jyjgf";          //机器ID

MachineModifier.setMaxThreads(MACHINE, 6);
MachineModifier.setMachinePrefix(MACHINE, "§b等级: §f1.0");



// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_jyjgf", "vxp_lx_jyjgf", "JYJGFparallelUpgrades", 4, 1, 512, "简易加工坊");
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 简易加工坊 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_jyjgf"), event.controller, true);
});

// ===================== 染料合成 slb 系列 =====================
// 核心工厂：组装配方并返回对象（供 addFactoryRecipe 或继续链式调用）
function factoryRecipe(recipeName as string, machineId as string, inputA as IIngredient, inputB as IIngredient, output as IItemStack, processingTicks as int, energyPerTick as long) as RecipePrimer {
    return RecipeBuilder.newBuilder(recipeName, machineId, processingTicks)
        .addEnergyPerTickInput(energyPerTick)
        .addItemInput(inputA)
        .addItemInput(inputB)
        .addItemOutput(output)
		.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1);
}

// 便捷封装：组装后立即注册
function addFactoryRecipe(recipeName as string, machineId as string, inputA as IIngredient, inputB as IIngredient, output as IItemStack, processingTicks as int, energyPerTick as long) as void {
    factoryRecipe(recipeName, machineId, inputA, inputB, output, processingTicks, energyPerTick).build();
}
// 参数顺序：配方名, 机器ID, 输入A, 输入B, 输出, 时间(tick), 能耗(FE/t)
addFactoryRecipe("jyjgf_slb_1", MACHINE, <ore:dyeOrange>, <contenttweaker:slb3>, <contenttweaker:slb1>, 40, 100);
addFactoryRecipe("jyjgf_slb_2", MACHINE, <ore:dyeBlack>, <contenttweaker:slb3>, <contenttweaker:slb2>, 40, 100);
addFactoryRecipe("jyjgf_slb_4", MACHINE, <ore:dyePurple>, <contenttweaker:slb3>, <contenttweaker:slb4>, 40, 100);
addFactoryRecipe("jyjgf_slb_5", MACHINE, <ore:dyeLightBlue>, <contenttweaker:slb3>, <contenttweaker:slb5>, 40, 100);
addFactoryRecipe("jyjgf_slb_6", MACHINE, <ore:dyeWhite>, <contenttweaker:slb3>, <contenttweaker:slb6>, 40, 100);
addFactoryRecipe("jyjgf_slb_7", MACHINE, <ore:dyeLightGray>, <contenttweaker:slb3>, <contenttweaker:slb7>, 40, 100);
addFactoryRecipe("jyjgf_slb_8", MACHINE, <ore:dyeMagenta>, <contenttweaker:slb3>, <contenttweaker:slb8>, 40, 100);
addFactoryRecipe("jyjgf_slb_9", MACHINE, <ore:dyePink>, <contenttweaker:slb3>, <contenttweaker:slb9>, 40, 100);
addFactoryRecipe("jyjgf_slb_10", MACHINE, <ore:dyeLime>, <contenttweaker:slb3>, <contenttweaker:slb10>, 40, 100);

RecipeBuilder.newBuilder("jyjgf_0", MACHINE, 20)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<ore:treeSapling>)
.addItemOutput(<minecraft:deadbush>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)			
.build();

RecipeBuilder.newBuilder("jyjgf_1", MACHINE, 600)
.addItemInputs([<modularmachinery:blockcasing> * 16,
<thermalfoundation:material:288> * 4,
<ore:itemInsulatedGlassCable> * 8,
<ic2:crafting:2>* 4])
.addItemInput(<immersiveengineering:tool>).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<modularmachinery:lx_jjzzq_factory_controller>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)			
.build();

RecipeBuilder.newBuilder("jyjgf_2", MACHINE, 160)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<minecraft:clay>)
.addItemOutput(<tconstruct:materials:2>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();

RecipeBuilder.newBuilder("jyjgf_3", MACHINE, 80)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<minecraft:clay_ball>)
.addItemOutput(<tconstruct:dried_clay>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();

RecipeBuilder.newBuilder("jyjgf_4", MACHINE, 40)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<tconstruct:edible:1>)
.addItemOutput(<tconstruct:edible:31>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();

RecipeBuilder.newBuilder("jyjgf_5", MACHINE, 40)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<tconstruct:edible:2>)
.addItemOutput(<tconstruct:edible:32>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();

RecipeBuilder.newBuilder("jyjgf_6", MACHINE, 40)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<tconstruct:edible:3>)
.addItemOutput(<tconstruct:edible:33>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();

RecipeBuilder.newBuilder("jyjgf_7", MACHINE, 40)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<tconstruct:edible:4>)
.addItemOutput(<tconstruct:edible:34>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();

RecipeBuilder.newBuilder("jyjgf_8", MACHINE, 40)
.addItemInput(<tconstruct:rack:1>.withTag({textureBlock: {id: "minecraft:wooden_slab", Count: 1, Damage: 0 as short}})).setChance(0).setParallelizeUnaffected(true)
.addItemInput(<minecraft:slime_ball>)
.addItemOutput(<tconstruct:edible:30>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {        
verxParallel.sync(event.controller, event.activeRecipe, "lx_jyjgf");
})
.setMaxThreads(1)				
.build();
furnace.addRecipe(<contenttweaker:slb3>, <ic2:crafting>);
// 晶素锭
recipes.addShaped("verx_r_38_2", <extendedcrafting:material:24> * 1, [[<contenttweaker:item50>, <avaritia:resource:0>, <contenttweaker:item50>], [<avaritia:resource:0>, <minecraft:nether_star>, <avaritia:resource:0>],[<contenttweaker:item50>, <avaritia:resource:0>, <contenttweaker:item50>]]);
//熔炉-塑料板

//模块化合金
recipes.addShaped("verx_r_38_3", <contenttweaker:item50> * 1, [
 [<contenttweaker:item51>, <contenttweaker:item51>, <contenttweaker:item51>],
 [<super_solar_panels:crafting:3>, <super_solar_panels:crafting:3>, <super_solar_panels:crafting:3>],
 [<contenttweaker:item51>, <contenttweaker:item51>, <contenttweaker:item51>]
 ]);