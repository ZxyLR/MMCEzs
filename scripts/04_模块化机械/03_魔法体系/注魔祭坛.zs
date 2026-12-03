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
recipes.remove(<modularmachinery:lx_zmjt_factory_controller>);
recipes.addShaped("verx_r_48_1", <modularmachinery:lx_zmjt_factory_controller> * 1, [[<modularmachinery:lx_zmjt_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 并行升级配置 =====================
// 消耗 终极并行控制器，每次 +512 并行，最多 1 次
// 基础并行 1 ⇒ 最大并行 513
//
// ⚠️ tryRestartRecipe() 每次重启都会把 maxParallelism 重置为 factory.getAvailableParallelism()，
//    所以必须靠 preCheck 每 tick 重新写一遍（onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
// ⚠️ 顶层 val 在「命名函数」里看不见，函数体内必须重新 val 一遍。



val MACHINE = "lx_zmjt";          //机器ID
var counter = 0;
//魔力核心注魔
RecipeBuilder.newBuilder("lx_zmjt" + counter, MACHINE, 1)
.addFluidPerTickInput(<liquid:fluidedmana> * 100)
 .addAspcetInput(25, "perditio")
 .addAspcetInput(25, "ordo")
 .addAspcetInput(25, "aqua")
 .addAspcetInput(25, "ignis")
 .addAspcetInput(25, "terra")
 .addAspcetInput(25, "aer")
 .addAspcetInput(25, "metallum")  
.addInputs([<contenttweaker:mlhx2>,<thaumcraft:causality_collapser>])
.addInput(<thaumcraft:primordial_pearl>).setChance(0).setParallelizeUnaffected(true)
.addOutput(<contenttweaker:mlhx3>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_zmjt");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("lx_zmjt" + counter, MACHINE, 1)
.addFluidPerTickInput(<liquid:fluidedmana> * 100)
 .addAspcetInput(10, "perditio")
 .addAspcetInput(10, "metallum")  
  .addAspcetInput(10, "vacuos")  
.addInputs([<appliedenergistics2:material:20>,<thaumcraft:plate:3>,<thaumcraft:alumentum>,<thaumcraft:metal_alchemical>])
.addInput(<thaumcraft:primordial_pearl>).setChance(0).setParallelizeUnaffected(true)
.addOutput(<contenttweaker:jdb1>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_zmjt");
})
.build();
counter += 1;
//克瓦希尔之血：盖亚意识水晶 + 阿赖耶识立方体 + perditio 1000
RecipeBuilder.newBuilder("lx_zmjt" + counter, MACHINE, 200)
 .addAspcetInput(1000, "perditio")
.addInputs([<contenttweaker:lp1>,<contenttweaker:lf1>])
.addOutput(<mythicbotany:kvasir_blood>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_zmjt");
})
.build();
counter += 1;
//极·臻魔合金
RecipeBuilder.newBuilder("lx_zmjt" + counter, MACHINE, 200)
.addFluidPerTickInput(<liquid:fluidedmana> * 100)
 .addAspcetInput(25, "perditio")
 .addAspcetInput(25, "ordo")
 .addAspcetInput(25, "aqua")
 .addAspcetInput(25, "ignis")
 .addAspcetInput(25, "terra")
 .addAspcetInput(25, "aer")
.addInputs([<contenttweaker:item155>,<contenttweaker:item159>*8])
.addOutput(<contenttweaker:item116>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_zmjt");
})
.build();
counter += 1;
//=================魔法仪式===================
// [P1 撞名修复 2026-12] 此处 counter==4，注册名 "mofayishi4" 与 YunMengmkh\魔法仪式.zs 的「下界残片」mofayishi4 撞名；
//   魔法仪式.zs 先加载，本条一直被 MMCE 以 "already exists" 丢弃（从未生效）。
//   本条材料/源质/产出与 魔法仪式.zs 的 "mofayishi10"（注魔祭坛控制器）完全一致，该配方仍有效，故注释本条，零配方丢失。
//   保留下方 counter += 1，确保后续 lx_zmjt5 等注册名不变。
//RecipeBuilder.newBuilder("mofayishi" + counter, "mofayishi", 1)
// .addAspcetInput(400, "perditio")
// .addAspcetInput(400, "metallum")  
//.addAspcetInput(400, "vacuos")  
//.addInputs([<contenttweaker:dlb4>*4,<thaumadditions:adaminite_plate>*4,<thaumcraft:alumentum>*4,
//<thaumcraft:metal_alchemical>,<packagedthaumic:infusion_crafter>])
//.addInput(<thaumcraft:primordial_pearl>)
//.addOutput(<modularmachinery:lx_zmjt_controller>)    
//.setMaxThreads(1)  
//.addPreCheckHandler(function(event as RecipeCheckEvent) {
//    syncParallel_zmjt(event.controller, event.activeRecipe);
//})
//.build();
counter += 1;
//=================机械元始加速器控制器=================
RecipeBuilder.newBuilder("lx_zmjt" + counter, MACHINE, 100)
 .addFluidPerTickInput(<liquid:fluidedmana> * 1000)
 .addAspcetInput(400, "praecantatio")
 .addAspcetInput(400, "metallum")
 .addAspcetInput(400, "potentia")
 .addAspcetInput(400, "permutatio")
 .addAspcetInput(400, "aer")
 .addAspcetInput(400, "ignis")
 .addAspcetInput(400, "ordo")
 .addAspcetInput(400, "perditio")
 .addInputs([<thaumcraft:primordial_pearl>,<contenttweaker:mlhx3>,<thaumcraft:causality_collapser>,
    <thaumcraft:metal_alchemical_advanced>*8,<thaumictinkerer:ichor_block>*4,
    <contenttweaker:seven_sin_crystal>*4,<contenttweaker:four_realm_crystal>,<contenttweaker:lbk>])
 .addOutput(<modularmachinery:lx_ysjsq_factory_controller>)
 .setParallelized(false)
 .setMaxThreads(1)
 .addRecipeTooltip("§5机械元始加速器 §7· 集成控制器")
 .build();
counter += 1;
//=================高级附魔台===================
recipes.remove(<eplus:advanced_table>);
mods.thaumcraft.Infusion.registerRecipe(
    "gjfmt",
    "",
    <eplus:advanced_table>,
    250,
    [
        <aspect:caeles>*180,
		<aspect:auram>*400,
        <aspect:infernum>*180,
        <aspect:auram>*220,
        <aspect:visum>*220,
        <aspect:humanus>*400
    ],
    <minecraft:enchanting_table>,
    [<thaumictinkerer:osmotic_enchanter>,<enderio:block_enchanter>,<thermalexpansion:machine:13>,<ancientspellcraft:sphere_cognizance>]
);




//魔力核心框架 mlhx0（奥术工作台）
//图案：  粒 板 粒
//        板 空 板
//        粒 板 粒
//  粒 = <ancientspellcraft:devoritium_nugget>
//  板 = <thaumadditions:mithrillium_plate>
//参数顺序：registerShapedRecipe(配方名, 研究, Vis消耗, 结晶数组, 产物, 3x3图案)
//  第 3 参 Vis消耗 = 0  → 不抽法杖 Vis
//  第 4 参 结晶数组 = [] → 无需魔力结晶
mods.thaumcraft.ArcaneWorkbench.registerShapedRecipe("mlhx0", "", 0, [],
<contenttweaker:mlhx0>, [
    [<ancientspellcraft:devoritium_nugget>, <thaumadditions:mithrillium_plate>, <ancientspellcraft:devoritium_nugget>],
    [<thaumadditions:mithrillium_plate>, null, <thaumadditions:mithrillium_plate>],
    [<ancientspellcraft:devoritium_nugget>, <thaumadditions:mithrillium_plate>, <ancientspellcraft:devoritium_nugget>]
]);
//空白魔力核心
mods.thaumcraft.ArcaneWorkbench.registerShapedRecipe("kbmlhx", "", 20, [
<aspect:aer>, <aspect:ignis>, <aspect:terra>
], <contenttweaker:mlhx2>, [[
<contenttweaker:mlhx0>], [<thaumcraft:focus_3>], [<thaumadditions:mithrillium_resonator>
]]);

// ===================== 并行升级配方 =====================

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_zmjt", "vxp_lx_zmjt", "ZMJTparallelUpgrades", 512, 1, 513, "注魔祭坛");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§9╔══════ §b注魔祭坛 §9══════╗";
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_zmjt"), event.controller, true);
});
