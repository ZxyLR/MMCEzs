#loader crafttweaker reloadable

// ---------- CraftTweaker 基础类型 ----------
import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.item.WeightedItemStack;
import crafttweaker.item.IWeightedIngredient;
import crafttweaker.data.IData;
import crafttweaker.world.IWorld;
import crafttweaker.world.IBlockPos;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;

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
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;

// ---------- EMC Adapter（关键：让适配器支持 preCheck）----------
import mods.emcadapter.RecipeAdapter;

// ---------- 其他模组 ----------
import novaeng.hypernet.HyperNetHelper;

val MACHINE = "SKDYMK2";
var counter = 0;

// ============================================================================
// 并行常量
// ============================================================================


// 接入 HyperNet 网络
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

// 线程设置
MachineModifier.setMaxThreads(MACHINE, 8);

// 并行安装线程




// ============================================================================
// 并行升级配方
// ============================================================================
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("SKDYMK2", "vxp_skdymk2", "SKDYMK2parallelUpgrades", 512, 1, 4097, "数控锻压机床_MK2");


// ============================================================================
// 控制器 GUI：显示并行升级进度
// ============================================================================
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§7╔══════ §3数 控 锻 压 机 床 MK2 §7══════╗";
    info += "§7═══════════════════════";
    info += "§7═══════════════════════";
    if (ctrl.isWorking) {
        info += "§7工作状态:§b工作中";
    } else {
        info += "§7工作状态:§c空闲中";
    }
    info += "§7═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "SKDYMK2"), event.controller, true);
});

/* 
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b压缩"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b金属成型"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b合金熔炼"));
*/
// ============================================================================
// 数控锻压机床 MK2 —— 适配器配方
// 使用 RecipeAdapter（emcadapter 包）以便挂载 preCheck
// ============================================================================

// ============================================================
// IC2 电动压缩机
// ============================================================

// §9数控锻压机床MK2型集成控制器
// [已迁移] 数控锻压机床 MKII 集成控制器配方已迁至 高新科研场.zs（Research_GXKY + 48.0 算力）


RecipeAdapter.create(MACHINE, "ic2:te_compressor")
    // 创建适配器：把 ic2:te_compressor（IC2 电动压缩机）的配方接管到 MACHINE（SKDYMK2）上运行

    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.05, 1, false).build())
    // 修改器1：加工时间 × 0.05（缩短到原来的 5%，即 20 倍速）
    //   "modularmachinery:duration" = 目标属性为时间
    //   "input"                     = 作用于输入侧
    //   0.05                        = 乘数
    //   1                           = 优先级
    //   false                       = 非必要条件

    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy", "input", 11000, 1, false).build())
    // 修改器2：能量消耗 × 11000（能耗变为原来的 11000 倍）
    //   "modularmachinery:energy"   = 目标属性为能量
    //   "input"                     = 作用于输入侧
    //   11000                       = 乘数
    //   1                           = 优先级
    //   false                       = 非必要条件

//.setThreadName("§b压缩")
    // 指定该配方运行在名为"§b压缩"（浅蓝色"压缩"）的线程上
    // 该线程必须在机器脚本中通过 addCoreThread 注册过

    //.addRecipeTooltip("§b➡️压缩")
    // 在 JEI 中显示的配方提示文字：浅蓝色箭头 + "压缩"

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        // 注册配方启动前检查回调

        verxParallel.sync(event.controller, event.activeRecipe, "SKDYMK2");
        // 调用自定义函数：
        //   event.controller    = 当前机器控制器
        //   event.activeRecipe  = 当前活动配方
        // 函数内部会读取并行安装次数，并设置 recipe.maxParallelism
    })
    // 挂并行同步：该配方享受并行

    //.setMaxThreads(1)
    // 该配方最多占用 1 条线程（并行靠 maxParallelism 实现，不靠多线程）

    .build();
    // 完成适配器构建并注册



// ============================================================
// IC2 金属成型机（旧 ID）
// ============================================================
RecipeAdapter.create(MACHINE, "ic2:metal_former")
    // 创建适配器：接管 ic2:metal_former（IC2 旧版本的金属成型机）
    // 不同 IC2 版本注册名不同，这里兼容旧 ID

    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.05, 1, false).build())
    // 加工时间 × 0.05（20 倍速）

    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy", "input", 11000, 1, false).build())
    // 能量消耗 × 11000

    //.setThreadName("§b金属成型")
    // 绑定到"§b金属成型"线程

    //.addRecipeTooltip("§b➡️金属成型")
    // JEI 提示：浅蓝色箭头 + "金属成型"

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "SKDYMK2");
    })
    // 挂并行同步

    //.setMaxThreads(1)
    // 最多 1 条线程

    .build();

// ============================================================
// IC2 金属成型机（新 ID）
// ============================================================
RecipeAdapter.create(MACHINE, "ic2:te_metal_former")
    // 创建适配器：接管 ic2:te_metal_former（IC2 新版本的金属成型机）
    // 与上一条功能相同，只是源机器注册名不同
    // ⚠️ 如果新旧 ID 在整合包里同时存在，会造成重复接管，需删掉一条

    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.05, 1, false).build())
    // 加工时间 × 0.05

    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy", "input", 11000, 1, false).build())
    // 能量消耗 × 11000

    //.setThreadName("§b金属成型")
    // 与上一条共用同一个线程名"§b金属成型"
    // 两者功能相同，共用线程可避免重复注册

    //.addRecipeTooltip("§b➡️金属成型")
    // JEI 提示

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "SKDYMK2");
    })
    // 挂并行同步

    //.setMaxThreads(1)
    // 最多 1 条线程

    .build();

// ============================================================
// EnderIO 合金熔炉
// ============================================================
RecipeAdapter.create(MACHINE, "enderio:alloy_smelter")
    // 创建适配器：接管 enderio:alloy_smelter（EnderIO 合金熔炉）

    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.05, 1, false).build())
    // 加工时间 × 0.05

    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy", "input", 11000, 1, false).build())
    // 能量消耗 × 11000

    //.setThreadName("§b合金熔炼")
    // 绑定到"§b合金熔炼"线程

    //.addRecipeTooltip("§b➡️合金熔炼")
    // JEI 提示：浅蓝色箭头 + "合金熔炼"

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "SKDYMK2");
    })
    // 挂并行同步

    //.setMaxThreads(1)
    // 最多 1 条线程

    .build();
