#priority 50
#loader crafttweaker
// ============================================================================
// [终极]通量能源存储高塔 (modular_tower) —— VerX 终局全服电网储能中枢 (单滑块 9 档版)
// ----------------------------------------------------------------------------
// 核心特性：
//   1. GUI 内置单滑块同步控制输入与输出速率（rate_tier，0=停机，1~9 档）：
//      最高 9 档 = 9.2 TRF/t（9,200,000,000,000 RF/t），每降 1 档按 ÷10 严格比例下降
//      (9.2T -> 920G -> 92G -> 9.2G -> 920M -> 92M -> 9.2M -> 920K -> 92K RF/t)
//   2. 1 tick 周期；高档能量需求拆为可由 MMCE 精确处理的整数。
//   3. 原生双 long 大数电容池（energyHi * 10^12 + energyLo），支持 100 PRF ~ 100 ZRF 无溢出。
//   4. 三核心线程并发（充能 / 放能 / 5 级电容矩阵扩容），全部 9 档出厂即解锁可用。
// ============================================================================

import crafttweaker.data.IData;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.IMachineController;
import native.hellfirepvp.modularmachinery.common.lib.ComponentTypesMM;
import native.hellfirepvp.modularmachinery.common.machine.IOType;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;
import native.hellfirepvp.modularmachinery.common.util.IEnergyHandler;

static MACHINE_ID as string       = "modular_tower";
static THREAD_CHARGE as string    = "§b⚡ 通量充能通道";
static THREAD_DISCHARGE as string = "§6⚡ 超导放能通道";
static THREAD_UPGRADE as string   = "§d✦ 电容矩阵扩容";

// 每 1 单位 energyHi = 1,000,000,000,000 RF (1 TRF)
static TRF_UNIT as long = 1000000000000L;

// 9 档比例速率表（索引 0=暂停，1..9 按 ×10 递增至约 9.2 TRF/t）。
// MMCE 2.3.2 的每 tick 能源需求会经过 float；T7~T9 使用最接近的
// 可精确表示的整数，使配方实际 I/O 与储量账本完全一致。
static TIER_RATES as long[] = [
    0L,                // 0档: 暂停
    92000L,            // 1档: 92 KRF/t
    920000L,           // 2档: 920 KRF/t
    9200000L,          // 3档: 9.2 MRF/t
    92000000L,         // 4档: 92 MRF/t
    920000000L,        // 5档: 920 MRF/t
    9200000000L,       // 6档: 9.2 GRF/t
    92000002048L,      // 7档: 约 92 GRF/t
    920000004096L,     // 8档: 约 920 GRF/t
    9200000303104L     // 9档: 约 9.2 TRF/t
];

// ============================================================================
// 一、控制器合成配方（普通控制器 + 集成工厂控制器）
// ============================================================================
recipes.remove(<modularmachinery:modular_tower_controller>);
recipes.addShaped("verx_r_27_1", <modularmachinery:modular_tower_controller>, [
    [<avaritia:block_resource:2>, <fluxnetworks:gargantuanfluxstorage>, <avaritia:block_resource:2>],
    [<avaritia:block_resource:0>, <contenttweaker:meng_hexin>, <avaritia:block_resource:0>],
    [<fluxnetworks:gargantuanfluxstorage>, <avaritia:resource:5>, <fluxnetworks:gargantuanfluxstorage>]
]);

recipes.remove(<modularmachinery:modular_tower_factory_controller>);
recipes.addShaped("verx_modular_tower_factory", <modularmachinery:modular_tower_factory_controller> * 1, [
    [<modularmachinery:modular_tower_controller>, <contenttweaker:meng_kp1>, null],
    [null, null, null],
    [null, null, null]
]);

