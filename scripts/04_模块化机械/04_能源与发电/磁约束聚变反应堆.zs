#priority 50
#loader crafttweaker

// ============================================================================
// 《科技之境 - VerX》磁约束聚变反应堆（lx_jbfyd）—— 集百家之所长旗舰脚本
// 放置路径：.minecraft/scripts/04_模块化机械/04_能源与发电/磁约束聚变反应堆.zs
// 配套结构：config/modularmachinery/machinery/02_资源与能源/磁约束聚变反应堆.json
// ============================================================================

import crafttweaker.data.IData;
import crafttweaker.liquid.ILiquidStack;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineStructureFormedEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;

// ============================================================================
// 一、数据驱动核心参数区（数值平衡只需改这里）
// ============================================================================
zenClass TokamakConfig {
    static MACHINE as string = "lx_jbfyd";

    // 六大核心线程名
    static T_IGNITE   as string = "§b§l① 激光脉冲点火";
    static T_FUEL     as string = "§3§l② 氘氚燃料注入";
    static T_COOL     as string = "§9§l③ 三模热力学冷却";
    static T_MAGNET   as string = "§d§l④ 磁约束场维持";
    static T_POWER    as string = "§e§l⑤ 聚变主发电腔";
    static T_OVERLOAD as string = "§5§l⑥ 过载聚变锻造";

    // 温度单位：万°C（避免 int 溢出，10000 = 1亿°C，100000 = 10亿°C）
    static TEMP_AMBIENT   as int = 0;       // 常温
    static TEMP_IGNITION  as int = 10000;   // 1.0 亿°C：最低点火发电温度
    static TEMP_OPTIMAL   as int = 50000;   // 5.0 亿°C：满效与过载锻造门槛
    static TEMP_DANGER    as int = 80000;   // 8.0 亿°C：过热警戒线（开始侵蚀磁约束）
    static TEMP_QUENCH    as int = 100000;  // 10.0 亿°C：触发安全淬火急停

    // 燃料缓存（单位：点，上限 1,000,000）
    static FUEL_MAX       as int = 1000000;
    static FUEL_PER_CYCLE as int = 2000;    // 主发电每周期消耗燃料点
    static OVERLOAD_FUEL_PER_CYCLE as int = 25000;
    static POWER_RECIPE as string = "lx1111_main_power";
    static OVERLOAD_RECIPE as string = "lx1111_overload_forging";

    // 磁约束稳定度（0 ~ 1000，显示为 0.0% ~ 100.0%）
    static MAG_MAX        as int = 1000;
    static MAG_MIN_RUN    as int = 200;     // 低于 20.0% 强制停机防失控
    static MAG_OVERLOAD   as int = 800;     // 过载锻造最低要求 80.0%

    // 基础主发电（RF/t）：满温+满约束+超导过冷最高可达 40M * 3.0 * 1.5 * 1.35 = 243M RF/t
    static BASE_RF_TICK   as long = 40000000L;
    static POWER_DURATION as int  = 20;     // 主发电单周期 1 秒
}

// ============================================================================
// 二、机器线程初始化与开发包 A 仓室坐标缓存挂载
// ============================================================================
MachineModifier.setMaxThreads(TokamakConfig.MACHINE, 0);
MachineModifier.setInternalParallelism(TokamakConfig.MACHINE, 1);
MachineModifier.setMaxParallelism(TokamakConfig.MACHINE, 1);

MachineModifier.addCoreThread(TokamakConfig.MACHINE, FactoryRecipeThread.createCoreThread(TokamakConfig.T_IGNITE));
MachineModifier.addCoreThread(TokamakConfig.MACHINE, FactoryRecipeThread.createCoreThread(TokamakConfig.T_FUEL));
MachineModifier.addCoreThread(TokamakConfig.MACHINE, FactoryRecipeThread.createCoreThread(TokamakConfig.T_COOL));
MachineModifier.addCoreThread(TokamakConfig.MACHINE, FactoryRecipeThread.createCoreThread(TokamakConfig.T_MAGNET));
MachineModifier.addCoreThread(TokamakConfig.MACHINE, FactoryRecipeThread.createCoreThread(TokamakConfig.T_POWER));
MachineModifier.addCoreThread(TokamakConfig.MACHINE, FactoryRecipeThread.createCoreThread(TokamakConfig.T_OVERLOAD));

