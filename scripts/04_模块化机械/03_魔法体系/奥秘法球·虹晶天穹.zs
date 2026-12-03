#loader crafttweaker reloadable
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeThread;
import crafttweaker.item.IIngredient;
import novaeng.hypernet.HyperNetHelper;

val MACHINE = "lx_arcane_orb";
//接入 HyperNet 网络：注册节点类型 + 支持白名单 + 自动挂「HyperNet 代理网络」GUI 面板
//★ 不 proxy 的话，下面所有 .requireResearch / .requireComputationPoint 都会在
//  NetNodeCache.getCache 里抛 IllegalStateException → 配方**永不出现**（且日志无提示）
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

// ===================== 并行升级 =====================
// 消耗 1 个终极并行控制器，并行 1 → 513；升级进度写控制器 customData

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_arcane_orb", "vxp_lx_arcane_orb", "arcaneOrbParallelUpgrades", 512, 1, 513, "奥秘法球·虹晶天穹");

/*
 * 奥秘法球·虹晶天穹 · 终局配方链
 *
 * ★ 全部配方均以显式唯一注册名 + RecipeBuilder.newBuilder(...) 直写，
 *   不再使用依赖顶层 val / 自增变量 / 自定义函数的批量工厂，
 *   规避 1.12.2 ZenScript 顶层作用域与脚本重载（reloadable）下的解析隐患。
 *
 * ★ 本机无流体输出仓：所有配方只用 .addFluidInput / .addItemInput / .addItemOutput。
 * ★ 全部配方 .setMaxThreads(1)，单线串行，难度 >> 无尽套。
 *
 * ★ 研究门槛：T1~T2 → Research_NEBULA_PURIFY（512 T FloPS）
 *             T3    → Research_OMEGA_CORE（1024 T FloPS）
 *             套装  → Research_NEBULA_ARMOR（2048 T FloPS）
 */


// ===================== 第 1 层 · 虹晶与星云精华提纯 =====================

// 星云精华 ×2
RecipeBuilder.newBuilder("arcane_orb_nebula_essence", MACHINE, 400)
    .requireResearch("Research_NEBULA_PURIFY")
    .requireComputationPoint(512.0F)
    .addEnergyPerTickInput(30000000)
    .addItemInput(<advanced_botany:itemabresource:5> * 32)         // 星云尘 ×32
    .addItemInput(<contenttweaker:mlhx3> * 4)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 4)
    .addItemInput(<avaritia:resource:5> * 2)
    .addFluidInput(<liquid:fluidedmana> * 200000)
    .addItemOutput(<advanced_botany:itemabresource:6> * 2)         // 星云精华 ×2
    .setMaxThreads(1)
    .addRecipeTooltip("§d虹晶 T1：§7以星洌锭与无尽催化剂提纯星云精华")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 彩虹魔力核心 ×1
