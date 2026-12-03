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
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

// ===================== 并行升级 =====================
// 消耗 1 个终极并行控制器，并行 1 → 513；升级进度写控制器 customData

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_arcane_orb", "vxp_lx_arcane_orb", "arcaneOrbParallelUpgrades", 512, 1, 513, "奥秘法球·虹晶天穹");

// ===================== 第 1 层 · 虹晶与星云精华提纯 =====================

// 彩虹魔力核心 ×1
RecipeBuilder.newBuilder("arcane_orb_mlhx4", MACHINE, 600)
    .requireResearch("Research_NEBULA_PURIFY")
    .requireComputationPoint(512.0F)
    .addEnergyPerTickInput(60000000)
    .addItemInput(<contenttweaker:mlhx3> * 8)
    .addItemInput(<contenttweaker:lh7>)
    .addItemInput(<contenttweaker:limpid_vortex_stellar_core> * 2)
    .addItemInput(<avaritia:resource:5> * 8)
    .addFluidInput(<liquid:fluidedmana> * 500000)
    .addItemOutput(<contenttweaker:mlhx4> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// ===================== 第 2 层 · 星云 神格核心 =====================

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
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 终极核 ×1
RecipeBuilder.newBuilder("arcane_orb_mk8", MACHINE, 1000)
    .requireResearch("Research_OMEGA_CORE")
    .requireComputationPoint(1024.0F)
    .addEnergyPerTickInput(150000000)
    .addItemInput(<contenttweaker:mk7> * 4)
    .addItemInput(<contenttweaker:mlhx1> * 2)
    .addItemInput(<contenttweaker:limpid_vortex_stellar_core> * 4)
    .addItemInput(<contenttweaker:jn3> * 2)
    .addItemInput(<contenttweaker:item47> * 8)
    .addItemInput(<avaritia:block_resource:1> * 16)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 256000)
    .addItemOutput(<contenttweaker:mk8> * 1)
    .setMaxThreads(1)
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
    .addItemInput(<conarm:helmet_core>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_plate>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_trim>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<contenttweaker:mk8> * 2)
    .addItemInput(<contenttweaker:mlhx1> * 4)
    .addItemInput(<contenttweaker:wxsj1> * 8)
    .addItemInput(<contenttweaker:xhsj1> * 8)

    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<tconevo:metal_block:2> * 16)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 32)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 500000)
    .addItemOutput(<advanced_botany:itemnebulahelm> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云 圣甲 · 头盔")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 星云胸甲
RecipeBuilder.newBuilder("arcane_orb_nebula_chest", MACHINE, 1600)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(250000000)
    .addItemInput(<conarm:chest_core>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_plate>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_trim>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<contenttweaker:mk8> * 4)
    .addItemInput(<contenttweaker:mlhx1> * 6)
    .addItemInput(<contenttweaker:wxsj1> * 12)
    .addItemInput(<contenttweaker:xhsj1> * 12)
    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<tconevo:metal_block:2> * 24)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 48)
    .addFluidInput(<liquid:stellar_core_plasma_liquid> * 500000)
    .addItemOutput(<advanced_botany:itemnebulachest> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云 圣甲 · 胸甲")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 星云护腿
RecipeBuilder.newBuilder("arcane_orb_nebula_legs", MACHINE, 1400)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(220000000)
    .addItemInput(<conarm:leggings_core>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_plate>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_trim>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<contenttweaker:mk8> * 3)
    .addItemInput(<contenttweaker:mlhx1> * 5)
    .addItemInput(<contenttweaker:wxsj1> * 10)
    .addItemInput(<contenttweaker:xhsj1> * 10)
    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<tconevo:metal_block:2> * 20)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 40)
    .addFluidInput(<liquid:neutron> * 500000)
    .addItemOutput(<advanced_botany:itemnebulalegs> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云 圣甲 · 护腿")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();

// 星云靴子
RecipeBuilder.newBuilder("arcane_orb_nebula_boots", MACHINE, 1200)
    .requireResearch("Research_NEBULA_ARMOR")
    .requireComputationPoint(2048.0F)
    .addEnergyPerTickInput(200000000)
    .addItemInput(<conarm:boots_core>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_plate>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<conarm:armor_trim>.withTag({Material: "infinity_metal"}) * 1)
    .addItemInput(<contenttweaker:mk8> * 2)
    .addItemInput(<contenttweaker:mlhx1> * 4)
    .addItemInput(<contenttweaker:wxsj1> * 8)
    .addItemInput(<contenttweaker:xhsj1> * 8)

    .addItemInput(<advanced_botany:itemabresource:5> * 64)         // 星云尘 ×64
    .addItemInput(<tconevo:metal_block:2> * 16)
    .addItemInput(<contenttweaker:star_limpid_ingot> * 32)
    .addFluidInput(<liquid:fluidedmana> * 500000)
    .addItemOutput(<advanced_botany:itemnebulaboots> * 1)
    .setMaxThreads(1)
    .addRecipeTooltip("§d§l星云 圣甲 · 战靴")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_arcane_orb");
    })
    .build();