// ============================================================================
// 二、核心线程与单滑块/智数接口键注册
// ============================================================================
MachineModifier.setMaxThreads(MACHINE_ID, 0);
MachineModifier.setInternalParallelism(MACHINE_ID, 1);
MachineModifier.setMaxParallelism(MACHINE_ID, 1);
MachineModifier.addCoreThread(MACHINE_ID, FactoryRecipeThread.createCoreThread(THREAD_CHARGE));
MachineModifier.addCoreThread(MACHINE_ID, FactoryRecipeThread.createCoreThread(THREAD_DISCHARGE));
MachineModifier.addCoreThread(MACHINE_ID, FactoryRecipeThread.createCoreThread(THREAD_UPGRADE));

// 单一滑块键 rate_tier 同时控制输入与输出速率（兼容 GUI 滑块与可选实体智数接口）
MachineModifier.addSmartInterfaceType(MACHINE_ID,
    SmartInterfaceType.create("rate_tier", 5)
        .setHeaderInfo("§b⚡ 充放同步速率滑块 (rate_tier)")
        .setValueInfo("§70=暂停 | 1~9档按 10× 比例递增，9档=9.2 TRF/t")
        .setFooterInfo("§8集成控制器右下角的滑块优先，统一调节充放速率")
        .setNotEqualMessage("§b能源速率档位已更新")
);

// ============================================================================
// 三、工具函数：读取单滑块档位 / 电容容量表 / 电量格式化
// ============================================================================
function getCapHiByLevel(level as int) as long {
    // 单位：TRF (10^12 RF)，适配最高 9.2 TRF/t 终局吞吐
    // Lv0(默认):   100,000 TRF         = 100 PRF
    // Lv1:         1,000,000 TRF       = 1 ERF
    // Lv2:         10,000,000 TRF      = 10 ERF
    // Lv3:         100,000,000 TRF     = 100 ERF
    // Lv4:         1,000,000,000 TRF   = 1 ZRF
    // Lv5(终极):   100,000,000,000 TRF = 100 ZRF
    if (level <= 0) { return 100000L; }
    if (level == 1) { return 1000000L; }
    if (level == 2) { return 10000000L; }
    if (level == 3) { return 100000000L; }
    if (level == 4) { return 1000000000L; }
    return 100000000000L;
}

function getRateTier(ctrl as IMachineController) as int {
    var v = 5;
    // 与 mmceguiext 滑块使用相同的读取优先级。
    val selected = ctrl.customData.asMap()["rate_tier"];
    if (!isNull(selected)) {
        v = (selected.asFloat() + 0.5f) as int;
    } else {
        val iface = ctrl.getSmartInterfaceData("rate_tier");
        if (!isNull(iface)) {
            v = (iface.value + 0.5f) as int;
        }
    }
    if (v < 0) { v = 0; }
    if (v > 9) { v = 9; }
    return v;
}

function formatTierRate(tier as int) as string {
    if (tier <= 0) { return "0 RF/t (暂停)"; }
    if (tier == 1) { return "92 KRF/t"; }
    if (tier == 2) { return "920 KRF/t"; }
    if (tier == 3) { return "9.2 MRF/t"; }
    if (tier == 4) { return "92 MRF/t"; }
    if (tier == 5) { return "920 MRF/t"; }
    if (tier == 6) { return "9.2 GRF/t"; }
    if (tier == 7) { return "92 GRF/t"; }
    if (tier == 8) { return "920 GRF/t"; }
    return "9.2 TRF/t";
}

function formatEnergyPair(hi as long, lo as long) as string {
    if (hi >= 1000000000L) {
        val z10 = hi / 100000000L;
        return (z10 / 10L) ~ "." ~ (z10 % 10L) ~ " ZRF";
    }
    if (hi >= 1000000L) {
        val e10 = hi / 100000L;
        return (e10 / 10L) ~ "." ~ (e10 % 10L) ~ " ERF";
    }
    if (hi >= 1000L) {
        val p10 = hi / 100L;
        return (p10 / 10L) ~ "." ~ (p10 % 10L) ~ " PRF";
    }
    if (hi > 0L) {
        val frac = lo / 100000000000L;
        return hi ~ "." ~ frac ~ " TRF";
    }
    if (lo >= 1000000000L) {
        val g10 = lo / 100000000L;
        return (g10 / 10L) ~ "." ~ (g10 % 10L) ~ " GRF";
    }
    if (lo >= 1000000L) {
        val m10 = lo / 100000L;
        return (m10 / 10L) ~ "." ~ (m10 % 10L) ~ " MRF";
    }
    if (lo >= 1000L) {
        return (lo / 1000L) ~ " KRF";
    }
    return lo ~ " RF";
}