RecipeBuilder.newBuilder("arcane_orb_mlhx4", MACHINE, 600)
    .requireResearch("Research_NEBULA_PURIFY")
    .requireComputationPoint(512.0F)
    .addEnergyPerTickInput(60000000)
    .addItemInput(<contenttweaker:mlhx3> * 8)
    .addItemInput(<advanced_botany:itemabresource:6> * 12)         // 星云精华 ×12
    .addItemInput(<contenttweaker:limpid_vortex_stellar_core> * 2)
    .addItemInput(<avaritia:resource:5> * 8)
    .addFluidInput(<liquid:fluidedmana> * 500000)
    .addItemOutput(<contenttweaker:mlhx4> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§e虹晶 T1：§7以洌涡星核与星云精华点亮彩虹魔力核心")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// ===================== 第 2 层 · 星云终局神格核心 =====================

// 时空魔力核心 ×1
RecipeBuilder.newBuilder("arcane_orb_mlhx1", MACHINE, 800)
    .requireResearch("Research_NEBULA_PURIFY")
    .requireComputationPoint(512.0F)
    .addEnergyPerTickInput(100000000)
    .addItemInput(<contenttweaker:mlhx4> * 2)
    .addItemInput(<contenttweaker:hx1> * 2)
    .addItemInput(<contenttweaker:wxsj1> * 4)
    .addItemInput(<contenttweaker:xhsj1> * 4)
    .addItemInput(<avaritia:block_resource:1> * 8)
    .addFluidInput(<liquid:neutron> * 128000)
    .addItemOutput(<contenttweaker:mlhx1> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§5虹晶 T2：§7彩虹魔力核心与时空核心合铸时空魔力核心")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 终极红核 ×1
RecipeBuilder.newBuilder("arcane_orb_mk8", MACHINE, 1000)
    .requireResearch("Research_OMEGA_CORE")
    .requireComputationPoint(1024.0F)
    .addEnergyPerTickInput(150000000)
    .addItemInput(<contenttweaker:mlhx1> * 2)
    .addItemInput(<contenttweaker:limpid_vortex_stellar_core> * 4)
    .addItemInput(<contenttweaker:jn3> * 2)
    .addItemInput(<contenttweaker:item47> * 8)
    .addItemInput(<super_solar_panels:machines:9> * 2)
    .addItemInput(<avaritia:block_resource:1> * 16)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 256000)
    .addItemOutput(<contenttweaker:mk8> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§4§l虹晶 T3：§f融合双时空魔力核心、中子太阳能与无尽块的终局神格核")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// ===================== 第 3 层 · 星云套装四件套 =====================

// 星云头盔
RecipeBuilder.newBuilder("arcane_orb_nebula_helm", MACHINE, 1200)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(200000000)
    .addItemInput(<avaritia:infinity_helmet> * 1)
    .addItemInput(<contenttweaker:mk8> * 2)
    .addItemInput(<contenttweaker:mlhx1> * 4)
    .addItemInput(<contenttweaker:wxsj1> * 8)
    .addItemInput(<contenttweaker:xhsj1> * 8)
    .addItemInput(<advanced_botany:itemabresource:6> * 32)         // 星云精华 ×32
    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<avaritia:block_resource:1> * 16)
    .addItemInput(<tconevo:metal_block:2> * 16)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 32)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 500000)
    .addItemOutput(<advanced_botany:itemnebulahelm> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云终局圣甲 · 头盔：§7以无尽头盔为胚，注入双终局核与天体星辉")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 星云胸甲
RecipeBuilder.newBuilder("arcane_orb_nebula_chest", MACHINE, 1600)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(250000000)
    .addItemInput(<avaritia:infinity_chestplate> * 1)
    .addItemInput(<contenttweaker:mk8> * 4)
    .addItemInput(<contenttweaker:mlhx1> * 6)
    .addItemInput(<contenttweaker:wxsj1> * 12)
    .addItemInput(<contenttweaker:xhsj1> * 12)
    .addItemInput(<advanced_botany:itemabresource:6> * 48)         // 星云精华 ×48
    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<avaritia:block_resource:1> * 24)
    .addItemInput(<tconevo:metal_block:2> * 24)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 48)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 500000)
    .addItemOutput(<advanced_botany:itemnebulachest> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云终局圣甲 · 胸甲：§7以无尽胸甲为胚，熔铸四终局核与星核等离子体")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 星云护腿
RecipeBuilder.newBuilder("arcane_orb_nebula_legs", MACHINE, 1400)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(220000000)
    .addItemInput(<avaritia:infinity_pants> * 1)
    .addItemInput(<contenttweaker:mk8> * 3)
    .addItemInput(<contenttweaker:mlhx1> * 5)
    .addItemInput(<contenttweaker:wxsj1> * 10)
    .addItemInput(<contenttweaker:xhsj1> * 10)
    .addItemInput(<advanced_botany:itemabresource:6> * 40)         // 星云精华 ×40
    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<avaritia:block_resource:1> * 20)
    .addItemInput(<tconevo:metal_block:2> * 20)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 40)
    .addFluidInput(<liquid:neutron> * 500000)
    .addItemOutput(<advanced_botany:itemnebulalegs> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云终局圣甲 · 护腿：§7以无尽护腿为胚，贯注三终局核与中子素")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 星云靴子
RecipeBuilder.newBuilder("arcane_orb_nebula_boots", MACHINE, 1200)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(200000000)
    .addItemInput(<avaritia:infinity_boots> * 1)
    .addItemInput(<contenttweaker:mk8> * 2)
    .addItemInput(<contenttweaker:mlhx1> * 4)
    .addItemInput(<contenttweaker:wxsj1> * 8)
    .addItemInput(<contenttweaker:xhsj1> * 8)
    .addItemInput(<advanced_botany:itemabresource:6> * 32)         // 星云精华 ×32
    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<avaritia:block_resource:1> * 16)
    .addItemInput(<tconevo:metal_block:2> * 16)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 32)
    .addFluidInput(<liquid:fluidedmana> * 500000)
    .addItemOutput(<advanced_botany:itemnebulaboots> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云终局圣甲 · 战靴：§7以无尽战靴为胚，灌注双终局核与液态魔力")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();
