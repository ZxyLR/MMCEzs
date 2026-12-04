import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MMEvents;
import novaeng.hypernet.HyperNetHelper;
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
recipes.remove(<modularmachinery:lx_yjc_factory_controller>);
//（本机器 factory-only=true → MMCE 不注册普通控制器，集成控制器改由「元件制造仓」制成
//  （见 元件制作仓.zs 末尾那条，带「高新科研」研究门槛），此处不再提供升级配方）


val MACHINE = "lx_yjc";          //机器ID
var counter = 0;
MachineModifier.setMaxThreads(MACHINE, 9);
//接入 HyperNet 网络：注册节点类型 + 支持白名单 + 自动挂「HyperNet 代理网络」GUI 面板
//★ 不 proxy 的话，下面所有 .requireResearch / .requireComputationPoint 都会在
//  NetNodeCache.getCache 里抛 IllegalStateException → 配方**永不出现**（且日志无提示）
HyperNetHelper.proxyMachineForHyperNet(MACHINE);




// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_yjc", "vxp_lx_yjc", "yjcParallelUpgrades", 512, 1, 513, "高新科研场");
//
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(100.0F)
.addEnergyPerTickInput(2560000)
.addInputs([<contenttweaker:casing1>,<contenttweaker:wxdlb3>,<contenttweaker:nls2>])
.addOutput(<contenttweaker:casing4>)    
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<contenttweaker:dlb4>*8,<contenttweaker:lbk>,<deepmoblearningbm:blood_infused_glitch_ingot>*2,<modularmachinery:zhandou_controller>,
<modularmachinery:tuzai_controller>,<deepmoblearning:extraction_chamber>* 32])
.addOutput(<modularmachinery:lx_loot_controller>)    
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<contenttweaker:dlb4>*8,<contenttweaker:lbk>,<deepmoblearningbm:blood_infused_glitch_ingot>*2,<modularmachinery:zhandou_controller>,
<modularmachinery:tuzai_controller>,<deepmoblearning:simulation_chamber>* 32])
.addOutput(<modularmachinery:lx_mxmns_controller>)    
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;
//MK7核心
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<mets:neutron_plate>*8,<super_solar_panels:crafting:29>*12,<custommc:item499>*12,<appliedenergistics2:material:48>*8,
<extendedcrafting:singularity:49>,<super_solar_panels:crafting:30>*2])
.addOutput(<contenttweaker:mk7>)    
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//中子组件
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)  
.addInputs([<mets:neutron_plate>*16,<mekanismecoenergistics:morecontrolcircuit:9>*32,
<mekanism:cosmicalloy>*16,<mekanismecoenergistics:solarcellavaritia:1>*8])
.addOutput(<contenttweaker:zujian6>)    
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;
//星核约束感应炉控制器（高级模块化 · 复杂配方）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:dlb4>*16,<contenttweaker:lbk>*2,<enderio:block_alloy_endergy:3>*32,
<contenttweaker:coil>*32,<enderio:block_enlightened_fused_glass>*32,<minecraft:magma>*64,
<contenttweaker:energy_core>*8,<mekanism:cosmicalloy>*8])
.addOutput(<modularmachinery:lx_stellar_crucible_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//聚能裂解炉控制器（高级模块化 · 星核链路 第3/4环）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:dlb4>*16,<contenttweaker:lbk>*2,
<contenttweaker:energy_core>*8,<mekanism:glowplasticblock>*32,<biomesoplenty:gem_block>*32,
<botania:bifrostperm>*32,<chisel:concrete_white>*64])
.addOutput(<modularmachinery:lx_jnljl_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//星核汲取平台控制器（高级模块化 · 星核链路 第2环）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:dlb4>*16,<contenttweaker:lbk>*2,
<contenttweaker:csm_block>*32,<appliedenergistics2:fluix_slab>*32,
<immersiveengineering:metal_decoration1>*32,<chisel:concrete_white1>*64])
.addOutput(<modularmachinery:lx_xhjqpt_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//深空射电望远镜控制器（高级模块化 · 星核链路 第1环）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:dlb4>*16,<contenttweaker:lbk>*2,
<chisel:futura>*32,<chisel:tyrian>*32,<chisel:laboratory>*32,
<tconstruct:clear_stained_glass>*64])
.addOutput(<modularmachinery:lx_sksdwyj_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//漩涡合金磨粉机控制器（中后期倍矿模块化 · 16 倍矿产线 · 由 add/mf.zs 的 3x3 有序合成移动至此）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:dlb4>*16,<contenttweaker:lbk>*2,<contenttweaker:energy_core>*8,
<contenttweaker:coil>*32,<mekanism:cosmicalloy>*8,<mets:neutron_plate>*16,
<enderio:block_alloy_endergy:3>*32,<contenttweaker:meng_hexin>*8])
.addOutput(<modularmachinery:mf_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;


//生物处理器模块（CPU 等级3）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<contenttweaker:cpu2>,<contenttweaker:pcb3>*4,<mets:super_circuit>*8,<threng:material:6>*4,
<contenttweaker:dlb4>*2,<mekanismecoenergistics:morecontrolcircuit:5>*2])
.addOutput(<contenttweaker:cpu3>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//光子处理器模块（CPU 等级4）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:cpu3>,<contenttweaker:pcb4>*4,<mets:living_circuit>*8,
<mekanismecoenergistics:morecontrolcircuit:8>*4,<contenttweaker:dlb4>*4,<contenttweaker:energy_core>*2,
<super_solar_panels:crafting:44>*4])
.addOutput(<contenttweaker:cpu4>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//中子处理器模块（CPU 等级5）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:cpu4>,<contenttweaker:pcb5>*4,<mets:neutron_plate>*4,
<mekanismecoenergistics:morecontrolcircuit:9>*4,<contenttweaker:energy_core>*4,<contenttweaker:dlb4>*8,
<mekanism:cosmicalloy>*2,<contenttweaker:lbk>])
.addOutput(<contenttweaker:cpu5>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//量子图形处理器模块（GPU 等级3）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<contenttweaker:gpu2>,<contenttweaker:pcb3>*4,<mets:diamond_lens>*8,
<mekanismecoenergistics:morecontrolcircuit:8>*2,<contenttweaker:dlb4>*2,<contenttweaker:energy_core>])
.addOutput(<contenttweaker:gpu3>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//内存模块（等级3）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<contenttweaker:ram2>,<contenttweaker:pcb3>*4,<appliedenergistics2:material:22>*8,
<threng:material:4>*4,<contenttweaker:dlb4>*2,<mekanism:controlcircuit:2>*4])
.addOutput(<contenttweaker:ram3>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//内存模块（等级4）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:ram3>,<contenttweaker:pcb4>*4,<appliedenergistics2:material:22>*8,
<contenttweaker:dlb4>*4,<contenttweaker:energy_core>*2,<mets:living_circuit>*4,
<super_solar_panels:crafting:44>*2])
.addOutput(<contenttweaker:ram4>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//内存模块（等级5）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 60)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([<contenttweaker:ram4>,<contenttweaker:pcb5>*4,<mets:neutron_plate>*4,
<contenttweaker:energy_core>*4,<contenttweaker:dlb4>*8,<mekanism:cosmicalloy>*2,<contenttweaker:lbk>,
<enderio:block_alloy_endergy:3>*8])
.addOutput(<contenttweaker:ram5>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//MK6核心（光子太阳能前置，对应 contenttweaker:mk5）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(1920000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<mets:neutron_plate>*6,<super_solar_panels:crafting:31>*10,<custommc:item499>*8,<appliedenergistics2:material:48>*6,
<super_solar_panels:crafting:34>*2])
.addOutput(<contenttweaker:mk5>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//MK5核心（管理员太阳能前置，对应 contenttweaker:mk4）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(1280000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<mets:neutron_plate>*4,<super_solar_panels:crafting:32>*8,<custommc:item498>*8,<appliedenergistics2:material:48>*4,
<super_solar_panels:crafting:35>*2])
.addOutput(<contenttweaker:mk4>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//光子组件（光子太阳能前置，对应 contenttweaker:zujian5）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(1920000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<mets:neutron_plate>*12,<mekanismecoenergistics:morecontrolcircuit:8>*24,
<mekanism:cosmicalloy>*12,<mekanismecoenergistics:energytabletphotonic>*6])
.addOutput(<contenttweaker:zujian5>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//管理员组件（管理员太阳能前置，对应 contenttweaker:zujian4）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 20)
.requireComputationPoint(24.0F)
.addEnergyPerTickInput(1280000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([<mets:neutron_plate>*8,<mekanismecoenergistics:morecontrolcircuit:7>*16,
<mekanism:cosmicalloy>*8,<mekanismecoenergistics:energytabletdiffractive>*4])
.addOutput(<contenttweaker:zujian4>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//苍穹研究所集成控制器（终局巨构 · 高难度高算力门槛）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 200)
.requireResearch("Research_CQYJS")
.requireComputationPoint(64.0F)
.addEnergyPerTickInput(25600000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 200)
.addInputs([
    <contenttweaker:casing5> * 16,
    <contenttweaker:casing4> * 32,
    <contenttweaker:pcb5> * 16,
    <contenttweaker:cpu5> * 4,
    <contenttweaker:ram5> * 4,
    <contenttweaker:gpu3> * 4,
    <contenttweaker:item47> * 4,
    <contenttweaker:lh7> * 4,
    <contenttweaker:nls9> * 4,
    <tconevo:metal:10> * 36,
    <contenttweaker:mk7> * 4,
    <contenttweaker:zujian6> * 4
])
.addOutput(<modularmachinery:lx_cqyjs_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//电路板雕刻工厂集成控制器（高新科研场 · 精密光刻产线）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 100)
.requireResearch("Research_PCBPRO")
.requireComputationPoint(48.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([
    <modularmachinery:pcb_controller> * 4,
    <contenttweaker:pcb4> * 8,
    <contenttweaker:pcb5> * 4,
    <contenttweaker:dlb4> * 16,
    <contenttweaker:wxdlb7> * 4,
    <contenttweaker:cpu3> * 2,
    <contenttweaker:ram3> * 2,
    <contenttweaker:casing4> * 8,
    <contenttweaker:energy_core> * 8
])
.addOutput(<modularmachinery:pcbpro_factory_controller>)
.addRecipeTooltip("§9精密光刻工厂")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//HyperNet 科技研究站（等级 2）集成控制器（解锁科技等级 8.0 ~ 9.9 终局科研树）
RecipeBuilder.newBuilder("lx_yjc" + counter, MACHINE, 120)
.requireResearch("Research_T2")
.requireComputationPoint(128.0F)
.addEnergyPerTickInput(10240000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addInputs([
    <modularmachinery:research_station_t1_factory_controller> * 1,
    <contenttweaker:cpu4> * 2,
    <contenttweaker:ram4> * 2,
    <contenttweaker:gpu2> * 2,
    <contenttweaker:pcb4> * 8,
    <contenttweaker:casing4> * 8,
    <contenttweaker:energy_core> * 8,
    <contenttweaker:dlb4> * 16
])
.addOutput(<modularmachinery:research_station_t2_factory_controller>)
.addRecipeTooltip("§bHyperNet T2 升级：§f研究站科技等级上限提升至 §a9.9§f，")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
counter += 1;

//苍流 · 三舱液相阵列集成控制器（高新科研场 · 高阶液相温差巨构，由 苍流三舱液相阵列.zs 迁移并升级难度）
RecipeBuilder.newBuilder("lx_yjc_cyan_triad_chamber", MACHINE, 120)
.requireComputationPoint(64.0F)
.addEnergyPerTickInput(10240000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 150)
.addInputs([
    <modularmachinery:neutron_activator_controller> * 4,
    <contenttweaker:casing4> * 16,
    <contenttweaker:energy_core> * 8,
    <contenttweaker:dlb4> * 16,
    <contenttweaker:pcb4> * 8,
    <contenttweaker:cpu3> * 2,
    <contenttweaker:ram3> * 2,
    <contenttweaker:lbk> * 2,
    <mekanism:cosmicalloy> * 16,
    <modularmachinery:blockfluidoutputhatch:7> * 4,
    <thermalfoundation:material:1025> * 64,
    <thermalfoundation:material:1024> * 64
])
.addOutput(<modularmachinery:cyan_triad_chamber_factory_controller>)
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();

// 轨道精炼增产模块与轨道气相循环模块配方已迁至「模块化数字组装机」（模块化数字组装机.zs）

// ============================================================================
// MKII 型机器控制器迁移（2026-12-03）
// 以下控制器原由各机器脚本的工作台/极限合成台产出，现统一迁入高新科研场。
// ============================================================================

// 超频感应炉 MKII 集成控制器
RecipeBuilder.newBuilder("lx_yjc_gyl_mk2", MACHINE, 120)
.requireResearch("Research_GXKY")
.requireComputationPoint(32.0F)
.addEnergyPerTickInput(2560000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addInputs([
    <modularmachinery:gyl_factory_controller> * 1,
    <mekanism:cosmicalloy> * 8,
    <contenttweaker:dlb4> * 8,
    <contenttweaker:energy_core> * 4,
    <contenttweaker:casing4> * 4
])
.addOutput(<modularmachinery:gyl_mk2_factory_controller>)
.addRecipeTooltip("§6超频感应炉 MKII：§f并行 512–8192，支持滑块超频")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();

// 科技重组工厂 MKII 集成控制器
RecipeBuilder.newBuilder("lx_yjc_kjczgc_mk2", MACHINE, 140)
.requireResearch("Research_GXKY")
.requireComputationPoint(40.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 60)
.addInputs([
    <modularmachinery:kjczgc_factory_controller> * 1,
    <mekanism:cosmicalloy> * 8,
    <contenttweaker:energy_core> * 8,
    <contenttweaker:dlb4> * 8,
    <modularmachinery:blockparallelcontroller:4> * 2,
    <contenttweaker:casing4> * 4
])
.addOutput(<modularmachinery:kjczgc_mk2_factory_controller>)
.addRecipeTooltip("§b科技重组工厂 MKII：§f并行 2048–16384，支持并行升级")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();

// 化工复合处理站 MKII 集成控制器
RecipeBuilder.newBuilder("lx_yjc_hxclq_mk2", MACHINE, 140)
.requireResearch("Research_GXKY")
.requireComputationPoint(40.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 60)
.addInputs([
    <modularmachinery:lx_hxclq_factory_controller> * 1,
    <contenttweaker:pcb5> * 4,
    <mekanism:cosmicalloy> * 8,
    <contenttweaker:dlb4> * 8,
    <modularmachinery:blockparallelcontroller:4> * 2,
    <contenttweaker:casing4> * 4
])
.addOutput(<modularmachinery:lx_hxclq_mk2_factory_controller>)
.addRecipeTooltip("§3化工复合处理站 MKII：§f并行 1024–16384，支持并行升级")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();

// 数控锻压机床 MKII 集成控制器
RecipeBuilder.newBuilder("lx_yjc_skdymk2", MACHINE, 180)
.requireResearch("Research_GXKY")
.requireComputationPoint(48.0F)
.addEnergyPerTickInput(10240000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 80)
.addInputs([
    <contenttweaker:casing1> * 8,
    <contenttweaker:casing3> * 8,
    <avaritia:block_resource:2> * 4,
    <jaopca:item_singularitydraconium> * 1,
    <jaopca:item_singularitythorium> * 1,
    <modularmachinery:numerical_control_machine_controller> * 2,
    <contenttweaker:world_logic_core> * 1,
    <modularmachinery:blockparallelcontroller:4> * 2
])
.addOutput(<modularmachinery:skdymk2_factory_controller>)
.addRecipeTooltip("§9数控锻压机床 MKII：§f高精度金属锻压与 IC2 压缩机配方适配")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();

// 磁约束聚变反应堆集成控制器（终局能源）
RecipeBuilder.newBuilder("lx_yjc_jbfyd", MACHINE, 300)
.requireResearch("Research_T2")
.requireComputationPoint(256.0F)
.addEnergyPerTickInput(25600000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 200)
.addInputs([
    <contenttweaker:casing4> * 32,
    <contenttweaker:energy_core> * 16,
    <contenttweaker:pcb5> * 16,
    <contenttweaker:cpu4> * 4,
    <contenttweaker:ram4> * 4,
    <mekanism:cosmicalloy> * 16,
    <contenttweaker:item211> * 4,
    <mekanismecoenergistics:morecontrolcircuit:7> * 8
])
.addOutput(<modularmachinery:lx_jbfyd_factory_controller>)
.addRecipeTooltip("§b磁约束聚变反应堆,最高 243M RF/t")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();

// 超临界蒸汽涡轮发电机集成控制器（终局能源）
RecipeBuilder.newBuilder("lx_yjc_steam_turbine", MACHINE, 260)
.requireResearch("Research_T2")
.requireComputationPoint(192.0F)
.addEnergyPerTickInput(15360000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 150)
.addInputs([
    <contenttweaker:casing4> * 24,
    <contenttweaker:energy_core> * 12,
    <contenttweaker:pcb5> * 8,
    <contenttweaker:cpu4> * 2,
    <contenttweaker:ram4> * 2,
    <modularmachinery:blockfluidoutputhatch:7> * 4,
    <thermalfoundation:material:1025> * 16,
    <contenttweaker:item211> * 2
])
.addOutput(<modularmachinery:verx_steam_turbine_factory_controller>)
.addRecipeTooltip("§b超临界蒸汽涡轮：§f双级蒸汽级联，九阶转子，最高 5 亿 RF/t")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
// 粉碎机 MKII 集成控制器
RecipeBuilder.newBuilder("lx_yjc_fsj_mk2", MACHINE, 140)
.requireResearch("Research_GXKY")
.requireComputationPoint(40.0F)
.addEnergyPerTickInput(5120000)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 60)
.addInputs([
    <modularmachinery:lx_fsj_factory_controller> * 1,
    <mekanism:cosmicalloy> * 8,
    <contenttweaker:energy_core> * 8,
    <contenttweaker:dlb4> * 8,
    <modularmachinery:blockparallelcontroller:4> * 2,
    <contenttweaker:casing4> * 4
])
.addOutput(<modularmachinery:lx_fsj_mk2_factory_controller>)
.addRecipeTooltip("§5粉碎机 MKII：§f4× 粉碎速率，24 线程，并行 1024–8192，支持超频")
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_yjc");
})
.build();