// 结构成型时自动缓存全部输入/输出/流体/能源仓坐标（复用开发包 A）
MMEvents.onStructureFormed(TokamakConfig.MACHINE, function(event as MachineStructureFormedEvent) {
    verxBusCache.cacheFromFormedEvent(event);
});

// ============================================================================
// 三、customData 状态安全读写与物理计算函数
// ============================================================================
function tkReadInt(ctrl as IMachineController, key as string, defVal as int) as int {
    val raw = ctrl.customData.asMap()[key];
    return isNull(raw) ? defVal : raw.asInt();
}

function tkWriteInt(ctrl as IMachineController, key as string, value as int) as void {
    val data = ctrl.customData;
    data.asMap()[key] = (value as IData);
    ctrl.customData = data;
}

function tkClamp(v as int, lo as int, hi as int) as int {
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
}

function tkAddTemp(ctrl as IMachineController, delta as int) as int {
    val cur = tkReadInt(ctrl, "tk_temp", TokamakConfig.TEMP_AMBIENT);
    val next = tkClamp(cur + delta, TokamakConfig.TEMP_AMBIENT, TokamakConfig.TEMP_QUENCH);
    tkWriteInt(ctrl, "tk_temp", next);
    return next;
}

function tkAddFuel(ctrl as IMachineController, delta as int) as int {
    val cur = tkReadInt(ctrl, "tk_fuel", 0);
    val next = tkClamp(cur + delta, 0, TokamakConfig.FUEL_MAX);
    tkWriteInt(ctrl, "tk_fuel", next);
    return next;
}

function tkAddMag(ctrl as IMachineController, delta as int) as int {
    val cur = tkReadInt(ctrl, "tk_mag", 500);
    val next = tkClamp(cur + delta, 0, TokamakConfig.MAG_MAX);
    tkWriteInt(ctrl, "tk_mag", next);
    return next;
}

// 发电和锻造共用燃料池；并发时为另一条活动配方保留完整周期用量。
function tkHasCycleFuel(ctrl as IMachineController, cost as int, otherRecipe as string, otherCost as int) as bool {
    val fuel = (ctrl as TileMultiblockMachineController).getCustomDataTag().getInteger("tk_fuel");
    if (fuel < cost) {
        return false;
    }
    if (fuel >= cost + otherCost) {
        return true;
    }
    val otherId = "modularmachinery:" + otherRecipe;
    for active in ctrl.activeRecipeList {
        if (!isNull(active) && active.registryName == otherId) {
            return false;
        }
    }
    return true;
}

// 计算当前综合发电倍率：温度乘区(1.0~3.0) × 磁约束效率(0.5~1.5) × 超导过冷(1.0或1.35)
function tkCalcPowerMultiplier(ctrl as IMachineController) as float {
    val temp = tkReadInt(ctrl, "tk_temp", 0);
    val mag = tkReadInt(ctrl, "tk_mag", 500);
    val cryoTicks = tkReadInt(ctrl, "tk_cryo_buff", 0);

    var tempMul as float = 1.0f;
    if (temp >= TokamakConfig.TEMP_IGNITION) {
        val ratio = ((temp - TokamakConfig.TEMP_IGNITION) as float) / ((TokamakConfig.TEMP_OPTIMAL - TokamakConfig.TEMP_IGNITION) as float);
        tempMul = 1.0f + (ratio > 1.0f ? 2.0f : ratio * 2.0f);
    }
    val magMul as float = 0.5f + ((mag as float) / (TokamakConfig.MAG_MAX as float));
    val cryoMul as float = cryoTicks > 0 ? 1.35f : 1.0f;
    return tempMul * magMul * cryoMul;
}