function syncFillPermille(ctrl as IMachineController) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
    val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
    val lv = isNull(map["capLevel"]) ? 0 : map["capLevel"].asInt();
    val capHi = getCapHiByLevel(lv);
    // 各级容量均为 1000 TRF 的整数倍，低位不会改变整千分位。
    var pct = 0;
    if (hi >= capHi) {
        pct = 1000;
    } else if (hi > 0L || lo > 0L) {
        pct = (hi / (capHi / 1000L)) as int;
        if (pct == 0) {
            pct = 1;
        }
    }
    val fillChanged = isNull(map["energyFillPct"]) || map["energyFillPct"].asInt() != pct;
    if (fillChanged) {
        map["energyFillPct"] = pct as IData;
        ctrl.customData = data;
    }
    // 本包关闭了 MMCE 全量同步；储量变动时每 10 tick 同步一次 HUD。
    val lastChange = map["towerEnergyChangeTick"];
    val tick = ctrl.ticksExisted;
    if (fillChanged || (!isNull(lastChange) && lastChange.asInt() <= tick && (tick as long) - lastChange.asInt() < 10L)) {
        (ctrl as TileMultiblockMachineController).markForUpdateSync();
    }
}

// 定期同步 GUI 储量条（每 10 tick 一次）
MMEvents.onMachinePostTick(MACHINE_ID, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote || ctrl.ticksExisted % 10 != 0 || !verxLib.isFactoryCtrl(ctrl)) {
        return;
    }
    syncFillPermille(ctrl);
});

// ============================================================================
// 四、批量注册 9 档充能 & 9 档放能配方（由同一滑块 rate_tier 同步控制）
// ============================================================================
function towerCanCharge(ctrl as IMachineController, rate as long) as bool {
    val map = ctrl.customData.asMap();
    val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
    val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
    val lv = isNull(map["capLevel"]) ? 0 : map["capLevel"].asInt();
    val nextLo = lo + rate % TRF_UNIT;
    val nextHi = hi + rate / TRF_UNIT + nextLo / TRF_UNIT;
    val capHi = getCapHiByLevel(lv);
    return nextHi < capHi || (nextHi == capHi && nextLo % TRF_UNIT == 0L);
}

// 启动和实际 I/O 前核对全部能源仓的总量。
function towerHasHatchEnergy(ctrl as IMachineController, rate as long, output as bool) as bool {
    val direction = output ? IOType.OUTPUT : IOType.INPUT;
    val components = (ctrl as TileMultiblockMachineController).getFoundComponents();
    var remaining = rate;
    for group in components.values {
        for processing in group.values {
            val component = processing.getComponent();
            if (component.getIOType() == direction && component.getComponentType() == ComponentTypesMM.COMPONENT_ENERGY) {
                val hatch = processing.getProvidedComponent() as IEnergyHandler;
                val available = output ? hatch.getRemainingCapacity() : hatch.getCurrentEnergy();
                if (available >= remaining) {
                    return true;
                }
                if (available > 0L) {
                    remaining -= available;
                }
            }
        }
    }
    return false;
}

