#priority 100
#loader crafttweaker reloadable

import novaeng.NovaEngUtils;
import novaeng.hypernet.NetNodeCache;
import novaeng.hypernet.RegistryHyperNet;
import novaeng.hypernet.DataProcessorType;
import novaeng.hypernet.ComputationCenterCache;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import crafttweaker.liquid.ILiquidStack;

MMEvents.onControllerGUIRender("computing_matrix_t1", function(event as ControllerGUIRenderEvent) {
    onGUIRender(event);
});

function onGUIRender(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val processor = NetNodeCache.getDataProcessor(ctrl);
    val type = processor.type;

    if (ctrl.ticksExisted % 20 == 0) {
        processor.readNBT();
    }

    var info as string[] = [
        utils.getText("gui.data_processor.name")
    ];

    if (ctrl.isWorking) {
        val maxProvision = processor.maxGeneration;
        val provision = minF(processor.computationalLoad, maxProvision);
        info += "§9算力：§b" + formatFLOPS(provision) + " / " + formatFLOPS(maxProvision) + "（" + utils.getText("top.hypernet.processor.load") + formatPercent(provision / maxProvision, 1.0F) + "§b）";
    }

    val overHeatPercent = processor.storedHU as float / type.overheatThreshold;
    if (overHeatPercent >= 0.85F) {
        info += utils.getText("top.hypernet.processor.heat") + processor.storedHU + " HU" + "（" + formatPercent(overHeatPercent, 1.0F) + ", §cWarning!!!）";
    } else {
        info += utils.getText("top.hypernet.processor.heat") + processor.storedHU + " HU" + "（" + formatPercent(overHeatPercent, 1.0F) + "）";
    }

    if (processor.connected) {
        info += utils.getText("top.hypernet.online");
        info += utils.getText("top.hypernet.computation_point.total") + "§b" +
            formatFLOPS(ComputationCenterCache.getComputationPointConsumption()) +
            " / " +
            formatFLOPS(ComputationCenterCache.getComputationPointGeneration());
    } else {
        info += utils.getText("top.hypernet.offline");
    }

    info += "§7HyperNet Monitor v1.0";
    info += "§9//////////////////////////////";

    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
}

function formatPercent(num1 as float, num2 as float) as string {
    return NovaEngUtils.formatFloat((num1 as float / num2 as float) * 100.0F, 2) + "%";
}

function formatFLOPS(tflops as float) as string {
    if (tflops < 1000.0F) {
        return NovaEngUtils.formatFloat(tflops, 1) + "T FloPS";
    }
    return NovaEngUtils.formatFloat(tflops / 1000.0F, 1) + "P FloPS";
}

function minF(a as float, b as float) as float {
    return a <= b ? a : b;
}

MachineModifier.setMachinePrefix("computing_matrix_t1", "§9难度: §a2.8");

MachineModifier.setMaxThreads("computing_matrix_t1", 0);

// ResourceLocation 将机器注册名转为小写；类型注册表使用原样字符串，必须匹配小写路径。
//
// heatDistribution  = 2 × 目标算力(TFLoPS)   —— oh > 0.75 时被动档位系数为 1.0
//                     1600 → 被动散热上限 1600 HU/tick → 支撑 1 级矩阵算力上限 800 TFLoPS
// overheatThreshold = 过热线，必须 > 最高一档的 hu（否则那一档永远不会点火）
RegistryHyperNet.addDataProcessorType(DataProcessorType.create("computing_matrix_t1", 1000, 1600, 300000));

// ══════════════════════════════════════════════════════════════════════════════
//  散热线程：一条线程 + 三条候选配方，互斥执行
//
//  ── 互斥是怎么来的（不是约定，是结构决定的）────────────────────────────
//  ① FactoryRecipeSearchTask.canCheck(MachineRecipe)：
//        String tn = recipe.getThreadName();
//        if (!tn.isEmpty() && (thread == null || !thread.getThreadName().equals(tn)))
//            return false;
//     线程名不同的配方互相"看不见"；线程名相同的配方进同一个候选表。
//  ② FactoryRecipeSearchTask.computeTask()：遍历候选表，返回
//     「第一条 onCheck 通过的配方」——只有一条。
//  ③ RecipeThread 的字段是单个 ActiveMachineRecipe activeRecipe（不是集合）。
//
//  ⇒ 同一条线程同一时刻只可能有一条活动配方。三条配方挂同一个线程名即可。
//
//  ── 为什么不直接用 RegistryHyperNet.addRadiatorIngredient ────────────────
//  NovaEng 把 addRadiatorIngredient 注册的配方全部塞进硬编码线程
//  "novaeng.hypernet.data_processor.radiator"，priority 固定 101+i。
//  要自定义线程名 / 优先级 / 门槛，就得自己写配方。
//
//  ── 尝试顺序由 priority 决定 ────────────────────────────────────────────
//  RecipeRegistry.REGISTRY_RECIPE_BY_MACHINE 是
//      TreeMap<Integer priority, TreeSet<MachineRecipe>>
//  getRecipesFor() = Iterables.concat(treeMap.values()) → 按 priority 升序。
//  取 111 / 112 / 113：priority 小的先被检查。
//
//  ── 数值依据（官方 MachineCoolants 表，HU per mB）────────────────────────
//      water        15 HU/mB  →  steam           1:1
//      ic2coolant   90 HU/mB  →  ic2hot_coolant  1:1
//      cryotheum   240 HU/mB  →  无产出
//  每批固定 1000 mB ⇒ hu = 15000 / 90000 / 240000
//
//  ── 三条配方共同的规格 ──────────────────────────────────────────────────
//   · tickTime = 1，setParallelized(false)
//       ActiveMachineRecipe.parallelism 初值为 1；isParallelized()==false 时
//       RecipeCraftingContext.canStartCrafting() 跳过并行计算，并行数恒为 1，
//       每次 Finish 事件恰好扣 hu，不会把 storedHU 打成负数。
//   · 门槛复用 NovaEng 原生判定 dp.heatDistributionRecipeCheck(ev, hu)
//       storedHU < hu 时本配方不点火（hu 既是散热量，也是点火门槛）。
//   · Finish 里做一次 max(0, ·) 兜底：同一 tick 内被动散热可能已经扣过 heat。
//
//  ── 已知行为 ────────────────────────────────────────────────────────────
//  tryRestartRecipe() 会「原样重启」当前配方，只有重启检查失败才清空 activeRecipe
//  并重新搜索。所以：只要当前那种流体还在、热量还够，就一直跑那一种；
//  换成别的流体（原配方因缺料而失败）时，下一 tick 就会切到新的那一种。
// ══════════════════════════════════════════════════════════════════════════════
val RADIATOR_THREAD = "§b散热";