function tkFormatRF(rf as long) as string {
    if (rf >= 1000000000L) {
        val g100 = (rf / 10000000L) as int;
        return "" + (g100 / 100) + "." + ((g100 % 100) < 10 ? "0" : "") + (g100 % 100) + " G RF/t";
    }
    if (rf >= 1000000L) {
        val m10 = (rf / 100000L) as int;
        return "" + (m10 / 10) + "." + (m10 % 10) + " M RF/t";
    }
    return "" + rf + " RF/t";
}

function tkFormatTemp(tempWan as int) as string {
    if (tempWan >= 10000) {
        val yi10 = tempWan / 1000;
        return "" + (yi10 / 10) + "." + (yi10 % 10) + " 亿°C";
    }
    return "" + tempWan + " 万°C";
}

// ============================================================================
// 四、全局热力学与安全淬火心跳（每秒执行 1 次，极低 TPS 开销）
// ============================================================================
MMEvents.onMachinePostTick(TokamakConfig.MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote || ctrl.ticksExisted % 20 != 0) {
        return;
    }

    var temp = tkReadInt(ctrl, "tk_temp", 0);
    var mag = tkReadInt(ctrl, "tk_mag", 500);
    var cryoTicks = tkReadInt(ctrl, "tk_cryo_buff", 0);

    if (cryoTicks > 0) {
        tkWriteInt(ctrl, "tk_cryo_buff", cryoTicks > 20 ? cryoTicks - 20 : 0);
    }

    if (temp > 0) {
        val passiveCool = ctrl.isWorking ? 150 : 600;
        temp = tkAddTemp(ctrl, -passiveCool);
    }

    if (temp >= TokamakConfig.TEMP_DANGER) {
        mag = tkAddMag(ctrl, -35);
    }

    if (temp >= TokamakConfig.TEMP_QUENCH || (temp >= TokamakConfig.TEMP_IGNITION && mag < TokamakConfig.MAG_MIN_RUN)) {
        tkWriteInt(ctrl, "tk_temp", 4000);
        tkWriteInt(ctrl, "tk_mag", tkClamp(mag + 150, 0, TokamakConfig.MAG_MAX));
        tkWriteInt(ctrl, "tk_streak", 0);
        tkWriteInt(ctrl, "tk_quench_alert", 10);
    } else {
        val alert = tkReadInt(ctrl, "tk_quench_alert", 0);
        if (alert > 0) {
            tkWriteInt(ctrl, "tk_quench_alert", alert - 1);
        }
    }
});

// ============================================================================
// 五、定制科幻遥测 HUD（深度融合开发包 A 原生诊断与进度条）
// ============================================================================
MMEvents.onControllerGUIRender(TokamakConfig.MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val temp = tkReadInt(ctrl, "tk_temp", 0);
    val fuel = tkReadInt(ctrl, "tk_fuel", 0);
    val mag  = tkReadInt(ctrl, "tk_mag", 500);
    val cryo = tkReadInt(ctrl, "tk_cryo_buff", 0);
    val streak = tkReadInt(ctrl, "tk_streak", 0);
    val quench = tkReadInt(ctrl, "tk_quench_alert", 0);

    val tempPct = tkClamp(temp * 100 / TokamakConfig.TEMP_QUENCH, 0, 100);
    val magPct  = tkClamp(mag * 100 / TokamakConfig.MAG_MAX, 0, 100);
    val fuelPct = tkClamp(fuel * 100 / TokamakConfig.FUEL_MAX, 0, 100);

    var tempColor = "§b";
    if (temp >= TokamakConfig.TEMP_DANGER) tempColor = "§c§l";
    else if (temp >= TokamakConfig.TEMP_OPTIMAL) tempColor = "§6";
    else if (temp >= TokamakConfig.TEMP_IGNITION) tempColor = "§a";

    val mult = tkCalcPowerMultiplier(ctrl);
    val estRF = ((TokamakConfig.BASE_RF_TICK as double) * (mult as double)) as long;

    var info as string[] = [
        "§8╔════ §b§l磁约束聚变反应堆 §3[TOKAMAK] §8════╗",
        "§7 ▸ 诊断状态: " + verxLib.diagnoseStatusLine(ctrl, true),
        "§7 ▸ 等离子温: " + tempColor + tkFormatTemp(temp) + " " + verxLib.makeProgressBar(tempPct, 10),
        "§7 ▸ 磁约束场: §d" + (mag / 10) + "." + (mag % 10) + "% " + verxLib.makeProgressBar(magPct, 10),
        "§7 ▸ 燃料缓存: §3" + fuel + " §8/ §7" + TokamakConfig.FUEL_MAX + " " + verxLib.makeProgressBar(fuelPct, 8),
        "§7 ▸ 实时功率: §e" + (temp >= TokamakConfig.TEMP_IGNITION ? tkFormatRF(estRF) : "§8未点火 (需 ≥1.0亿°C)") + (cryo > 0 ? " §b[超导×1.35]" : ""),
        "§7 ▸ 过载连击: §5" + streak + " 层 §8(≥5.0亿°C & 约束≥80% 解锁锻造)"
    ];
    if (quench > 0) {
        info += "§c ⚠ [安全淬火已触发] 堆芯已自动泄压熄火，请检查冷却与磁约束！";
    }
    info += "§8╚══════════════════════════════════╝";
    event.extraInfo = info;
});

