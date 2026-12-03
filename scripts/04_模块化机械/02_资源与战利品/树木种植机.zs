#loader crafttweaker reloadable

import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;

import mods.modularmachinery.Sync;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineStructureUpdateEvent;

import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;

import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.data.IData;
import crafttweaker.liquid.ILiquidStack;

// ===================== 并行系统 =====================
// 并行系统：模块并行（检测并行仓档位）+ 特殊并行安装（10 个 512 控制器 → +512，限 1 次），总上限 1024
static TREE_MAX_PARALLEL as int = 1024;
static TREE_INSTALL_PARALLEL as int = 512;

MachineModifier.setMaxParallelism("xiangjiao_zhongzhi", 1024);
MachineModifier.setMaxThreads("xiangjiao_zhongzhi", 16);

// ---------- 核心线程：每个配方一条 ----------
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("蓝色史莱姆"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("紫色史莱姆"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("熔岩史莱姆"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("金合欢"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("深色橡木"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("云杉"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("白桦"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("丛林"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("橡木"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("粘性树脂"));
MachineModifier.addCoreThread("xiangjiao_zhongzhi", FactoryRecipeThread.createCoreThread("特殊并行安装线程"));

// ---------- 结构扫描：统计玩家放置的并行控制器 ----------
MMEvents.onStructureUpdate("xiangjiao_zhongzhi", function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();

    map["pc0"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller>);       // 4
    map["pc1"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:1>);     // 16
    map["pc2"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:2>);     // 64
    map["pc3"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:3>);     // 256
    map["pc4"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:4>);     // 512

    // 初始化并行安装次数
    if (isNull(map["treeBonusParallel"])) {
        map["treeBonusParallel"] = 0;
    }

    c.customData = dat;
});

// ---------- 并行计算：模块并行 + 安装并行 ----------
function calcTreeParallel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();

    val pc0 = (isNull(map["pc0"]) ? 0 : map["pc0"]) as int;
    val pc1 = (isNull(map["pc1"]) ? 0 : map["pc1"]) as int;
    val pc2 = (isNull(map["pc2"]) ? 0 : map["pc2"]) as int;
    val pc3 = (isNull(map["pc3"]) ? 0 : map["pc3"]) as int;
    val pc4 = (isNull(map["pc4"]) ? 0 : map["pc4"]) as int;
    val bonus = (isNull(map["treeBonusParallel"]) ? 0 : map["treeBonusParallel"]) as int;

    // 模块并行 = 结构中并行控制器并行值之和（4→4、16→16、64→64、256→256、512→512）
    var moduleParallel = pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512;
    var parallel = moduleParallel + bonus * TREE_INSTALL_PARALLEL;
    if (parallel < 1) {
        parallel = 1;
    }
    if (parallel > TREE_MAX_PARALLEL) {
        parallel = TREE_MAX_PARALLEL;
    }
    return parallel;
}

function syncTreeParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    verxParallel.syncCustom(ctrl, recipe, calcTreeParallel(ctrl));
}

// ---------- 控制器 UI：仅工厂（集成）控制器绘制 ----------
MMEvents.onControllerGUIRender("xiangjiao_zhongzhi", function(e as ControllerGUIRenderEvent) {
    // 普通控制器只有 1 条线程；工厂控制器会带 11 条核心线程
    if (e.controller.recipeThreadList.length <= 1) {
        return;
    }

    val d = D(e.controller.customData);
    val pc0 = d.getInt("pc0", 0);
    val pc1 = d.getInt("pc1", 0);
    val pc2 = d.getInt("pc2", 0);
    val pc3 = d.getInt("pc3", 0);
    val pc4 = d.getInt("pc4", 0);
    val bonus = d.getInt("treeBonusParallel", 0);

    var moduleParallel = pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512;
    var parallel = moduleParallel + bonus * TREE_INSTALL_PARALLEL;
    if (parallel < 1) {
        parallel = 1;
    }
    if (parallel > TREE_MAX_PARALLEL) {
        parallel = TREE_MAX_PARALLEL;
    }

    var info as string[] = [
        "§8╔══════ §2模 块 化 树 木 种 植 机 §8══════╗",
        "§7═══════════════════════",
        "§e ⋙ 模块并行⇛ §f" + moduleParallel,
        "§e ⋙ 特殊并行安装⇛ §f" + bonus + "§7/1（每次 +512）",
        "§7═══════════════════════",
        "§b ⋙ 当前最大并行⇛ §a" + parallel + "§7/§a" + TREE_MAX_PARALLEL,
        "§2 ⋙ 核心线程⇛ §a10 条配方线程 §7+ §d特殊并行安装线程",
        "§7 ⋙ 工作状态⇛ " + (e.controller.isWorking ? "§b工作中" : "§c空闲中")
    ];
    e.extraInfo = verxLib.appendDiagAndTorchHud(info, e.controller, true);
});

// ---------- 特殊并行安装配方：10 个 512 控制器 → +512 并行，限 1 次 ----------
RecipeBuilder.newBuilder("tree_parallel_upgrade", "xiangjiao_zhongzhi", 1)
    .setParallelized(false)
    .addItemInput(<modularmachinery:blockparallelcontroller:4> * 10)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        val bonus = (isNull(map["treeBonusParallel"]) ? 0 : map["treeBonusParallel"]) as int;
        if (bonus >= 1) {
            event.setFailed("§c特殊并行安装只能进行 1 次！");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map  = data.asMap();
        var bonus = (isNull(map["treeBonusParallel"]) ? 0 : map["treeBonusParallel"]) as int;
        map["treeBonusParallel"] = bonus + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .setThreadName("特殊并行安装线程")
    .addRecipeTooltip("§e+512 并行，限 1 次")
    .addRecipeTooltip("§7⇛ §d特殊并行安装线程")
    .build();

// ===================== 树木种植配方 =====================
function planting(input as IItemStack, output as IItemStack, thread as string) {
    RecipeBuilder.newBuilder(output.name ~ "grow", "xiangjiao_zhongzhi", 400)
        .addFluidInput(<liquid:water> * 100)
        .addInputs(input).setChance(0)
        .addOutputs(output * 8)
        .setThreadName(thread)
        .addRecipeTooltip("§7⇛ §a" + thread)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            syncTreeParallel(event.controller, event.activeRecipe);
        })
        .build();
}

planting(<tconstruct:slime_sapling:0>, <tconstruct:slime_congealed:1>, "蓝色史莱姆"); //蓝色凝固史莱姆块
planting(<tconstruct:slime_sapling:1>, <tconstruct:slime_congealed:2>, "紫色史莱姆"); //紫色凝固史莱姆块
planting(<tconstruct:slime_sapling:2>, <tconstruct:slime_congealed:4>, "熔岩史莱姆"); //凝固熔岩史莱姆块
planting(<minecraft:sapling:4>, <minecraft:log2:0>, "金合欢"); //金合欢木
planting(<minecraft:sapling:5>, <minecraft:log2:1>, "深色橡木"); //深色橡木
planting(<minecraft:sapling:1>, <minecraft:log:1>, "云杉"); //云杉木
planting(<minecraft:sapling:2>, <minecraft:log:2>, "白桦"); //白桦木
planting(<minecraft:sapling:3>, <minecraft:log:3>, "丛林"); //丛林木
planting(<minecraft:sapling:0>, <minecraft:log:0>, "橡木"); //橡木
planting(<ic2:sapling>, <ic2:misc_resource:4>, "粘性树脂"); //粘性树脂
