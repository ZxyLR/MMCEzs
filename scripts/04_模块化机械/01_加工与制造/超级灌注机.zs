#loader crafttweaker reloadable

// ============================================================
// 超级灌注机 mekandlong —— 并行系统 + 附加配方
// ============================================================

// ---------- 基础类型 ----------
import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.item.WeightedItemStack;
import crafttweaker.item.IWeightedIngredient;
import crafttweaker.data.IData;
import crafttweaker.world.IWorld;
import crafttweaker.world.IBlockPos;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.util.Math;

// ---------- MMCE 核心 ----------
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.Sync;

// ---------- MMCE 事件 ----------
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineStructureUpdateEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.SmartInterfaceUpdateEvent;
import mods.modularmachinery.SmartInterfaceData;
import mods.modularmachinery.SmartInterfaceType;

import mods.emcadapter.RecipeAdapter;
// ---------- 其他模组 ----------
import mods.jei.JEI;
import mod.mekanism.gas.IGasStack;
import mods.botania.RuneAltar;


// ============================================================
// 常量
// ============================================================
val MACHINE        as string = "mekandlong";
val MACHINE_NAME   as string = "mekandlong";
val TIME_TICKS     as int    = 40;      // 2 秒
val ENERGY_PER_TICK as int   = 8000;    // 8000 FE/t
static MK_MAX_PARALLEL as int = 1536;   // 并行硬上限


// ============================================================
// 线程设置：6 个加工线程 + 1 个并行安装线程
// ============================================================
MachineModifier.setMaxThreads(MACHINE, 7);

MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§c基础灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§e中级灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§6高级灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§a特级灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§5特殊灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§7强压缩灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4管道灌注"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§2§l升级灌注"));

MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("mekandlong_parallel_upgrade"));


// ============================================================
// 结构扫描：统计各类并行控制器数量
// ============================================================
MMEvents.onStructureUpdate(MACHINE, function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();

    val pc0 = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller>);       // 4
    val pc1 = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:1>);     // 16
    val pc2 = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:2>);     // 64
    val pc3 = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:3>);     // 256
    val pc4 = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:4>);     // 512

    map["pc0"] = pc0;
    map["pc1"] = pc1;
    map["pc2"] = pc2;
    map["pc3"] = pc3;
    map["pc4"] = pc4;

    // 初始化安装次数
    if (isNull(map["mekandlongBonusParallel"])) {
        map["mekandlongBonusParallel"] = 0;
    }

    c.customData = dat;
});


// ============================================================
// 并行同步函数：在每条加工配方的 preCheck 里调用
// ============================================================
function syncMekandlongParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    val map = ctrl.customData.asMap();

    val pc0 = (isNull(map["pc0"]) ? 0 : map["pc0"]) as int;
    val pc1 = (isNull(map["pc1"]) ? 0 : map["pc1"]) as int;
    val pc2 = (isNull(map["pc2"]) ? 0 : map["pc2"]) as int;
    val pc3 = (isNull(map["pc3"]) ? 0 : map["pc3"]) as int;
    val pc4 = (isNull(map["pc4"]) ? 0 : map["pc4"]) as int;

    // 并行安装累计次数（每次等效一个 :4 控制器）
    val bonus = (isNull(map["mekandlongBonusParallel"]) ? 0 : map["mekandlongBonusParallel"]) as int;

    var parallel = 1 + pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + (pc4 + bonus) * 512;
    if (parallel > MK_MAX_PARALLEL) {
        parallel = MK_MAX_PARALLEL;
    }
    verxParallel.syncCustom(ctrl, recipe, parallel);
}