// ============================================================================
// 六、核心线程 1：激光脉冲点火（未达到 1.5 亿°C 时运行）
// ============================================================================
RecipeBuilder.newBuilder("lx1111_laser_ignite", TokamakConfig.MACHINE, 100, 10, false)
    .setThreadName(TokamakConfig.T_IGNITE)
    .setMaxThreads(1)
    .setParallelized(false)
    .addEnergyPerTickInput(20000000)
    .addRecipeTooltip("§b【激光脉冲点火】")
    .addRecipeTooltip("§7单次脉冲提升等离子体温度 §a+1.2 亿°C§7，快速突破 1.0 亿°C 聚变门槛")
    .addRecipeTooltip("§7温度达到 §e1.5 亿°C §7以上时自动待机，不再耗电")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val temp = tkReadInt(event.controller, "tk_temp", 0);
        if (temp >= 15000) {
            event.setFailed("反应堆已处于高温点火状态");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        tkAddTemp(event.controller, 12000);
    })
    .build();

// ============================================================================
// 七、核心线程 2：三档氘氚/锂/星核燃料注入（数据驱动封装）
// ============================================================================
function registerFuelInjection(
    id as string,
    fluidA as ILiquidStack,
    fluidB as ILiquidStack,
    fuelGain as int,
    tempBoost as int,
    desc as string
) as void {
    var rb = RecipeBuilder.newBuilder("lx1111_fuel_" + id, TokamakConfig.MACHINE, 20, 5, false)
        .setThreadName(TokamakConfig.T_FUEL)
        .setMaxThreads(1)
        .setParallelized(false)
        .addFluidInput(fluidA)
        .addRecipeTooltip("§3【燃料注入】" + desc)
        .addRecipeTooltip("§7增加燃料缓存 §a+" + fuelGain + " §7| 注入预热 §6+" + tkFormatTemp(tempBoost));
    if (!isNull(fluidB)) {
        rb = rb.addFluidInput(fluidB);
    }
    rb.addPreCheckHandler(function(event as RecipeCheckEvent) {
        val fuel = tkReadInt(event.controller, "tk_fuel", 0);
        if (fuel + fuelGain > TokamakConfig.FUEL_MAX) {
            event.setFailed("内部燃料缓存已满");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        tkAddFuel(event.controller, fuelGain);
        if (tempBoost > 0) {
            tkAddTemp(event.controller, tempBoost);
        }
    })
    .build();
}

registerFuelInjection("dt", <liquid:liquiddeuterium> * 1000, <liquid:liquidtritium> * 1000, 12000, 800, "标准氘-氚聚变混合燃料");
registerFuelInjection("lithium_dt", <liquid:liquiddeuterium> * 1000, <liquid:liquidlithium> * 1000, 28000, 2200, "氘-锂中子增殖强化燃料");
registerFuelInjection("stellar_plasma", <liquid:stellar_core_plasma_liquid> * 500, null, 12000, 5000, "恒星核心等离子体高能直注");

// ============================================================================
// 八、核心线程 3：三模热力学冷却（水冷产蒸汽 / IC2 热循环 / 凛冰超导过冷）
// ============================================================================
RecipeBuilder.newBuilder("lx1111_cool_water", TokamakConfig.MACHINE, 20, 3, false)
    .setThreadName(TokamakConfig.T_COOL)
    .setMaxThreads(1)
    .setParallelized(false)
    .addFluidPerTickInput(<liquid:water> * 50000)
    .addFluidPerTickOutput(<liquid:steam> * 100000)
    .addRecipeTooltip("§9【水冷回热模式】")
    .addRecipeTooltip("§7温度 ≥ 5.2 亿°C 启动，每周期降温 §b-1,500 万°C")
    .addRecipeTooltip("§7每 tick 消耗 50,000 mB 水，产出 100,000 mB 普通蒸汽，匹配一台低压缸")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (tkReadInt(event.controller, "tk_temp", 0) < 52000) {
            event.setFailed("堆芯温度低于 5.2 亿°C，无需水冷");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        tkAddTemp(event.controller, -1500);
    })
    .build();

