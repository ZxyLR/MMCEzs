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
import novaeng.hypernet.HyperNetHelper;

val MACHINE = "lx_yjzzc";          //机器ID
var counter = 0;

// ============================================================================


// 并行安装线程：只挂载下面那一条升级配方



// 并行升级配方
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_yjzzc", "vxp_lx_yjzzc", "YJZZCparallelUpgrades", 512, 1, 513, "元件制作仓");

// 控制器 GUI：显示并行升级进度（本机原先没有 GUI handler，可安全新增）
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§7╔══════ §3元 件 制 造 仓 §7══════╗";
    info += "§7═══════════════════════";
    info += "§7═══════════════════════";
    if (ctrl.isWorking) {
        info += "§7工作状态:§b工作中";
    } else {
        info += "§7工作状态:§c空闲中";
    }
    info += "§7═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "lx_yjzzc"), event.controller, true);
});
//血魔法祭坛控制器
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2000000)
.addInputs([<bloodarsenal:stasis_plate>,<contenttweaker:dlb3>*4,<modularmachinery:blockcasing:4>*5,<contenttweaker:meng_kp1>])
.addOutput(<modularmachinery:lx_blood_altar_factory_controller>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;
//大型工业加工机控制器（中期 · 难度对齐行星合金锻炉）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2000000)
.addInputs([<contenttweaker:meng_hexin>,<contenttweaker:meng_jh2>,<contenttweaker:pcb3>*5,
<immersiveengineering:metal_decoration0>*16,<tconstruct:clear_stained_glass>*16,
<enderio:item_alloy_ingot:6>*8,<contenttweaker:jdb2>*4])
.addOutput(<modularmachinery:lx_gyzzj_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;
//数据模型压印控制器
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2000000)
.addInputs([<contenttweaker:dlb5>*4,<contenttweaker:dlb3>*4,<contenttweaker:pcb3>*5,<contenttweaker:world_logic_core>*4,<contenttweaker:starlight_tome>*4])
.addOutput(<modularmachinery:lx_mxyyj_controller>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;
//激光刻蚀机控制器
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(200000)
.addInputs([<mekanismgenerators:reactorglass:1>*3,<mekanism:machineblock2:13>*3,<environmentaltech:laser_core>*6,
<mets:diamond_lens>*3,<mekanismmultiblockmachine:laserlenses>*3,<ic2:resource:13>*32])
.addOutput(<modularmachinery:lx_jgskj_controller>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;
//注血基底板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addInputs([<contenttweaker:blood_abyss_plate>,<appliedenergistics2:material:20>,<minecraft:redstone>])
.addOutput(<contenttweaker:jdb3>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//彩虹基底板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addInputs([<contenttweaker:slb1>,<contenttweaker:slb2>,<contenttweaker:slb4>,<contenttweaker:slb5>,
<contenttweaker:slb6>,<contenttweaker:slb7>,<contenttweaker:slb8>,<contenttweaker:slb9>,<contenttweaker:slb10>,<contenttweaker:dlb5>])
.addOutput(<contenttweaker:jdb2>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//1级电路板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2560)
.addInputs([<mekanism:controlcircuit>*4,<appliedenergistics2:material:23>,<ic2:crafting:1>*2,<threng:material:6>])
.addOutput(<contenttweaker:pcb1>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//2级电路板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(5120)
.addInputs([<mekanism:controlcircuit:2>,<mekanismecoenergistics:morecontrolcircuit:2>*4,<ic2:crafting:2>*2,<contenttweaker:pcb1>*4])
.addOutput(<contenttweaker:pcb2>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//3级电路板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(10240)
.addInputs([<mekanismecoenergistics:morecontrolcircuit:2>,<mets:super_circuit>*4,<mekanismecoenergistics:morecontrolcircuit:5>*4,<contenttweaker:pcb2>*4])
.addOutput(<contenttweaker:pcb3>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//4级电路板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(20480)
.addInputs([<super_solar_panels:crafting:44>,<mekanismecoenergistics:morecontrolcircuit:7>*4,<mets:living_circuit>*4,<contenttweaker:pcb3>*4])
.addOutput(<contenttweaker:pcb4>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//5级电路板
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(20480)
.addInputs([<modularmachinery:blocksmartinterface>,<mekanismecoenergistics:energytabletneutron>*16,<contenttweaker:dlb4>*4,<contenttweaker:pcb4>*4,<contenttweaker:hx2>,<contenttweaker:jdb2>*64])
.addOutput(<contenttweaker:pcb5>)    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//无限水元件
recipes.remove(<extendedae:infinity_cell>.withTag({r: {FluidName: "water", Craft: 0 as byte, Cnt: 1 as long, Count: 0 as byte, Req: 0 as long}, t: "f"}));
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(20480)
.addInputs([<nuclearcraft:water_source_dense>*64,<cookingforblockheads:sink>*64,
<quantumstorage:upgrade:3>*64,<nae2:material:8>*4])
.addOutput(<extendedae:infinity_cell>.withTag({r: {FluidName: "water", Craft: 0 as byte, Cnt: 1 as long, Count: 0 as byte, Req: 0 as long}, t: "f"}))    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;

//无限圆石元件
recipes.remove(<extendedae:infinity_cell>.withTag({r: {Craft: 0 as byte, Cnt: 1 as long, Count: 1, id: "minecraft:cobblestone", Damage: 0 as short, Req: 0 as long}, t: "i"}));
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(20480)
.addInputs([<extendedae:infinity_cell>.withTag({r: {FluidName: "water", Craft: 0 as byte, Cnt: 1 as long, Count: 0 as byte, Req: 0 as long}, t: "f"}),
<nuclearcraft:cobblestone_generator_dense>*64,<nae2:material:4>*4])
.addOutput(<extendedae:infinity_cell>.withTag({r: {Craft: 0 as byte, Cnt: 1 as long, Count: 1, id: "minecraft:cobblestone", Damage: 0 as short, Req: 0 as long}, t: "i"}))    
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)  
.build();
counter += 1;
//无限***元件
//RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
//.addEnergyPerTickInput(20480)
//.addInputs([<extendedae:infinity_cell>.withTag({r: {FluidName: "water", Craft: 0 as byte, Cnt: 1 as long, Count: 0 as byte, Req: 0 as long}, t: "f"}),
//<extendedae:infinity_cell>.withTag({r: {Craft: 0 as byte, Cnt: 1 as long, Count: 1, id: "minecraft:cobblestone", Damage: 0 as short, Req: 0 as long}, t: "i"})
//])
//.addOutput(<extendedae:infinity_cell>.withTag({r: {FluidName: "water", Craft: 0 as byte, Cnt: 1 as long, Count: 0 as byte, Req: 0 as long}, t: "f"}))    
//.setMaxThreads(1)  
//.build();
//counter += 1;

//冷却塔控制器（中期 · 难度对齐行星合金锻炉）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2000000)
.addInputs([<contenttweaker:meng_hexin>,<contenttweaker:meng_jh2>,<contenttweaker:pcb3>*5,
<thermalfoundation:glass>*16,<chisel:marblepillar>*16,<chisel:antiblock>*16,
<torchmaster:frozen_pearl>*16])
.addOutput(<modularmachinery:lx_lqt_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;

//化工复合处理站控制器（中期 · 难度对齐行星合金锻炉）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2000000)
.addInputs([<contenttweaker:meng_hexin>,<contenttweaker:meng_jh2>,<contenttweaker:pcb3>*5,
<chisel:prismarine>*16,<botania:custombrick>*16,<chisel:stonebrick2>*16,
<enderio:item_alloy_endergy_ingot:1>*8])
.addOutput(<modularmachinery:lx_hxclq_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;

//高新科研场集成控制器
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 400)
.requireResearch("Research_GXKY")
.addEnergyPerTickInput(600)
.addItemInputs([<modularmachinery:blockcasing:4> * 4,
<mekanism:basicblock:8> * 4,<contenttweaker:meng_hexin>,
<avaritia:block_resource:2> * 8,
<enderio:block_alloy_endergy:3> * 8,
<contenttweaker:energy_core> * 4])
.addItemOutput(<modularmachinery:lx_yjc_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;

//==================== HyperNet 处理器模块（低阶 · 1~2 级）  2026-10-02 补齐 ====================
//背景：cpu1~5 / gpu1~3 / ram1~5 这 13 个模块此前全包**只有注册**（HyperNet/注册模块.zs 的
//      registerSupportedItem + addFixedUpgrade），lang 与贴图齐全但**没有任何产出配方**。
//分工：1~2 级在元件制造仓（中期档）；3 级及以上在高新科研场（高级模块化档）。
//难度：1 级 5120 FE·t⁻¹、2 级 10240 FE·t⁻¹（与 pcb2 / pcb3 同档），20 tick，不需要流体。
//结构：递进链 —— 2 级配方各吃 1 个 1 级模块；电路板沿 pcb1 → pcb2 递增。

//原始处理器模块（CPU 等级1）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(5120)
.addInputs([<contenttweaker:pcb1>,<appliedenergistics2:material:23>*2,<mets:super_circuit>,
<mekanism:controlcircuit:1>*4])
.addOutput(<contenttweaker:cpu1>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)
.build();
counter += 1;

//先进处理器模块（CPU 等级2）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(10240)
.addInputs([<contenttweaker:cpu1>,<contenttweaker:pcb2>*2,<appliedenergistics2:material:23>*4,
<mets:super_circuit>*4,<threng:material:6>,<mekanism:controlcircuit:2>*2])
.addOutput(<contenttweaker:cpu2>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)
.build();
counter += 1;

//先进图形处理器模块（GPU 等级1）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(5120)
.addInputs([<contenttweaker:pcb1>,<mets:diamond_lens>*2,<mekanismecoenergistics:morecontrolcircuit:2>*2,
<mekanism:controlcircuit:1>*2])
.addOutput(<contenttweaker:gpu1>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)
.build();
counter += 1;

//生物图形处理器模块（GPU 等级2）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(10240)
.addInputs([<contenttweaker:gpu1>,<contenttweaker:pcb2>*2,<mets:diamond_lens>*4,
<mekanismecoenergistics:morecontrolcircuit:3>*2,<mekanismecoenergistics:morecontrolcircuit:5>,
<ic2:crafting:2>*4])
.addOutput(<contenttweaker:gpu2>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)
.build();
counter += 1;

//内存模块（等级1）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(5120)
.addInputs([<contenttweaker:pcb1>,<appliedenergistics2:material:22>*2,<appliedenergistics2:material:24>,
<mekanism:controlcircuit:1>*2])
.addOutput(<contenttweaker:ram1>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)
.build();
counter += 1;

//内存模块（等级2）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(10240)
.addInputs([<contenttweaker:ram1>,<contenttweaker:pcb2>*2,<appliedenergistics2:material:22>*4,
<appliedenergistics2:material:24>*2,<threng:material:4>*2,<mekanism:controlcircuit:2>*2])
.addOutput(<contenttweaker:ram2>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjzzc");
})
.setMaxThreads(1)
.build();
counter += 1;

//光能研究站控制器（由高新科研场迁入；元件制造仓无流体仓/HyperNet算力代理，仅保留物品+电力输入）
RecipeBuilder.newBuilder("lx_yjzzc" + counter, MACHINE, 20)
.addEnergyPerTickInput(2000000)
.addInputs([<contenttweaker:dlb4>,<ic2:crafting:2>,<ic2:plate:13>])
.addOutput(<modularmachinery:lx_gnyjz_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "lx_yjzzc", 1);
    })
    .build();
counter += 1;
//模块化元始珍珠
recipes.remove(<contenttweaker:item159>);
recipes.addShaped("verx_r_47_1", <contenttweaker:item159> * 3, [[null, <contenttweaker:dlb1>, null], [<contenttweaker:dlb5>, <thaumcraft:primordial_pearl>, <contenttweaker:dlb5>],[null, <contenttweaker:dlb1>, null]]);