function registerTowerRateTier(tier as int) as void {
    val rate = TIER_RATES[tier];
    val rateLabel = formatTierRate(tier);
    // MMCE 每条配方每个方向只允许一个能源需求。
    val rateHi = rate / TRF_UNIT;
    val rateLo = rate % TRF_UNIT;

    val charge = RecipeBuilder.newBuilder("modular_tower_charge_t" ~ tier, MACHINE_ID, 1)
        .setLoadJEI(tier == 9)
        .setParallelized(false)
        .setThreadName(THREAD_CHARGE)
        .addEnergyPerTickInput(rate);
    charge.addRecipeTooltip("§b⚡ 通量充能通道 · T" ~ tier ~ " (" ~ rateLabel ~ ")")
        .addRecipeTooltip("§7拖动 GUI 右下角滑块可同时调节充放速率")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val ctrl = event.controller;
            if (!verxLib.isFactoryCtrl(ctrl)) {
                event.setFailed("§e请先升级为集成控制器");
                return;
            }
            val currentTier = getRateTier(ctrl);
            if (currentTier != tier) {
                event.setFailed("§7当前速率滑块为 T" ~ currentTier);
                return;
            }
            if (!towerCanCharge(ctrl, rate)) {
                event.setFailed("§a库内余量不足以容纳当前档位的单次充能");
            }
        })
        .addPostCheckHandler(function(event as RecipeCheckEvent) {
            if (!towerHasHatchEnergy(event.controller, rate, false)) {
                event.setFailed("craftcheck.failure.energy.input");
            }
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            val ctrl = event.controller;
            if (getRateTier(ctrl) != tier || !towerCanCharge(ctrl, rate)) {
                event.setFailed(true, "§7充能档位或剩余容量已变更");
                return;
            }
            if (!towerHasHatchEnergy(ctrl, rate, false)) {
                event.setFailed(false, "craftcheck.failure.energy.input");
            }
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            val ctrl = event.controller;
            val data = ctrl.customData;
            val map = data.asMap();
            val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
            val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
            val nextLo = lo + rateLo;
            map["energyHi"] = (hi + rateHi + nextLo / TRF_UNIT) as IData;
            map["energyLo"] = (nextLo % TRF_UNIT) as IData;
            map["towerEnergyChangeTick"] = ctrl.ticksExisted as IData;
            ctrl.customData = data;
        })
        .build();

    val discharge = RecipeBuilder.newBuilder("modular_tower_discharge_t" ~ tier, MACHINE_ID, 1)
        .setLoadJEI(tier == 9)
        .setParallelized(false)
        .setThreadName(THREAD_DISCHARGE)
        .addEnergyPerTickOutput(rate);
    discharge.addRecipeTooltip("§6⚡ 超导放能通道 · T" ~ tier ~ " (" ~ rateLabel ~ ")")
        .addRecipeTooltip("§7库内电量或输出空间不足时暂停放能")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val ctrl = event.controller;
            if (!verxLib.isFactoryCtrl(ctrl)) {
                event.setFailed("§e请先升级为集成控制器");
                return;
            }
            val currentTier = getRateTier(ctrl);
            if (currentTier != tier) {
                event.setFailed("§7当前速率滑块为 T" ~ currentTier);
                return;
            }
            val map = ctrl.customData.asMap();
            val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
            val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
            if (hi < rateHi || (hi == rateHi && lo < rateLo)) {
                event.setFailed("§c库内余电不足 T" ~ tier ~ " (" ~ rateLabel ~ ")，请调低滑块或先充能");
            }
        })
        .addPostCheckHandler(function(event as RecipeCheckEvent) {
            if (!towerHasHatchEnergy(event.controller, rate, true)) {
                event.setFailed("craftcheck.failure.energy.output.space");
            }
        })
        .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
            val ctrl = event.controller;
            val data = ctrl.customData;
            val map = data.asMap();
            val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
            val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
            // 异步查找的结果可能已过期，开始时以当前档位、电量和仓位为准。
            if (getRateTier(ctrl) != tier || hi < rateHi || (hi == rateHi && lo < rateLo)
                || !towerHasHatchEnergy(ctrl, rate, true)) {
                if (!isNull(map["towerDischargeTier"]) && map["towerDischargeTier"].asInt() != 0) {
                    map["towerDischargeTier"] = 0 as IData;
                    ctrl.customData = data;
                }
                return;
            }
            val borrow = lo < rateLo ? 1L : 0L;
            map["energyHi"] = (hi - rateHi - borrow) as IData;
            map["energyLo"] = (lo + borrow * TRF_UNIT - rateLo) as IData;
            map["towerDischargeTier"] = tier as IData;
            map["towerEnergyChangeTick"] = ctrl.ticksExisted as IData;
            ctrl.customData = data;
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            val ctrl = event.controller;
            val reserved = ctrl.customData.asMap()["towerDischargeTier"];
            if (isNull(reserved) || reserved.asInt() != tier) {
                event.setFailed(true, "§7放能未扣款，请等待重新检查");
                return;
            }
            if (getRateTier(ctrl) == 0) {
                event.setFailed(false, "§7速率滑块已暂停");
                return;
            }
            if (!towerHasHatchEnergy(ctrl, rate, true)) {
                event.setFailed(false, "craftcheck.failure.energy.output.space");
            }
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            val data = event.controller.customData;
            data.asMap()["towerDischargeTier"] = 0 as IData;
            event.controller.customData = data;
        })
        .build();
}