RecipeBuilder.newBuilder("lx1111_cool_ic2", TokamakConfig.MACHINE, 20, 4, false)
    .setThreadName(TokamakConfig.T_COOL)
    .setMaxThreads(1)
    .setParallelized(false)
    .addFluidInput(<liquid:ic2coolant> * 2000)
    .addFluidOutput(<liquid:ic2hot_coolant> * 2000)
    .addRecipeTooltip("§9【IC2 工业液冷模式】")
    .addRecipeTooltip("§7温度 ≥ 5.8 亿°C 启动，每周期降温 §b-4,000 万°C §7并回收热冷却液")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (tkReadInt(event.controller, "tk_temp", 0) < 58000) {
            event.setFailed("堆芯温度低于 5.8 亿°C，无需工业液冷");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        tkAddTemp(event.controller, -4000);
    })
    .build();

RecipeBuilder.newBuilder("lx1111_cool_cryo", TokamakConfig.MACHINE, 20, 6, false)
    .setThreadName(TokamakConfig.T_COOL)
    .setMaxThreads(1)
    .setParallelized(false)
    .addFluidInput(<liquid:cryotheum> * 1000)
    .addRecipeTooltip("§b【凛冰超导急冷模式】")
    .addRecipeTooltip("§7≥ 6.5 亿°C 触发强力急冷 §b-9,000 万°C§7；≥ 2.0 亿°C 定期温和冷却 §b-1,500 万°C §7并续满 10 秒 §e×1.35 超导增益 §7与磁约束 §d+2.5%")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val temp = tkReadInt(event.controller, "tk_temp", 0);
        val cryo = tkReadInt(event.controller, "tk_cryo_buff", 0);
        if (temp < 20000) {
            event.setFailed("堆芯温度低于 2.0 亿°C，无需超导冷却");
            return;
        }
        if (temp < 65000 && cryo > 40) {
            event.setFailed("超导过冷已激活且堆芯无需急冷");
            return;
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val curTemp = tkReadInt(ctrl, "tk_temp", 0);
        val drop = curTemp >= 65000 ? -9000 : -1500;
        tkAddTemp(ctrl, drop);
        tkAddMag(ctrl, 25);
        tkWriteInt(ctrl, "tk_cryo_buff", 200);
    })
    .build();

