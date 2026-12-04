#priority 50
#loader crafttweaker
// ============================================================================
// [终极]通量能源存储高塔 (modular_tower) —— VerX 终局全服电网储能中枢 (单滑块 20 档版)
// ----------------------------------------------------------------------------
// 核心特性：
//   1. GUI 内置单滑块同步控制输入与输出速率（rate_tier，0=停机，1~20 档）：
//      最高 20 档 = 460 PRF/t（4.6e17 RF/t = 9.2 ERF/s），每 2 档一个数量级（×3.1623）
//      (145M -> 460M -> 1.45G -> 4.6G -> ... -> 46P -> 145P -> 460P RF/t)
//   2. 1 tick 周期；高档能量需求拆为可由 MMCE 精确处理的整数。
//   3. 原生双 long 大数电容池（energyHi * 10^12 + energyLo），出厂 1 PRF，3 级扩容至 1 ZRF 无溢出。
//   4. 三核心线程并发（充能 / 放能 / 3 级电容矩阵扩容），全部 20 档出厂即解锁可用。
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

// 20 档速率表（索引 0=暂停，1..20 每档 ×3.1623，即每 2 档一个数量级）。
// 最高 20 档 = 4.6e17 RF/t = 9.2 ERF/s。
// MMCE 2.3.2 的每 tick 能源需求会经过 float；表内全部取 float 可精确表示值，
// 使配方实际 I/O 与储量账本逐 tick 完全一致。
static TIER_RATES as long[] = [
    0L,                     // 0档: 暂停
    145464768L,             // 1档: 约 145.5 MRF/t
    460000000L,             // 2档: 460 MRF/t
    1454647680L,            // 3档: 约 1.45 GRF/t
    4600000000L,            // 4档: 4.6 GRF/t
    14546477056L,           // 5档: 约 14.5 GRF/t
    46000001024L,           // 6档: 46 GRF/t
    145464770560L,          // 7档: 约 145 GRF/t
    460000002048L,          // 8档: 460 GRF/t
    1454647672832L,         // 9档: 约 1.45 TRF/t
    4600000151552L,         // 10档: 4.6 TRF/t
    14546477514752L,        // 11档: 约 14.5 TRF/t
    46000001515520L,        // 12档: 46 TRF/t
    145464770953216L,       // 13档: 约 145 TRF/t
    459999989989376L,       // 14档: 约 460 TRF/t
    1454647709532160L,      // 15档: 约 1.45 PRF/t
    4600000168329216L,      // 16档: 4.6 PRF/t
    14546477632192512L,     // 17档: 约 14.5 PRF/t
    46000001683292160L,     // 18档: 46 PRF/t
    145464769879474176L,    // 19档: 约 145 PRF/t
    459999999653052416L     // 20档: 460 PRF/t = 9.2 ERF/s
];

