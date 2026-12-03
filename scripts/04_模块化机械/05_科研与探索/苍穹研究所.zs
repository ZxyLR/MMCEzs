#loader crafttweaker reloadable

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MachineModifier;
import novaeng.hypernet.HyperNetHelper;

val MACHINE = "lx_cqyjs";

// ===================== 线程 =====================
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b苍穹科研"));
//接入 HyperNet 网络：注册节点类型 + 支持白名单 + 自动挂「HyperNet 代理网络」GUI 面板
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

// ── T1 · 湮灭星核 ──
RecipeBuilder.newBuilder("cqyjs_bs7", MACHINE, 300)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<contenttweaker:bs1> * 8)
    .addItemInput(<contenttweaker:bs2> * 8)
    .addItemInput(<contenttweaker:bs3> * 8)
    .addItemInput(<tconevo:metal_block:2> * 2)
    .addItemInput(<contenttweaker:item116> * 8)
    .addItemInput(<contenttweaker:item47> * 2)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 16000)
    .addItemOutput(<contenttweaker:bs7> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§c苍穹 T1：§7融合微光/熔狱/堙墟三星核与混沌金属块")
    .build();

// ── T1 · 虚空星核 ──
RecipeBuilder.newBuilder("cqyjs_bs8", MACHINE, 300)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<contenttweaker:bs4> * 8)
    .addItemInput(<contenttweaker:bs5> * 8)
    .addItemInput(<contenttweaker:bs6> * 8)
    .addItemInput(<avaritia:resource:5> * 4)
    .addItemInput(<contenttweaker:item4> * 8)
    .addItemInput(<contenttweaker:starlight_tome> * 4)
    .addFluidInput(<liquid:dlbsky_liquid> * 16000)
    .addItemOutput(<contenttweaker:bs8> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§5苍穹 T1：§7融合精灵/未知/穹末三星核与无尽催化剂")
    .build();

// ── T2 · 星洌碎晶 ──
RecipeBuilder.newBuilder("cqyjs_star_limpid_shard", MACHINE, 400)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(10000000)
    .addItemInput(<avaritia:resource:6> * 16)
    .addItemInput(<contenttweaker:item4> * 16)
    .addItemInput(<contenttweaker:mlhx3> * 8)
    .addItemInput(<avaritia:block_resource:0> * 8)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 32000)
    .addItemOutput(<contenttweaker:star_limpid_shard> * 4)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§9苍穹 T2：§7星辉液淬炼无尽与魔力核心析出星洌碎晶")
    .build();

// ── T2 · 星洌锭 ──
RecipeBuilder.newBuilder("cqyjs_star_limpid_ingot", MACHINE, 400)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(15000000)
    .addItemInput(<contenttweaker:star_limpid_shard> * 8)
    .addItemInput(<tconevo:metal_block:2> * 4)
    .addItemInput(<avaritia:block_resource:1> * 2)
    .addItemInput(<contenttweaker:item116> * 16)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 32000)
    .addItemOutput(<contenttweaker:star_limpid_ingot> * 2)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§9苍穹 T2：§7以星核等离子体熔锻星洌碎晶与无尽块")
    .build();