// ============================================================================
// 九、核心线程 4：磁约束场维护（稳定超导 D 型线圈，解锁 1.5x 约束效率）
// ============================================================================
RecipeBuilder.newBuilder("lx1111_magnet_stabilize", TokamakConfig.MACHINE, 40, 5, false)
    .setThreadName(TokamakConfig.T_MAGNET)
    .setMaxThreads(1)
    .setParallelized(false)
    .addEnergyPerTickInput(2000000)
    .addItemInput(<mekanism:atomicalloy> * 1).setChance(0.25)
    .addRecipeTooltip("§d【磁约束场维护】")
    .addRecipeTooltip("§7向 8 组 D 型超导线圈注入校准电流，恢复磁约束稳定度 §d+12.0%§7（25% 概率消耗原子合金）")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (tkReadInt(event.controller, "tk_mag", 500) >= TokamakConfig.MAG_MAX) {
            event.setFailed("磁约束场已达 100% 满稳定度");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        tkAddMag(event.controller, 120);
    })
    .build();

// ============================================================================
// 十、核心线程 5：聚变主发电腔（动态倍率缩放 + 过热蒸汽/钋靶丸副产）
// ============================================================================
RecipeBuilder.newBuilder(TokamakConfig.POWER_RECIPE, TokamakConfig.MACHINE, TokamakConfig.POWER_DURATION, 10, false)
    .setThreadName(TokamakConfig.T_POWER)
    .setMaxThreads(1)
    .setParallelized(false)
    .addFluidPerTickOutput(<liquid:verx_fusion_steam> * 50000)
    .addEnergyPerTickOutput(TokamakConfig.BASE_RF_TICK)
    .addItemOutput(<mekanism:poloniumpellet> * 1).setChance(0.08)
    .addRecipeTooltip("§e【聚变主发电腔】")
    .addRecipeTooltip("§7点火门槛：§a≥ 1.0 亿°C §7| 满效门槛：§6≥ 5.0 亿°C §7| 磁约束：§d≥ 20%")
    .addRecipeTooltip("§7基础输出 §e40M RF/t§7，随温度(×3)、磁约束(×1.5)、凛冰超导(×1.35) 最高动态攀升至 §b243M RF/t")
    .addRecipeTooltip("§7每 tick 产出 §b50,000 mB §7聚变过热蒸汽，匹配一台高压缸")
    .addRecipeTooltip("§7每个完成的 tick 消耗燃料 100 点；完整周期升温 +1,200 万°C、磁约束 -0.5%")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        val temp = tkReadInt(ctrl, "tk_temp", 0);
        val mag  = tkReadInt(ctrl, "tk_mag", 500);
        if (temp < TokamakConfig.TEMP_IGNITION) {
            event.setFailed("等离子体未达 1.0 亿°C 点火门槛");
            return;
        }
        if (!tkHasCycleFuel(ctrl, TokamakConfig.FUEL_PER_CYCLE, TokamakConfig.OVERLOAD_RECIPE, TokamakConfig.OVERLOAD_FUEL_PER_CYCLE)) {
            event.setFailed("内部燃料不足（含并行锻造预留）");
            return;
        }
        if (mag < TokamakConfig.MAG_MIN_RUN) {
            event.setFailed("磁约束低于 20%，已锁定防失控");
            return;
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        val mult = tkCalcPowerMultiplier(event.controller);
        event.factoryRecipeThread.addModifier(
            "tk_dynamic_power",
            RecipeModifierBuilder.create("modularmachinery:energy", "output", mult, 1, false).build()
        );
    })
    .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
        val ctrl = event.controller;
        if (tkReadInt(ctrl, "tk_temp", 0) < TokamakConfig.TEMP_IGNITION
            || tkReadInt(ctrl, "tk_mag", 500) < TokamakConfig.MAG_MIN_RUN) {
            event.setFailed(false, "堆芯温度或磁约束不足，主腔已暂停供汽");
            return;
        }
        val tickFuel = TokamakConfig.FUEL_PER_CYCLE / TokamakConfig.POWER_DURATION;
        if (!tkHasCycleFuel(ctrl, tickFuel, TokamakConfig.OVERLOAD_RECIPE, TokamakConfig.OVERLOAD_FUEL_PER_CYCLE)) {
            event.setFailed(false, "内部燃料不足（含并行锻造预留）");
        }
    })
    .addFactoryPostTickHandler(function(event as FactoryRecipeTickEvent) {
        // 逐 tick 出汽；完成一次流体和能源处理后结算对应燃料。
        tkAddFuel(event.controller, -(TokamakConfig.FUEL_PER_CYCLE / TokamakConfig.POWER_DURATION));
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        tkAddTemp(ctrl, 1200);
        tkAddMag(ctrl, -5);
    })
    .build();