// ============================================================
// 控制器 GUI：显示并行控制器数量与当前并行
// ============================================================
MMEvents.onControllerGUIRender(MACHINE, function(e as ControllerGUIRenderEvent) {
    val d = D(e.controller.customData);

    val pc0 = d.getInt("pc0", 0);
    val pc1 = d.getInt("pc1", 0);
    val pc2 = d.getInt("pc2", 0);
    val pc3 = d.getInt("pc3", 0);
    val pc4 = d.getInt("pc4", 0);
    val bonus = d.getInt("mekandlongBonusParallel", 0);

    var parallel = 1 + pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + (pc4 + bonus) * 512;
    if (parallel > MK_MAX_PARALLEL) {
        parallel = MK_MAX_PARALLEL;
    }

    var info as string[] = [
        "§8╔══════ §3超 级 灌 注 机 §8══════╗",
        "§7═══════════════════════",
        "§e ⋙ 并行控制器（4）⇛ §f" + pc0,
        "§e ⋙ 并行控制器（16）⇛ §f" + pc1,
        "§e ⋙ 并行控制器（64）⇛ §f" + pc2,
        "§e ⋙ 并行控制器（256）⇛ §f" + pc3,
        "§e ⋙ 并行控制器（512）⇛ §f" + pc4,
        "§e ⋙ 并行安装次数⇛ §f" + bonus,
        "§7═══════════════════════",
        "§b ⋙ 当前最大并行⇛ §a" + parallel + "§7/§a" + MK_MAX_PARALLEL,
        "§7 ⋙ 集成控制器最大线程⇛ §a6§7（另有并行安装线程）"
    ];
    e.extraInfo = verxLib.appendDiagAndTorchHud(info, e.controller, true);
});