// 只建一条核心线程；线程名必须与下面三条 setThreadName 完全一致
MachineModifier.addCoreThread("computing_matrix_t1",
    FactoryRecipeThread.createCoreThread(RADIATOR_THREAD));

// ── 111 · 极寒凛冰 ── 1000 mB × 240 = 240000 HU/
RecipeBuilder.newBuilder("computing_matrix_rad_cryotheum", "computing_matrix_t1", 1, 111, false)
    .setThreadName(RADIATOR_THREAD)
    .setParallelized(false)
    .addEnergyPerTickInput(500)
    .addFluidPerTickInput(<liquid:cryotheum> * 1000)
    .addRecipeTooltip("每 tick 消耗 1000 mB 极寒凛冰，散出 240000 HU", "需要当前热量 ≥ 240000 HU 才会点火")
    .addPostCheckHandler(function(ev as RecipeCheckEvent) {
        val dp = NetNodeCache.getDataProcessor(ev.controller);
        if (isNull(dp)) {
            ev.setFailed("§c该机器未接入 HyperNet 网络");
            return;
        }
        dp.heatDistributionRecipeCheck(ev, 240000);
    })
    .addFactoryFinishHandler(function(ev as FactoryRecipeFinishEvent) {
        val dp = NetNodeCache.getDataProcessor(ev.controller);
        if (!isNull(dp)) {
            val rest = dp.storedHU - 240000;
            dp.storedHU = rest > 0 ? rest : 0;
        }
    })
    .build();

// ── 112 · IC2 冷却液 ── 1000 mB × 90 = 90000 HU/批；产出热冷却液（可闭环）────
RecipeBuilder.newBuilder("computing_matrix_rad_coolant", "computing_matrix_t1", 1, 112, false)
    .setThreadName(RADIATOR_THREAD)
    .setParallelized(false)
    .addEnergyPerTickInput(500)
    .addFluidPerTickInput(<liquid:ic2coolant> * 1000)
    .addFluidPerTickOutput(<liquid:ic2hot_coolant> * 1000)
    .addRecipeTooltip("每 tick 消耗 1000 mB IC2 冷却液，散出 90000 HU", "产出 1000 mB 热冷却液，需要及时抽走")
    .addPostCheckHandler(function(ev as RecipeCheckEvent) {
        val dp = NetNodeCache.getDataProcessor(ev.controller);
        if (isNull(dp)) {
            ev.setFailed("§c该机器未接入 HyperNet 网络");
            return;
        }
        dp.heatDistributionRecipeCheck(ev, 90000);
    })
    .addFactoryFinishHandler(function(ev as FactoryRecipeFinishEvent) {
        val dp = NetNodeCache.getDataProcessor(ev.controller);
        if (!isNull(dp)) {
            val rest = dp.storedHU - 90000;
            dp.storedHU = rest > 0 ? rest : 0;
        }
    })
    .build();

// ── 113 · 水 ── 1000 mB × 15 = 15000 HU/批；产出蒸汽（可接蒸汽涡轮）──────────
RecipeBuilder.newBuilder("computing_matrix_rad_water", "computing_matrix_t1", 1, 113, false)
    .setThreadName(RADIATOR_THREAD)
    .setParallelized(false)
    .addEnergyPerTickInput(500)
    .addFluidPerTickInput(<liquid:water> * 1000)
    .addFluidPerTickOutput(<liquid:steam> * 1000)
    .addRecipeTooltip("每 tick 消耗 1000 mB 水，散出 15000 HU", "产出 1000 mB 蒸汽，需要及时抽走")
    .addPostCheckHandler(function(ev as RecipeCheckEvent) {
        val dp = NetNodeCache.getDataProcessor(ev.controller);
        if (isNull(dp)) {
            ev.setFailed("§c该机器未接入 HyperNet 网络");
            return;
        }
        dp.heatDistributionRecipeCheck(ev, 15000);
    })
    .addFactoryFinishHandler(function(ev as FactoryRecipeFinishEvent) {
        val dp = NetNodeCache.getDataProcessor(ev.controller);
        if (!isNull(dp)) {
            val rest = dp.storedHU - 15000;
            dp.storedHU = rest > 0 ? rest : 0;
        }
    })
    .build();