// ============================================================================
// 十一、核心线程 6：过载聚变锻造（黑洞风险博弈：高温连击产反物质与星核等离子）
// ============================================================================
RecipeBuilder.newBuilder(TokamakConfig.OVERLOAD_RECIPE, TokamakConfig.MACHINE, 100, 8, false)
    .setThreadName(TokamakConfig.T_OVERLOAD)
    .setMaxThreads(1)
    .setParallelized(false)
    .addItemInput(<mekanism:poloniumpellet> * 4)
    .addFluidInput(<liquid:neutron> * 500)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 1000)
    .addItemOutput(<mekanism:antimatterpellet> * 1)
    .addFluidOutput(<liquid:stellar_core_plasma_liquid> * 1000)
    .addRecipeTooltip("§5【过载聚变锻造 · 风险博弈】")
    .addRecipeTooltip("§7启动条件：堆芯温度 §6≥ 5.0 亿°C §7且 磁约束 §d≥ 80.0%§7，消耗内部燃料 25,000 点")
    .addRecipeTooltip("§7风险代价：每次锻造使堆芯剧烈升温 §c+8,000 万°C §7并损耗磁约束 §d-15.0%")
    .addRecipeTooltip("§e连击奖励：连续过载每叠加 1 层（最高 5 层），物品与流体产出倍率 §a+25%§7；触发淬火急停则连击归零！")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        val temp = tkReadInt(ctrl, "tk_temp", 0);
        val mag  = tkReadInt(ctrl, "tk_mag", 500);
        if (temp < TokamakConfig.TEMP_OPTIMAL) {
            event.setFailed("过载锻造需堆芯温度 ≥ 5.0 亿°C");
            return;
        }
        if (mag < TokamakConfig.MAG_OVERLOAD) {
            event.setFailed("过载锻造需磁约束稳定度 ≥ 80.0%");
            return;
        }
        if (!tkHasCycleFuel(ctrl, TokamakConfig.OVERLOAD_FUEL_PER_CYCLE, TokamakConfig.POWER_RECIPE, TokamakConfig.FUEL_PER_CYCLE)) {
            event.setFailed("内部燃料不足（含并行发电预留）");
            return;
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        val streak = tkClamp(tkReadInt(event.controller, "tk_streak", 0), 0, 5);
        val bonusMul as float = 1.0f + ((streak as float) * 0.25f);
        event.factoryRecipeThread.addModifier(
            "tk_overload_item_bonus",
            RecipeModifierBuilder.create("modularmachinery:item", "output", bonusMul, 1, false).build()
        );
        event.factoryRecipeThread.addModifier(
            "tk_overload_fluid_bonus",
            RecipeModifierBuilder.create("modularmachinery:fluid", "output", bonusMul, 1, false).build()
        );
    })
    .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
        if (!tkHasCycleFuel(event.controller, TokamakConfig.OVERLOAD_FUEL_PER_CYCLE, TokamakConfig.POWER_RECIPE, TokamakConfig.FUEL_PER_CYCLE)) {
            event.setFailed(false, "内部燃料不足（含并行发电预留）");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val streak = tkReadInt(ctrl, "tk_streak", 0);
        tkAddFuel(ctrl, -TokamakConfig.OVERLOAD_FUEL_PER_CYCLE);
        tkAddTemp(ctrl, 8000);
        tkAddMag(ctrl, -150);
        tkWriteInt(ctrl, "tk_streak", tkClamp(streak + 1, 0, 5));
    })
    .build();