// ============================================================
// 并行安装配方（最多安装 2 次）
// ============================================================
RecipeBuilder.newBuilder("mekandlong_parallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        // 检查已安装次数，达到 2 次时阻止继续安装
        val ctrl = event.controller;
        val map  = ctrl.customData.asMap();
        var current = (isNull(map["mekandlongBonusParallel"]) ? 0 : map["mekandlongBonusParallel"]) as int;
        if (current >= 2) {
            event.setFailed("§c已达并行安装上限（2次）！无法继续安装。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map  = data.asMap();
        var bonus = (isNull(map["mekandlongBonusParallel"]) ? 0 : map["mekandlongBonusParallel"]) as int;
        map["mekandlongBonusParallel"] = bonus + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗一个并行控制器增加集成并行")
    .addRecipeTooltip("[并行安装] 最多安装 2 次")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .build();


// ============================================================
// 附加配方
// ============================================================

// ---------- 尾部灌注 ----------
RecipeBuilder.newBuilder("mekandlong_duct_tail", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:redstone> * 6)
    .addItemInput(<thermaldynamics:duct_0:8> * 3)
    .addItemOutput(<thermaldynamics:duct_0:4> * 3)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§4管道灌注")
    .addRecipeTooltip("§4管道灌注")
    .build();

// ---------- 头部灌注 ----------
RecipeBuilder.newBuilder("mekandlong_duct_head", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermaldynamics:duct_0:6> * 3)
    .addItemInput(<minecraft:redstone> * 6)
    .addItemOutput(<thermaldynamics:duct_0:2> * 3)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§4管道灌注")
    .addRecipeTooltip("§4管道灌注")
    .build();

// ---------- 最终的灌注 ----------
RecipeBuilder.newBuilder("mekandlong_duct_final", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermaldynamics:duct_0:9> * 1)
    .addItemInput(<thermalfoundation:material:1025> * 2)
    .addItemOutput(<thermaldynamics:duct_0:5> * 1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§4管道灌注")
    .addRecipeTooltip("§4管道灌注")
    .build();

/* §c基础灌注
# 常量定义
val MACHINE_NAME = "mekandlong";
val TIME_TICKS = 40;         # 0.5秒 = 10 ticks
val ENERGY_PER_TICK = 8000; # 5k FE/t
*/
# 配方 1: 压缩红石 + 8铁锭 → 8富集合金
RecipeBuilder.newBuilder("recipe_1_enriched_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedredstone>)
    .addItemInput(<ore:ingotIron> * 8)
    .addItemOutput(<mekanism:enrichedalloy> * 8)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§c基础灌注")
    .addRecipeTooltip("§c基础灌注")
    .build();

# 配方 2: 压缩钻石 + 8富集合金 → 8强化合金
RecipeBuilder.newBuilder("recipe_2_reinforced_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compresseddiamond>)
    .addItemInput(<mekanism:enrichedalloy> * 8)
    .addItemOutput(<mekanism:reinforcedalloy> * 8)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§c基础灌注")
    .addRecipeTooltip("§c基础灌注")
    .build();

# 配方 3: 压缩黑曜石 + 8强化合金 → 8原子合金
RecipeBuilder.newBuilder("recipe_3_atomic_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedobsidian>)
    .addItemInput(<mekanism:reinforcedalloy> * 8)
    .addItemOutput(<mekanism:atomicalloy> * 8)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§c基础灌注")
    .addRecipeTooltip("§c基础灌注")
    .build();

# 配方 4: 压缩萤石 + 4强化合金 → 4高级合金
RecipeBuilder.newBuilder("recipe_4_advanced_variation_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed:2>)  # 压缩萤石
    .addItemInput(<mekanism:reinforcedalloy> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy> * 4)      # 高级合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§e中级灌注")
    .addRecipeTooltip("§e中级灌注")
    .build();

# 配方 5: 压缩钻石 + 4高级合金 → 4混合合金
RecipeBuilder.newBuilder("recipe_5_hybrid_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compresseddiamond>)
    .addItemInput(<mekanismecoenergistics:morealloy> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:1> * 4)    # 混合合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§e中级灌注")
    .addRecipeTooltip("§e中级灌注")
    .build();

# 配方 6: 压缩青金石 + 4混合合金 → 4完美混合合金
RecipeBuilder.newBuilder("recipe_6_perfect_hybrid_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed>)      # 压缩青金石
    .addItemInput(<mekanismecoenergistics:morealloy:1> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:2> * 4)    # 完美混合合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§e中级灌注")
    .addRecipeTooltip("§e中级灌注")
    .build();

# 配方 7: 压缩祖母绿 + 4完美混合合金 → 4量子合金
RecipeBuilder.newBuilder("recipe_7_quantum_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed:1>)    # 压缩祖母绿
    .addItemInput(<mekanismecoenergistics:morealloy:2> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:3> * 4)    # 量子合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§e中级灌注")
    .addRecipeTooltip("§e中级灌注")
    .build();

# 配方 8: 压缩金 + 4量子合金 → 4光谱合金
RecipeBuilder.newBuilder("recipe_8_spectral_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed:3>)    # 压缩金
    .addItemInput(<mekanismecoenergistics:morealloy:3> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:4> * 4)    # 光谱合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§e中级灌注")
    .addRecipeTooltip("§e中级灌注")
    .build();

# 配方 9: 压缩黑曜石 + 4光谱合金 → 4质子合金
RecipeBuilder.newBuilder("recipe_9_protonic_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedobsidian>)
    .addItemInput(<mekanismecoenergistics:morealloy:4> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:5> * 4)    # 质子合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§6高级灌注")
    .addRecipeTooltip("§6高级灌注")
    .build();

# 配方 10: 压缩萤石 + 4质子合金 → 4奇异合金
RecipeBuilder.newBuilder("recipe_10_singular_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed:2>)    # 压缩萤石
    .addItemInput(<mekanismecoenergistics:morealloy:5> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:6> * 4)    # 奇异合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§6高级灌注")
    .addRecipeTooltip("§6高级灌注")
    .build();

# 配方 11: 压缩红石 + 4奇异合金 → 4衍射合金
RecipeBuilder.newBuilder("recipe_11_diffractive_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedredstone>)
    .addItemInput(<mekanismecoenergistics:morealloy:6> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:7> * 4)    # 衍射合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§6高级灌注")
    .addRecipeTooltip("§6高级灌注")
    .build();

# 配方 12: 压缩祖母绿 + 4衍射合金 → 4光子合金
RecipeBuilder.newBuilder("recipe_12_photonic_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed:1>)    # 压缩祖母绿
    .addItemInput(<mekanismecoenergistics:morealloy:7> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:8> * 4)    # 光子合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§6高级灌注")
    .addRecipeTooltip("§6高级灌注")
    .build();

# 配方 13: 压缩黑曜石 + 4光子合金 → 4中子合金
RecipeBuilder.newBuilder("recipe_13_neutron_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedobsidian>)
    .addItemInput(<mekanismecoenergistics:morealloy:8> * 4)
    .addItemOutput(<mekanismecoenergistics:morealloy:9> * 4)    # 中子合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§6高级灌注")
    .addRecipeTooltip("§6高级灌注")
    .build();

# 配方 14: 压缩水晶矩阵 + 4中子合金 → 4水晶合金
RecipeBuilder.newBuilder("recipe_14_crystal_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:compressedavaritia>)  # 压缩水晶矩阵
    .addItemInput(<mekanismecoenergistics:morealloy:9> * 4)
    .addItemOutput(<mekanismecoenergistics:alloyavaritia> * 4)  # 水晶合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§a特级灌注")
    .addRecipeTooltip("§a特级灌注")
    .build();

# 配方 15: 2压缩中子 + 1水晶合金 → 1中子合金(最终)
RecipeBuilder.newBuilder("recipe_15_neutronium_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:compressedavaritia:1> * 2)  # 压缩中子
    .addItemInput(<mekanismecoenergistics:alloyavaritia>)
    .addItemOutput(<mekanismecoenergistics:alloyavaritia:1>)          # 中子合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§a特级灌注")
    .addRecipeTooltip("§a特级灌注")
    .build();

# 配方 16: 压缩铱 + 4锂粉 → 4精炼锂粉
RecipeBuilder.newBuilder("recipe_16_refined_lithium", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:morecompressed:6>)    # 压缩铱
    .addItemInput(<ore:dustLithium> * 4)                   # 锂粉
    .addItemOutput(<mekanismecoenergistics:moredust:3> * 4)     # 精炼锂粉
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§5特殊灌注")
    .addRecipeTooltip("§5特殊灌注")
    .build();

# 配方 17: 压缩无限 + 8中子合金 → 1无限合金
RecipeBuilder.newBuilder("recipe_17_infinity_alloy", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanismecoenergistics:compressedavaritia:2>)  # 压缩无限
    .addItemInput(<mekanismecoenergistics:alloyavaritia:1> * 8)   # 中子合金
    .addItemOutput(<mekanismecoenergistics:alloyavaritia:2>)       # 无限合金
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§a特级灌注")
    .addRecipeTooltip("§a特级灌注")
    .build();

# 配方 18: 压缩红石 + 6萤石锭 → 6激活的萤石
RecipeBuilder.newBuilder("recipe_18_activated_glowstone", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedredstone>)
    .addItemInput(<mekanism:ingot:3> * 6)                        # 萤石锭
    .addItemOutput(<mekanismecoenergistics:moreingot> * 6)        # 激活的萤石锭
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§5特殊灌注")
    .addRecipeTooltip("§5特殊灌注")
    .build();

# 配方 19: 压缩红石 + 8锇锭 → 8基础控制电路
RecipeBuilder.newBuilder("recipe_19_control_circuit", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:compressedredstone>)
    .addItemInput(<mekanism:ingot:1> * 8)                        # 锇锭
    .addItemOutput(<mekanism:controlcircuit> * 8)                 # 基础控制电路
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§5特殊灌注")
    .addRecipeTooltip("§5特殊灌注")
    .build();

# 配方 20: 2生物燃料 + 1沙子 → 1泥土
RecipeBuilder.newBuilder("recipe_20_dirt", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:biofuel> * 2)
    .addItemInput(<minecraft:sand>)
    .addItemOutput(<minecraft:dirt>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§5特殊灌注")
    .addRecipeTooltip("§5特殊灌注")
    .build();

# 配方 21: 1钢粉 + 1HDPE棒 → 1钢棒
RecipeBuilder.newBuilder("recipe_21_steel_rod", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:material:96>)                # 钢粉
    .addItemInput(<mekanism:hdpe_stick>)                        # HDPE棒
    .addItemOutput(<mekanismecoenergistics:morerod>)              # 钢棒
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§5特殊灌注")
    .addRecipeTooltip("§5特殊灌注")
    .build();

#MEK锇压缩工厂速度越快消耗的锇就越少，24速度升级和24能量升级的情况下每次压缩只要3mb，1锇锭等于200mb
# 配方 22: 3锇锭 + 200强化黑曜石粉 → 200强化黑曜石锭
RecipeBuilder.newBuilder("recipe_22_refined_obsidian", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:ingot:1> * 3)                        # 锇锭
    .addItemInput(<mekanism:otherdust:5> * 200)                   # 强化黑曜石粉
    .addItemOutput(<mekanism:ingot> * 200)                        # 强化黑曜石锭
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§7强压缩灌注")
    .addRecipeTooltip("§7强压缩灌注")
    .build();

#MEK锇压缩工厂速度越快消耗的锇就越少，24速度升级和24能量升级的情况下每次压缩只要3mb，1锇锭等于200mb
# 配方 23: 3锇锭 + 200萤石粉 → 200萤石锭
RecipeBuilder.newBuilder("recipe_23_glowstone_ingot", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:ingot:1> * 3)                        # 锇锭
    .addItemInput(<minecraft:glowstone_dust> * 200)                # 萤石粉
    .addItemOutput(<mekanism:ingot:3> * 200)                      # 萤石锭
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§7强压缩灌注")
    .addRecipeTooltip("§7强压缩灌注")
    .build();

#MEK锇压缩工厂速度越快消耗的锇就越少，24速度升级和24能量升级的情况下每次压缩只要3mb，1锇锭等于200mb
# 配方 24: 3锇锭 + 200青金石 → 200压缩青金石
RecipeBuilder.newBuilder("recipe_24_compressed_lapis", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:ingot:1> * 3)                        # 锇锭
    .addItemInput(<minecraft:dye:4> * 200)                        # 青金石
    .addItemOutput(<mekanismecoenergistics:morecompressed> * 200) # 压缩青金石
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§7强压缩灌注")
    .addRecipeTooltip("§7强压缩灌注")
    .build();

#MEK锇压缩工厂速度越快消耗的锇就越少，24速度升级和24能量升级的情况下每次压缩只要3mb，1锇锭等于200mb
# 配方 25: 3锇锭 + 200绿宝石 → 200压缩祖母绿
RecipeBuilder.newBuilder("recipe_25_compressed_emerald", MACHINE_NAME, TIME_TICKS)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:ingot:1> * 3)                        # 锇锭
    .addItemInput(<minecraft:emerald> * 200)                      # 绿宝石
    .addItemOutput(<mekanismecoenergistics:morecompressed:1> * 200) # 压缩祖母绿
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMekandlongParallel(event.controller, event.activeRecipe);
    })
    .setThreadName("§7强压缩灌注")
    .addRecipeTooltip("§7强压缩灌注")
    .build();

val UPGRADE_TIME_TICKS = 4000;        # 200秒
val UPGRADE_ENERGY_PER_TICK = 800000; # 80万 FE/t

# 配方 26: 集成控制器（升级配方）
RecipeBuilder.newBuilder("recipe_26_mekandlong_factory_controller", MACHINE_NAME, UPGRADE_TIME_TICKS)
    .addEnergyPerTickInput(UPGRADE_ENERGY_PER_TICK)
    .addItemInput(<packageddraconic:marked_draconic_injector> * 10)
    .addItemInput(<contenttweaker:meng_kp1>)
    .addItemInput(<mekanism:basicblock:2> * 64)
    .addItemInput(<modularmachinery:mekandlong_controller>)
    .addItemOutput(<modularmachinery:mekandlong_factory_controller>)
    .setThreadName("§2§l升级灌注")
    .addRecipeTooltip("§2§l升级灌注")
    .build();