// ============================================================================
// 一、控制器合成配方（factory-only）：只注册集成工厂控制器，不再有普通控制器
// ============================================================================
recipes.remove(<modularmachinery:modular_tower_factory_controller>);
recipes.addShaped("verx_modular_tower_factory", <modularmachinery:modular_tower_factory_controller> * 1, [
    [<avaritia:block_resource:2>, <fluxnetworks:gargantuanfluxstorage>, <avaritia:block_resource:2>],
    [<avaritia:block_resource:0>, <contenttweaker:meng_hexin>, <avaritia:block_resource:0>],
    [<fluxnetworks:gargantuanfluxstorage>, <contenttweaker:meng_kp1>, <fluxnetworks:gargantuanfluxstorage>]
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
    SmartInterfaceType.create("rate_tier", 10)
        .setHeaderInfo("§b⚡ 充放同步速率滑块 (rate_tier)")
        .setValueInfo("§70=暂停 | 1~20档按 3.16× 递增（两档一个数量级），20档=9.2 ERF/s")
        .setFooterInfo("§8集成控制器右下角的滑块优先，统一调节充放速率")
        .setNotEqualMessage("§b能源速率档位已更新")
);

// ============================================================================
// 三、工具函数：读取单滑块档位 / 电容容量表 / 电量格式化
// ============================================================================
function getCapHiByLevel(level as int) as long {
    // 单位：TRF (10^12 RF)
    //     1,000 TRF         = 1.0 PRF     （Lv.0 出厂）
    //   100,000 TRF         = 100.0 PRF   （Lv.1）
    // 1,000,000 TRF         = 1.0 ERF     （Lv.2）
    // 1,000,000,000 TRF     = 1.0 ZRF     （Lv.3 · 终局）
    if (level <= 0) { return 1000L; }
    if (level == 1) { return 100000L; }
    if (level == 2) { return 1000000L; }
    return 1000000000L;
}

function getRateTier(ctrl as IMachineController) as int {
    var v = 10;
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
    if (v > 20) { v = 20; }
    return v;
}

function formatTierRate(tier as int) as string {
    if (tier <= 0) { return "0 RF/t (暂停)"; }
    if (tier == 1) { return "145.5 MRF/t"; }
    if (tier == 2) { return "460 MRF/t"; }
    if (tier == 3) { return "1.45 GRF/t"; }
    if (tier == 4) { return "4.6 GRF/t"; }
    if (tier == 5) { return "14.5 GRF/t"; }
    if (tier == 6) { return "46 GRF/t"; }
    if (tier == 7) { return "145 GRF/t"; }
    if (tier == 8) { return "460 GRF/t"; }
    if (tier == 9) { return "1.45 TRF/t"; }
    if (tier == 10) { return "4.6 TRF/t"; }
    if (tier == 11) { return "14.5 TRF/t"; }
    if (tier == 12) { return "46 TRF/t"; }
    if (tier == 13) { return "145 TRF/t"; }
    if (tier == 14) { return "460 TRF/t"; }
    if (tier == 15) { return "1.45 PRF/t"; }
    if (tier == 16) { return "4.6 PRF/t"; }
    if (tier == 17) { return "14.5 PRF/t"; }
    if (tier == 18) { return "46 PRF/t"; }
    if (tier == 19) { return "145 PRF/t"; }
    return "460 PRF/t (9.2 ERF/s)";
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
    var lv = isNull(map["capLevel"]) ? 0 : map["capLevel"].asInt();
    if (lv < 0) { lv = 0; }
    if (lv > 3) { lv = 3; }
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
// 四、批量注册 20 档充能 & 20 档放能配方（由同一滑块 rate_tier 同步控制）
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
        .setLoadJEI(tier == 20)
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
        .setLoadJEI(tier == 20)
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
                event.setFailed(true, "§7放能未扣减，请等待重新检查");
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
while (t <= 20) {
    registerTowerRateTier(t);
    t += 1;
}

// ============================================================================
// 五、核心线程 3：3 级电容矩阵扩容（Lv.1 → Lv.3，1 PRF 起步到 1 ZRF）
// ============================================================================
function registerTowerCapUpgrade(
    targetLv as int, ticks as int,
    redstoneCnt as int, draconiumCnt as int, awakenedCnt as int,
    stabilizerCnt as int, fluxStorageCnt as int, tip as string
) as void {
    val reqLv = targetLv - 1;
    val b = RecipeBuilder.newBuilder("modular_tower_cap_up_" ~ targetLv, MACHINE_ID, ticks)
        .setParallelized(false)
        .setThreadName(THREAD_UPGRADE)
        .addRecipeTooltip(tip);
    if (redstoneCnt > 0)    { b.addItemInput(<minecraft:redstone_block> * redstoneCnt); }
    if (draconiumCnt > 0)   { b.addItemInput(<draconicevolution:draconium_block> * draconiumCnt); }
    if (awakenedCnt > 0)    { b.addItemInput(<draconicevolution:draconic_block> * awakenedCnt); }
    if (stabilizerCnt > 0)  { b.addItemInput(<draconicevolution:particle_generator:2> * stabilizerCnt); }
    if (fluxStorageCnt > 0) { b.addItemInput(<fluxnetworks:gargantuanfluxstorage> * fluxStorageCnt); }
    b.addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§e请先升级为集成控制器");
            return;
        }
        val lv = isNull(event.controller.customData.asMap()["capLevel"]) ? 0 : event.controller.customData.asMap()["capLevel"].asInt();
        if (lv != reqLv) {
            event.setFailed(reqLv == 0 ? "§7当前已完成 Lv.1 或更高扩容" : "§7需先完成 Lv." ~ reqLv ~ " 扩容");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        map["capLevel"] = targetLv as IData;
        map["towerEnergyChangeTick"] = event.controller.ticksExisted as IData;
        event.controller.customData = data;
        syncFillPermille(event.controller);
    })
    .build();
}

registerTowerCapUpgrade(1, 140, 7800, 15000,   128, 36, 64, "§d储能上限升至 §b100.0 PRF");
registerTowerCapUpgrade(2, 180, 15250,  60000,   512,  36, 256, "§d储能上限升至 §b1.0 ERF");
registerTowerCapUpgrade(3, 240, 31000, 120000, 2048,  36, 1024, "§d储能上限跃升至 §c1.0 ZRF");

// ============================================================================
// 六、实时中文 HUD 监控面板
// ============================================================================
MMEvents.onControllerGUIRender(MACHINE_ID, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    if (!verxLib.isFactoryCtrl(ctrl)) {
        event.extraInfo = ["§b§l◈ 通量能源存储高塔"];
        return;
    }
    val map = ctrl.customData.asMap();
    val hi = isNull(map["energyHi"]) ? 0L : map["energyHi"].asLong();
    val lo = isNull(map["energyLo"]) ? 0L : map["energyLo"].asLong();
    var lv = isNull(map["capLevel"]) ? 0 : map["capLevel"].asInt();
    if (lv < 0) { lv = 0; }
    if (lv > 3) { lv = 3; }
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
        "§7当前储量: §e" ~ formatEnergyPair(hi, lo) ~ " §8/ §b" ~ formatEnergyPair(capHi, 0L) ~ " §8(§dLv." ~ lv ~ "/3§8)",
        bar,
        "§b同步档位: §fT" ~ rTier ~ " §8| §7吞吐: §e" ~ formatTierRate(rTier),
        "§8右下滑块 · 0 暂停 / 20 满速"
    ];
});