// ── T2 · 原初星核 ──
RecipeBuilder.newBuilder("cqyjs_bs9", MACHINE, 500)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<contenttweaker:bs7> * 2)
    .addItemInput(<contenttweaker:bs8> * 2)
    .addItemInput(<contenttweaker:item47> * 4)
    .addItemInput(<contenttweaker:lh7> * 4)
    .addItemInput(<tconevo:metal_block:2> * 4)
    .addFluidInput(<liquid:neutron> * 32000)
    .addItemOutput(<contenttweaker:bs9> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§e苍穹 T2：§7湮灭与虚空双星核在最初意志与五彩灵魂中归一")
    .build();

// ── T2 · 聚变虚空电子管 ──
RecipeBuilder.newBuilder("cqyjs_fusion_void_tube", MACHINE, 400)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(18000000)
    .addItemInput(<contenttweaker:wxdlb8> * 4)
    .addItemInput(<contenttweaker:nls8> * 2)
    .addItemInput(<contenttweaker:gpu3> * 2)
    .addItemInput(<modularmachinery:blockparallelcontroller:4> * 2)
    .addFluidInput(<liquid:dlbsky_liquid> * 24000)
    .addItemOutput(<contenttweaker:fusion_void_crystal_spire> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§3苍穹 T2：§7耦合混沌电路与混沌龙素栓的高维控制管")
    .build();

// ── T3 · 超级同步器 ──
RecipeBuilder.newBuilder("cqyjs_jn3", MACHINE, 600)
    .requireResearch("Research_CHRONO_SYNC")
    .requireComputationPoint(256.0F)
    .addEnergyPerTickInput(25000000)
    .addItemInput(<contenttweaker:jn1> * 2)
    .addItemInput(<contenttweaker:jn2> * 2)
    .addItemInput(<contenttweaker:jn4> * 2)
    .addItemInput(<contenttweaker:mk7> * 4)
    .addItemInput(<contenttweaker:zujian6> * 4)
    .addFluidInput(<liquid:cryotheum> * 32000)
    .addItemOutput(<contenttweaker:jn3> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§6苍穹 T3：§7三代同步器与中子太阳能共振凝成超级同步器")
    .build();

// ── T3 · 时空核心 ──
RecipeBuilder.newBuilder("cqyjs_hx1", MACHINE, 600)
    .requireResearch("Research_CHRONO_SYNC")
    .requireComputationPoint(256.0F)
    .addEnergyPerTickInput(35000000)
    .addItemInput(<contenttweaker:bs9> * 2)
    .addItemInput(<contenttweaker:fusion_void_crystal_spire> * 4)
    .addItemInput(<contenttweaker:jn3> * 1)
    .addItemInput(<avaritia:block_resource:1> * 4)
    .addFluidInput(<liquid:neutron> * 64000)
    .addItemOutput(<contenttweaker:hx1> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§d苍穹 T3：§7原初星核、聚变虚空管与超级同步器的终极时空锚点")
    .build();

// ── T3 · 洌涡星核 ──
RecipeBuilder.newBuilder("cqyjs_limpid_vortex_core", MACHINE, 600)
    .requireResearch("Research_CHRONO_SYNC")
    .requireComputationPoint(256.0F)
    .addEnergyPerTickInput(35000000)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 8)
    .addItemInput(<contenttweaker:bs9> * 2)
    .addItemInput(<contenttweaker:lh7> * 4)
    .addItemInput(<contenttweaker:nls9> * 4)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 64000)
    .addItemOutput(<contenttweaker:limpid_vortex_stellar_core> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§9苍穹 T3：§7星洌锭与原初星核在星辉涡流中坍缩成形")
    .build();

// ── T4 · 奥秘法球·虹晶天穹控制器（终局终极产出）──
RecipeBuilder.newBuilder("cqyjs_arcane_orb_controller", MACHINE, 1200)
    .requireResearch("Research_ARCANE_ORB")
    .requireComputationPoint(512.0F)
    .addEnergyPerTickInput(50000000)
    .addItemInput(<contenttweaker:hx1> * 4)
    .addItemInput(<contenttweaker:limpid_vortex_stellar_core> * 4)
    .addItemInput(<contenttweaker:jn3> * 2)
    .addItemInput(<contenttweaker:fusion_void_crystal_spire> * 8)
    .addItemInput(<contenttweaker:nls8> * 8)
    .addItemInput(<avaritia:block_resource:1> * 16)
    .addItemInput(<tconevo:metal_block:2> * 16)
    .addItemInput(<contenttweaker:casing5> * 32)
    .addItemInput(<contenttweaker:item47> * 8)
    .addItemInput(<contenttweaker:lh7> * 8)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 128000)
    .addItemOutput(<modularmachinery:lx_arcane_orb_factory_controller> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l终局跃迁：§f汇聚全部苍穹高阶套娃产物，铸造「奥秘法球·虹晶天穹」控制器")
    .build();

// ── 苍穹高阶制造 · 恒星熔炼厂 MK3 控制器 ──
RecipeBuilder.newBuilder("cqyjs_hengxmk3_controller", MACHINE, 400)
    .requireResearch("Research_HXRLC_MK3")
    .requireComputationPoint(256.0F)
    .addEnergyPerTickInput(25000000)
    .addItemInput(<modularmachinery:hxrlcmk2_controller> * 4)
    .addItemInput(<contenttweaker:bs7> * 2)
    .addItemInput(<contenttweaker:bs8> * 2)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 8)
    .addItemInput(<contenttweaker:nls8> * 2)
    .addItemInput(<contenttweaker:casing4> * 16)
    .addItemInput(<contenttweaker:casing5> * 16)
    .addItemInput(<modularmachinery:blockparallelcontroller:4> * 2)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 64000)
    .addItemOutput(<modularmachinery:hengxmk3_controller> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§6苍穹高阶制造：§f融合四座恒星熔炼场 MK2 与双星核，铸造「恒星熔炼厂 MK3」控制器")
    .build();

// ── 苍穹高阶制造 · 虹穹能源输入仓 (1000T容量 / 50T输入) ──
RecipeBuilder.newBuilder("cqyjs_e_in", MACHINE, 300)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<modularmachinery:blockenergyinputhatch:7> * 4)
    .addItemInput(<mmce_complement:flux_input_hatch> * 2)
    .addItemInput(<contenttweaker:nls8> * 2)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 8)
    .addItemInput(<contenttweaker:casing5> * 8)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 32000)
    .addItemOutput(<mmceguiext:e_in> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§b§l终局能源输入仓：§f1,000 T 容量 / 50 T FE/t 输入，适配全包能源输入仓位")
    .build();

// ── 苍穹高阶制造 · 虹穹能源输出仓 (1000T容量 / 50T输出) ──
RecipeBuilder.newBuilder("cqyjs_e_out", MACHINE, 300)
    .requireResearch("Research_VOID_CORE")
    .requireComputationPoint(128.0F)
    .addEnergyPerTickInput(20000000)
    .addItemInput(<modularmachinery:blockenergyoutputhatch:7> * 4)
    .addItemInput(<mmce_complement:flux_output_hatch> * 2)
    .addItemInput(<contenttweaker:nls8> * 2)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 8)
    .addItemInput(<contenttweaker:casing5> * 8)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 32000)
    .addItemOutput(<mmceguiext:e_out> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§6§l终局能源输出仓：§f1,000 T 容量 / 50 T FE/t 输出，适配全包能源输出仓位")
    .build();

// ── 苍穹高阶制造 · 奇点对撞器集成控制器 ──
RecipeBuilder.newBuilder("cqyjs_singularity_collider_controller", MACHINE, 800)
    .requireResearch("Research_CHRONO_SYNC")
    .requireComputationPoint(256.0F)
    .addEnergyPerTickInput(35000000)
    .addItemInput(<contenttweaker:hx1> * 2)
    .addItemInput(<contenttweaker:fusion_void_crystal_spire> * 4)
    .addItemInput(<contenttweaker:jn3> * 1)
    .addItemInput(<contenttweaker:bs9> * 2)
    .addItemInput(<contenttweaker:nls8> * 4)
    .addItemInput(<contenttweaker:wxdlb8> * 4)
    .addItemInput(<contenttweaker:casing5> * 16)
    .addItemInput(<avaritia:block_resource:1> * 8)
    .addItemInput(<eternalsingularity:eternal_singularity> * 4)
    .addItemInput(<mekanism:antimatterpellet> * 16)
    .addFluidInput(<liquid:neutron> * 64000)
    .addItemOutput(<modularmachinery:singularity_collider_factory_controller> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§b§l终局奇点巨构：§f汇聚时空核心、超级同步器与反物质，铸造「奇点对撞器」集成控制器")
    .build();
// ── 苍穹高阶制造 · 完美无瑕天体水晶（五星座无瑕水晶融合） ──
RecipeBuilder.newBuilder("cqyjs_wxsj6", MACHINE, 400)
    .requireResearch("Research_CHRONO_SYNC")
    .requireComputationPoint(256.0F)
    .addEnergyPerTickInput(50000000L)
    .addItemInput(<contenttweaker:wxsj1> * 1)    // 无暇天体水晶-生息
    .addItemInput(<contenttweaker:wxsj2> * 1)    // 无暇天体水晶-盾甲
    .addItemInput(<contenttweaker:wxsj3> * 1)    // 无暇天体水晶-解离
    .addItemInput(<contenttweaker:wxsj4> * 1)    // 无暇天体水晶-攻烈
    .addItemInput(<contenttweaker:wxsj5> * 1)    // 无暇天体水晶-御虚
    .addFluidInput(<liquid:molten_supercritical_infinity_liquid> * 1000)
    .addItemOutput(<contenttweaker:wxsj6> * 1)
    .setThreadName("§b苍穹科研")
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l五星座归一：§7汇聚生息/盾甲/解离/攻烈/御虚五种无瑕天体水晶")
    .addRecipeTooltip("§7消耗 §b超临界无尽熔体 1,000 mB §8| §7能耗 §e50M FE/t §8| §7耗时 §f20 秒")
    .build();