var t = 1;
while (t <= 9) {
    registerTowerRateTier(t);
    t += 1;
}

// ============================================================================
// 五、核心线程 3：5 级电容矩阵扩容（100 PRF -> 100 ZRF）
// ============================================================================
RecipeBuilder.newBuilder("modular_tower_cap_up_1", MACHINE_ID, 100)
    .setParallelized(false)
    .setThreadName(THREAD_UPGRADE)
    .addItemInput(<fluxnetworks:gargantuanfluxstorage> * 4)
    .addItemInput(<avaritia:block_resource:0> * 4)
    .addRecipeTooltip("§d电容矩阵扩容 Lv.1：储能上限升至 §b1.0 ERF")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§e请先升级为集成控制器");
            return;
        }
        val lv = isNull(event.controller.customData.asMap()["capLevel"]) ? 0 : event.controller.customData.asMap()["capLevel"].asInt();
        if (lv != 0) { event.setFailed("§7需当前为 Lv.0 才可执行 Lv.1 扩容"); }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        map["capLevel"] = 1 as IData;
        map["towerEnergyChangeTick"] = event.controller.ticksExisted as IData;
        event.controller.customData = data;
        syncFillPermille(event.controller);
    })
    .build();

RecipeBuilder.newBuilder("modular_tower_cap_up_2", MACHINE_ID, 120)
    .setParallelized(false)
    .setThreadName(THREAD_UPGRADE)
    .addItemInput(<fluxnetworks:gargantuanfluxstorage> * 8)
    .addItemInput(<avaritia:block_resource:0> * 8)
    .addRecipeTooltip("§d电容矩阵扩容 Lv.2：储能上限升至 §b10.0 ERF")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§e请先升级为集成控制器");
            return;
        }
        val lv = isNull(event.controller.customData.asMap()["capLevel"]) ? 0 : event.controller.customData.asMap()["capLevel"].asInt();
        if (lv != 1) { event.setFailed("§7需先完成 Lv.1 扩容"); }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        map["capLevel"] = 2 as IData;
        map["towerEnergyChangeTick"] = event.controller.ticksExisted as IData;
        event.controller.customData = data;
        syncFillPermille(event.controller);
    })
    .build();

RecipeBuilder.newBuilder("modular_tower_cap_up_3", MACHINE_ID, 140)
    .setParallelized(false)
    .setThreadName(THREAD_UPGRADE)
    .addItemInput(<fluxnetworks:gargantuanfluxstorage> * 16)
    .addItemInput(<avaritia:block_resource:2> * 4)
    .addRecipeTooltip("§d电容矩阵扩容 Lv.3：储能上限升至 §b100.0 ERF")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§e请先升级为集成控制器");
            return;
        }
        val lv = isNull(event.controller.customData.asMap()["capLevel"]) ? 0 : event.controller.customData.asMap()["capLevel"].asInt();
        if (lv != 2) { event.setFailed("§7需先完成 Lv.2 扩容"); }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        map["capLevel"] = 3 as IData;
        map["towerEnergyChangeTick"] = event.controller.ticksExisted as IData;
        event.controller.customData = data;
        syncFillPermille(event.controller);
    })
    .build();

