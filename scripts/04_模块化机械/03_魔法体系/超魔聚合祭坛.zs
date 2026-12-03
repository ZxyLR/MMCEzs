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
import mods.botania.RuneAltar;
//集成控制器
recipes.remove(<modularmachinery:lx_cmjhjt_factory_controller>);
recipes.addShaped("verx_r_31_1", <modularmachinery:lx_cmjhjt_factory_controller> * 1, [[<modularmachinery:lx_cmjhjt_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 1 ⇒ 最大并行 513
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_cmjhjt";          //机器ID
var counter = 0;

function addFluidRecipe(recipeName as string, machineId as string, itemInputs as IIngredient[], fluid as ILiquidStack, output as IItemStack, processingTicks as int) as void {
    RecipeBuilder.newBuilder(recipeName, machineId, processingTicks)
        .addInputs(itemInputs)
        .addFluidInput(fluid)
        .addOutput(output)
        .setMaxThreads(1)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
        })
        .build();
}
//阿萨符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<contenttweaker:hx2>,<botania:rune:15>,<botania:rune:6>,<botania:rune:3>,<botania:manaresource:2>],<liquid:fluidedmana> * 1000,
<mythicbotany:asgard_rune>,20);
counter += 1;
//华纳符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:15>,<botania:rune:4>,<botania:rune:2>,<botania:manaresource:4>,<botania:alfheimportal>],<liquid:fluidedmana> * 1000,
<mythicbotany:vanaheim_rune>,20);
counter += 1;
//精灵符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:9>,<botania:rune:5>,<botania:rune:3>,<botania:manaresource:7>,<minecraft:leaves>],<liquid:fluidedmana> * 1000,
<mythicbotany:alfheim_rune>,20);
counter += 1;
//人类符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:11>,<botania:rune:4>,<botania:rune:2>,<botania:manaresource>,<minecraft:grass>],<liquid:fluidedmana> * 1000,
<mythicbotany:midgard_rune>,20);
counter += 1;
//巨人符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:10>,<botania:rune:6>,<botania:rune:2>,<minecraft:brick>,<minecraft:concrete:15>],<liquid:fluidedmana> * 1000,
<mythicbotany:joetunheim_rune>,20);
counter += 1;
//烈焰符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:13>,<botania:rune:5>,<botania:rune:1>,<minecraft:netherbrick>,<minecraft:magma>],<liquid:fluidedmana> * 1000,
<mythicbotany:muspelheim_rune>,20);
counter += 1;
//冰雪符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:13>,<botania:rune:7>,<botania:rune>,<minecraft:iron_ingot>,<minecraft:packed_ice>],<liquid:fluidedmana> * 1000,
<mythicbotany:niflheim_rune>,20);
counter += 1;
//矮人符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:12>,<botania:rune:7>,<botania:rune:2>,<minecraft:gold_ingot>,<minecraft:iron_block>],<liquid:fluidedmana> * 1000,
<mythicbotany:nidavellir_rune>,20);
counter += 1;
//亡灵符文	
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:14>,<botania:rune:6>,<botania:rune:1>,<minecraft:gold_ingot>,<ore:itemSkull>],<liquid:fluidedmana> * 1000,
<mythicbotany:helheim_rune>,20);
counter += 1;

//盖亚意识水晶：九基础符文 + 九神族符文 + 大地精华
addFluidRecipe("demo_ff_" + counter, MACHINE,[
<botania:rune:1>,<botania:rune:2>,<botania:rune:3>,<botania:rune:4>,<botania:rune:5>,<botania:rune:6>,<botania:rune:7>,<botania:rune:8>,<botania:rune>,
<mythicbotany:midgard_rune>,<mythicbotany:helheim_rune>,<mythicbotany:alfheim_rune>,<mythicbotany:asgard_rune>,<mythicbotany:vanaheim_rune>,
<mythicbotany:niflheim_rune>,<mythicbotany:nidavellir_rune>,<mythicbotany:joetunheim_rune>,<mythicbotany:muspelheim_rune>,
<contenttweaker:meng_jh4>],<liquid:fluidedmana> * 1000,
<contenttweaker:lp1>,200);
counter += 1;

//符文祭坛-亡灵符文
mods.botania.RuneAltar.addRecipe(<mythicbotany:helheim_rune>, 
[<botania:rune:14>,<botania:rune:6>,<botania:rune:1>,<minecraft:gold_ingot>,<ore:itemSkull> ], 16000);
//精灵钢
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 100)  
.addInputs([<botania:manaresource:8>,<botania:manaresource:9>,<botania:manaresource:7>])
.addOutput(<mythicbotany:alfsteel_ingot>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<thermalfoundation:material:1024>,<thermalfoundation:material:1025>,<thermalfoundation:material:1026>,<thermalfoundation:material:1027>,
<super_solar_panels:crafting:24>,<enderio:block_holier_fog>])
.addOutput(<thermalfoundation:material:1028>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<thermalfoundation:material:893>,<thermalfoundation:material:894>,<thermalfoundation:material:895>,<thermalfoundation:material:1028>,
<contenttweaker:world_logic_core>])
.addOutput(<thermalfoundation:geode>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;
//七彩符文
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<contenttweaker:lh7>,<contenttweaker:ycnbs2>,<contenttweaker:realm_conviction>* 8,<contenttweaker:world_logic_core>* 32])
.addOutput(<contenttweaker:mlfw1>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;
//昭质锭
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 50)  
.addInputs([<extrabotany:material:1>,<contenttweaker:gd2>,<contenttweaker:gd7>,<contenttweaker:gd8>,
<contenttweaker:gd9>,<contenttweaker:bs4>])
.addOutput(<contenttweaker:gd10>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;
//故障锭
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 1)  
.addInputs([<minecraft:gold_ingot>,<minecraft:dye:4>,<deepmoblearning:glitch_fragment>])
.addOutput(<deepmoblearning:glitch_infused_ingot>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;
//纯净之水
RecipeBuilder.newBuilder("cmjhjt" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 1)  
.addInputs([<thaumcraft:bath_salts>,<liquid:water>* 1000])
.addOutput(<liquid:purifying_fluid>* 1000)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_cmjhjt");
})
.build();
counter += 1;

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_cmjhjt", "vxp_lx_cmjhjt", "CMJHJTparallelUpgrades", 512, 1, 513, "超魔聚合祭坛");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b超魔聚合祭坛 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_cmjhjt"), event.controller, true);
});