RecipeBuilder.newBuilder("modular_tower_cap_up_4", MACHINE_ID, 160)
    .setParallelized(false)
    .setThreadName(THREAD_UPGRADE)
    .addItemInput(<fluxnetworks:gargantuanfluxstorage> * 32)
    .addItemInput(<avaritia:resource:5> * 2)
    .addRecipeTooltip("§d电容矩阵扩容 Lv.4：储能上限升至 §61.0 ZRF")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§e请先升级为集成控制器");
            return;
        }
        val lv = isNull(event.controller.customData.asMap()["capLevel"]) ? 0 : event.controller.customData.asMap()["capLevel"].asInt();
        if (lv != 3) { event.setFailed("§7需先完成 Lv.3 扩容"); }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        map["capLevel"] = 4 as IData;
        map["towerEnergyChangeTick"] = event.controller.ticksExisted as IData;
        event.controller.customData = data;
        syncFillPermille(event.controller);
    })
    .build();

RecipeBuilder.newBuilder("modular_tower_cap_up_5", MACHINE_ID, 200)
    .setParallelized(false)
    .setThreadName(THREAD_UPGRADE)
    .addItemInput(<fluxnetworks:gargantuanfluxstorage> * 64)
    .addItemInput(<avaritia:block_resource:1> * 2)
    .addRecipeTooltip("§6§l终极电容矩阵 Lv.5：储能上限跃升至 §c100.0 ZRF")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§e请先升级为集成控制器");
            return;
        }
        val lv = isNull(event.controller.customData.asMap()["capLevel"]) ? 0 : event.controller.customData.asMap()["capLevel"].asInt();
        if (lv != 4) { event.setFailed("§7需先完成 Lv.4 扩容"); }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        map["capLevel"] = 5 as IData;
        map["towerEnergyChangeTick"] = event.controller.ticksExisted as IData;
        event.controller.customData = data;
        syncFillPermille(event.controller);
    })
    .build();

// ============================================================================
// 六、实时中文 HUD 监控面板
// ============================================================================
MMEvents.onControllerGUIRender(MACHINE_ID, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    if (!verxLib.isFactoryCtrl(ctrl)) {
        event.extraInfo = ["§b§l◈ 通量能源存储高塔", "§e使用梦想卡片升级为集成控制器"];
        return;
    }
    val map = ctrl.customData.asMap();
    val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
    val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
    val lv = isNull(map["capLevel"]) ? 0 : map["capLevel"].asInt();
    val capHi = getCapHiByLevel(lv);
    val rTier = getRateTier(ctrl);
    val pctPermille = isNull(map["energyFillPct"]) ? 0 : map["energyFillPct"].asInt();

    val filled = pctPermille / 50;
    var bar = "§8[";
    var i = 0;
    while (i < 20) {
        if (i < filled) {
            if (pctPermille >= 800) { bar = bar ~ "§a█"; }
            else if (pctPermille >= 300) { bar = bar ~ "§b█"; }
            else { bar = bar ~ "§6█"; }
        } else {
            bar = bar ~ "§8░";
        }
        i += 1;
    }
    bar = bar ~ "§8] §f" ~ (pctPermille / 10) ~ "." ~ (pctPermille % 10) ~ "%";

    event.extraInfo = [
        "§b§l◈ 通量能源存储高塔",
        "§7诊断: " ~ verxLib.diagnoseStatusLine(ctrl, true),
        "§7当前储量: §e" ~ formatEnergyPair(hi, lo) ~ " §8/ §b" ~ formatEnergyPair(capHi, 0L) ~ " §8(§dLv." ~ lv ~ "§8)",
        bar,
        "§b同步档位: §fT" ~ rTier ~ " §8| §7吞吐: §e" ~ formatTierRate(rTier),
        "§8右下滑块 · 0 暂停 / 9 满速"
    ];
});
