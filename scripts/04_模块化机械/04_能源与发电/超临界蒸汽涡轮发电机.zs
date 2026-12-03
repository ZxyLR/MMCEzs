#priority 50
#loader crafttweaker

// ============================================================================
// 《科技之境 - VerX》超临界磁悬浮蒸汽涡轮发电机（verx_steam_turbine）
// 放置路径：.minecraft/scripts/04_模块化机械/04_能源与发电/超临界蒸汽涡轮发电机.zs
//
// 核心亮点（集百家之所长 + 聚变堆蒸汽级联联动）：
//   1. 【双级蒸汽级联】
//      - 低压缸：吃 8,000 mB/s 普通蒸汽 (<liquid:steam>) → 发电 ×1.0，冷凝回收 4,000 mB/s 水（回流聚变堆水冷闭环）
//      - 高压缸：直吃聚变堆主腔 4,000 mB/s 过热蒸汽 (<liquid:ic2superheated_steam>) → 发电 ×2.0，排出 4,000 mB/s 普通蒸汽（可接二号机二次发电！）
//   2. 【转速惯性 + 超临界共振区】
//      - RPM 从 0 平滑爬升至 3,600 RPM；达到 ≥3,000 RPM 进入「超临界共振区」，额外触发 ×1.25 发电增效
//   3. 【三档润滑油箱（次元科技12 思路）】
//      - 粗油 (×1.15 发电 / ×0.75 磨损) | 液态星能 (×1.30 / ×0.50) | 液态魔力 (×1.50 / ×0.30)
//   4. 【数据驱动转子仓 + 低速安全拆卸防刷】
//      - 只需修改下方 ROTOR_ITEMS 数组即可接入你的全部自定义转子，内置真实耐久损耗与 <600 RPM 安全卸载锁
//   5. 【精确封顶】单机最大输出严格封顶 500,000,000 RF/t（5.00 亿 RF/t）
// ============================================================================

import crafttweaker.data.IData;
import crafttweaker.item.IItemStack;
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

// ============================================================================
// 一、数据驱动配置区（★ 替换为你自己的自定义转子只需改这里 ★）
// ============================================================================
zenClass TurbineConfig {
    static MACHINE as string = "verx_steam_turbine";

    static T_INSTALL   as string = "§b§l① 转子装卸仓";
    static T_LUBE      as string = "§a§l② 轴承润滑注入";
    static T_HP_STEAM  as string = "§6§l③ 高压超临界缸 (过热蒸汽)";
    static T_LP_STEAM  as string = "§3§l④ 低压冷凝缸 (普通蒸汽)";

    static MAX_RPM         as int  = 3600;
    static RESONANCE_RPM   as int  = 3000;      // ≥3000 RPM 触发超临界共振 ×1.25
    static SAFE_UNLOAD_RPM as int  = 600;       // 转速低于 600 RPM 才允许安全拆下转子
    static LUBE_MAX        as int  = 200000;    // 内部润滑油箱上限 (mB)
    static LUBE_PER_CYCLE  as int  = 50;        // 每秒发电消耗润滑液 (mB)

    // 单机基础单位与精确 5 亿 RF/t 硬封顶
    static BASE_RF_UNIT    as long = 10000000L; // 配方基准 10M RF/t，通过乘区动态放大
    static MAX_RF_PER_TICK as long = 500000000L;// 精确 5.00 亿 RF/t 硬封顶
}

// ★ 已自动绑定 VerX 自定义注册的 9 档涡轮转子（worun1 ~ worun9）
static ROTOR_ITEMS as IItemStack[] = [
    <contenttweaker:worun1>,
    <contenttweaker:worun2>,
    <contenttweaker:worun3>,
    <contenttweaker:worun4>,
    <contenttweaker:worun5>,
    <contenttweaker:worun6>,
    <contenttweaker:worun7>,
    <contenttweaker:worun8>,
    <contenttweaker:worun9>
];

static ROTOR_NAMES as string[] = [
    "§fT1 晶银涡轮转子",
    "§dT2 紫晶脉冲转子",
    "§cT3 绯红烈焰转子",
    "§aT4 翠玉魔导转子",
    "§9T5 星辉蔚蓝转子",
    "§5T6 暮光紫韵转子",
    "§6T7 熔金神龙转子",
    "§7T8 中子星核转子",
    "§b§lT9 虹穹无尽转子"
];

// 各档转子在 3600 RPM、普通蒸汽、无润滑下的基础发电量（单位：M RF/t）
// 满配(过热蒸汽×2.0 × 共振×1.25 × 魔导润滑×1.5 = ×3.75)：
//   T1=30M | T2=60M | T3=97.5M | T4=150M | T5=210M | T6=277.5M | T7=352.5M | T8=435M | T9=500M(精确封顶)
static ROTOR_BASE_MRF as int[] = [8, 16, 26, 40, 56, 74, 94, 116, 140];

// 各档转子最大耐久值（T9 虹穹无尽转子为 0 = 永不磨损）
static ROTOR_MAX_DUR as int[] = [3600, 7200, 12000, 18000, 28800, 43200, 64800, 96000, 0];

// 自动为 9 个自定义转子追加分阶 Tooltip，解决 zh_cn.lang 全叫“涡轮”不好区分的问题
var tipIdx = 0;
while (tipIdx < ROTOR_ITEMS.length) {
    val maxPeak = ROTOR_BASE_MRF[tipIdx] * 375 / 100;
    val cappedPeak = maxPeak > 500 ? 500 : maxPeak;
    ROTOR_ITEMS[tipIdx].addTooltip("§8┃ " + ROTOR_NAMES[tipIdx]);
    ROTOR_ITEMS[tipIdx].addTooltip("§8┃ §7基准发电: §e" + ROTOR_BASE_MRF[tipIdx] + " M RF/t §8| §7满配峰值: §a" + cappedPeak + " M RF/t");
    ROTOR_ITEMS[tipIdx].addTooltip("§8┃ §7额定耐久: " + (ROTOR_MAX_DUR[tipIdx] <= 0 ? "§b永不磨损" : ("§f" + ROTOR_MAX_DUR[tipIdx])));
    tipIdx += 1;
}

// 九档涡轮转子（worun1 ~ worun9）阶梯合成（控制器本体由高新科研场 Research_T2 产出）
recipes.remove(<contenttweaker:worun1>);
recipes.addShaped("verx_worun_1", <contenttweaker:worun1> * 1, [
    [<enderio:item_alloy_ingot:0>, <thermalfoundation:material:130>, <enderio:item_alloy_ingot:0>],
    [<thermalfoundation:material:130>, <contenttweaker:meng_chilun>, <thermalfoundation:material:130>],
    [<enderio:item_alloy_ingot:0>, <thermalfoundation:material:130>, <enderio:item_alloy_ingot:0>]
]);

recipes.remove(<contenttweaker:worun2>);
recipes.addShaped("verx_worun_2", <contenttweaker:worun2> * 1, [
    [<thermalfoundation:material:162>, <mekanism:atomicalloy>, <thermalfoundation:material:162>],
    [<mekanism:atomicalloy>, <contenttweaker:worun1>, <mekanism:atomicalloy>],
    [<thermalfoundation:material:162>, <mekanism:atomicalloy>, <thermalfoundation:material:162>]
]);

recipes.remove(<contenttweaker:worun3>);
recipes.addShaped("verx_worun_3", <contenttweaker:worun3> * 1, [
    [<mekanism:controlcircuit:2>, <thermalfoundation:material:165>, <mekanism:controlcircuit:2>],
    [<thermalfoundation:material:165>, <contenttweaker:worun2>, <thermalfoundation:material:165>],
    [<mekanism:controlcircuit:2>, <thermalfoundation:material:165>, <mekanism:controlcircuit:2>]
]);

recipes.remove(<contenttweaker:worun4>);
recipes.addShaped("verx_worun_4", <contenttweaker:worun4> * 1, [
    [<contenttweaker:tungsten_plate>, <thermalfoundation:material:167>, <contenttweaker:tungsten_plate>],
    [<botania:manaresource:4>, <contenttweaker:worun3>, <botania:manaresource:4>],
    [<contenttweaker:tungsten_plate>, <thermalfoundation:material:167>, <contenttweaker:tungsten_plate>]
]);

recipes.remove(<contenttweaker:worun5>);
recipes.addShaped("verx_worun_5", <contenttweaker:worun5> * 1, [
    [<astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:4>],
    [<astralsorcery:itemcraftingcomponent:1>, <contenttweaker:worun4>, <astralsorcery:itemcraftingcomponent:1>],
    [<astralsorcery:itemcraftingcomponent:4>, <astralsorcery:itemcraftingcomponent:1>, <astralsorcery:itemcraftingcomponent:4>]
]);

recipes.remove(<contenttweaker:worun6>);
recipes.addShaped("verx_worun_6", <contenttweaker:worun6> * 1, [
    [<draconicevolution:wyvern_core>, <botania:manaresource:14>, <draconicevolution:wyvern_core>],
    [<mekanism:cosmicalloy>, <contenttweaker:worun5>, <mekanism:cosmicalloy>],
    [<draconicevolution:wyvern_core>, <botania:manaresource:14>, <draconicevolution:wyvern_core>]
]);

recipes.remove(<contenttweaker:worun7>);
recipes.addShaped("verx_worun_7", <contenttweaker:worun7> * 1, [
    [<draconicevolution:awakened_core>, <draconicevolution:draconic_ingot>, <draconicevolution:awakened_core>],
    [<draconicevolution:draconic_ingot>, <contenttweaker:worun6>, <draconicevolution:draconic_ingot>],
    [<draconicevolution:awakened_core>, <draconicevolution:draconic_ingot>, <draconicevolution:awakened_core>]
]);

recipes.remove(<contenttweaker:worun8>);
mods.avaritia.ExtremeCrafting.addShaped("verx_worun_8", <contenttweaker:worun8> * 1, [
    [null, null, null, <mets:neutron_plate>, <mets:neutron_plate>, <mets:neutron_plate>, null, null, null],
    [null, null, <mets:neutron_plate>, <mekanism:poloniumpellet>, <avaritia:resource:4>, <mekanism:poloniumpellet>, <mets:neutron_plate>, null, null],
    [null, <mets:neutron_plate>, <draconicevolution:chaotic_core>, <moreplates:neutronium_gear>, <contenttweaker:star_limpid_ingot>, <moreplates:neutronium_gear>, <draconicevolution:chaotic_core>, <mets:neutron_plate>, null],
    [<mets:neutron_plate>, <mekanism:poloniumpellet>, <moreplates:neutronium_gear>, <draconicevolution:chaotic_core>, <moreplates:neutronium_gear>, <draconicevolution:chaotic_core>, <moreplates:neutronium_gear>, <mekanism:poloniumpellet>, <mets:neutron_plate>],
    [<mets:neutron_plate>, <avaritia:resource:4>, <contenttweaker:star_limpid_ingot>, <moreplates:neutronium_gear>, <contenttweaker:worun7>, <moreplates:neutronium_gear>, <contenttweaker:star_limpid_ingot>, <avaritia:resource:4>, <mets:neutron_plate>],
    [<mets:neutron_plate>, <mekanism:poloniumpellet>, <moreplates:neutronium_gear>, <draconicevolution:chaotic_core>, <moreplates:neutronium_gear>, <draconicevolution:chaotic_core>, <moreplates:neutronium_gear>, <mekanism:poloniumpellet>, <mets:neutron_plate>],
    [null, <mets:neutron_plate>, <draconicevolution:chaotic_core>, <moreplates:neutronium_gear>, <contenttweaker:star_limpid_ingot>, <moreplates:neutronium_gear>, <draconicevolution:chaotic_core>, <mets:neutron_plate>, null],
    [null, null, <mets:neutron_plate>, <mekanism:poloniumpellet>, <avaritia:resource:4>, <mekanism:poloniumpellet>, <mets:neutron_plate>, null, null],
    [null, null, null, <mets:neutron_plate>, <mets:neutron_plate>, <mets:neutron_plate>, null, null, null]
]);

recipes.remove(<contenttweaker:worun9>);
mods.avaritia.ExtremeCrafting.addShaped("verx_worun_9", <contenttweaker:worun9> * 1, [
    [null, null, null, <avaritia:resource:6>, <avaritia:resource:6>, <avaritia:resource:6>, null, null, null],
    [null, null, <avaritia:resource:6>, <avaritia:resource:5>, <mekanism:antimatterpellet>, <avaritia:resource:5>, <avaritia:resource:6>, null, null],
    [null, <avaritia:resource:6>, <avaritia:resource:5>, <avaritia:resource:1>, <mets:field_generator>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:6>, null],
    [<avaritia:resource:6>, <avaritia:resource:5>, <avaritia:resource:1>, <contenttweaker:limpid_vortex_stellar_core>, <moreplates:infinity_gear>, <contenttweaker:limpid_vortex_stellar_core>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:6>],
    [<avaritia:resource:6>, <mekanism:antimatterpellet>, <mets:field_generator>, <moreplates:infinity_gear>, <contenttweaker:worun8>, <moreplates:infinity_gear>, <mets:field_generator>, <mekanism:antimatterpellet>, <avaritia:resource:6>],
    [<avaritia:resource:6>, <avaritia:resource:5>, <avaritia:resource:1>, <contenttweaker:limpid_vortex_stellar_core>, <moreplates:infinity_gear>, <contenttweaker:limpid_vortex_stellar_core>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:6>],
    [null, <avaritia:resource:6>, <avaritia:resource:5>, <avaritia:resource:1>, <mets:field_generator>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:6>, null],
    [null, null, <avaritia:resource:6>, <avaritia:resource:5>, <mekanism:antimatterpellet>, <avaritia:resource:5>, <avaritia:resource:6>, null, null],
    [null, null, null, <avaritia:resource:6>, <avaritia:resource:6>, <avaritia:resource:6>, null, null, null]
]);

// 三档润滑液配置（1=粗油，2=液态星能，3=液态魔力）
static LUBE_NAMES as string[int] = {
    1: "§6工业粗油",
    2: "§b液态星能",
    3: "§d魔导流体"
};
// 润滑类型 0 为无润滑。原始 float 数组避免关联数组查值时产生装箱的 Float。
static LUBE_POWER_MUL as float[] = [1.0f, 1.15f, 1.30f, 1.50f];
static LUBE_WEAR_MUL as float[] = [1.0f, 0.75f, 0.50f, 0.30f];

// ============================================================================
// 二、机器线程注册与仓缓存挂载
// ============================================================================
MachineModifier.setMaxThreads(TurbineConfig.MACHINE, 0);
MachineModifier.setInternalParallelism(TurbineConfig.MACHINE, 1);
MachineModifier.setMaxParallelism(TurbineConfig.MACHINE, 1);

MachineModifier.addCoreThread(TurbineConfig.MACHINE, FactoryRecipeThread.createCoreThread(TurbineConfig.T_INSTALL));
MachineModifier.addCoreThread(TurbineConfig.MACHINE, FactoryRecipeThread.createCoreThread(TurbineConfig.T_LUBE));
MachineModifier.addCoreThread(TurbineConfig.MACHINE, FactoryRecipeThread.createCoreThread(TurbineConfig.T_HP_STEAM));
MachineModifier.addCoreThread(TurbineConfig.MACHINE, FactoryRecipeThread.createCoreThread(TurbineConfig.T_LP_STEAM));

MMEvents.onStructureFormed(TurbineConfig.MACHINE, function(event as MachineStructureFormedEvent) {
    verxBusCache.cacheFromFormedEvent(event);
});

// ============================================================================
// 三、状态读写与发电/磨损物理计算
// ============================================================================
function tbReadInt(ctrl as IMachineController, key as string, defVal as int) as int {
    val raw = ctrl.customData.asMap()[key];
    return isNull(raw) ? defVal : raw.asInt();
}

function tbWriteInt(ctrl as IMachineController, key as string, value as int) as void {
    val data = ctrl.customData;
    data.asMap()[key] = (value as IData);
    ctrl.customData = data;
}

function tbClamp(v as int, lo as int, hi as int) as int {
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
}

function tbFindInputRotorDur(ctrl as IMachineController, rItem as IItemStack, defaultDur as int) as int {
    if (defaultDur <= 0) {
        return 0;
    }
    for pos in verxBusCache.getItemInputPositions(ctrl) {
        val handler = ctrl.world.getItemHandler(pos);
        if (!isNull(handler)) {
            var s = 0;
            val sz = handler.size;
            while (s < sz) {
                val st = handler.getStackInSlot(s);
                if (!isNull(st) && !st.isEmpty && st.definition.id == rItem.definition.id) {
                    if (st.hasTag && !isNull(st.tag.asMap()["verx_rotor_dur"])) {
                        return tbClamp(st.tag.asMap()["verx_rotor_dur"].asInt(), 1, defaultDur);
                    }
                    return defaultDur;
                }
                s += 1;
            }
        }
    }
    return defaultDur;
}

// 计算当前发电量（精确 RF/t，硬封顶 5 亿 RF/t）
function tbCalcCurrentRF(ctrl as IMachineController, isSuperheated as bool) as long {
    val tier = tbReadInt(ctrl, "tb_rotor_tier", 0);
    if (tier < 1 || tier > ROTOR_BASE_MRF.length) {
        return 0L;
    }
    val rpm = tbReadInt(ctrl, "tb_rpm", 0);
    val lubeType = tbReadInt(ctrl, "tb_lube_type", 0);
    val lubeAmt  = tbReadInt(ctrl, "tb_lube_amt", 0);

    val baseRF as double = (ROTOR_BASE_MRF[tier - 1] as double) * 1000000.0;
    // 转速效率：最低 15% 起步，满速 3600 RPM 为 100%
    val rpmFactor as double = 0.15 + 0.85 * ((rpm as double) / (TurbineConfig.MAX_RPM as double));
    val steamMul as double = isSuperheated ? 2.0 : 1.0;
    val resMul as double = rpm >= TurbineConfig.RESONANCE_RPM ? 1.25 : 1.0;
    var lubeMul as double = 1.0;
    if (lubeAmt >= TurbineConfig.LUBE_PER_CYCLE && lubeType > 0 && lubeType < LUBE_POWER_MUL.length) {
        lubeMul = LUBE_POWER_MUL[lubeType] as double;
    }

    val rawRF = (baseRF * rpmFactor * steamMul * resMul * lubeMul) as long;
    return rawRF > TurbineConfig.MAX_RF_PER_TICK ? TurbineConfig.MAX_RF_PER_TICK : rawRF;
}

// 消耗转子耐久与润滑液；耐久归零时自动报废转子
function tbApplyWearAndLube(ctrl as IMachineController, isSuperheated as bool) as void {
    val tier = tbReadInt(ctrl, "tb_rotor_tier", 0);
    if (tier < 1 || tier > ROTOR_MAX_DUR.length) return;

    val lubeType = tbReadInt(ctrl, "tb_lube_type", 0);
    val lubeAmt  = tbReadInt(ctrl, "tb_lube_amt", 0);
    var wearMul as float = 1.0f;

    if (lubeAmt >= TurbineConfig.LUBE_PER_CYCLE && lubeType > 0 && lubeType < LUBE_WEAR_MUL.length) {
        tbWriteInt(ctrl, "tb_lube_amt", lubeAmt - TurbineConfig.LUBE_PER_CYCLE);
        wearMul = LUBE_WEAR_MUL[lubeType];
        if (lubeAmt - TurbineConfig.LUBE_PER_CYCLE <= 0) {
            tbWriteInt(ctrl, "tb_lube_type", 0);
        }
    }

    val maxDur = ROTOR_MAX_DUR[tier - 1];
    if (maxDur <= 0) return; // 无限耐久转子免损耗

    // 过热蒸汽高负荷磨损 ×1.5
    val rawWear = (isSuperheated ? 15.0f : 10.0f) * wearMul;
    var dmg = (rawWear + 0.5f) as int;
    if (dmg < 1) dmg = 1;

    val curDur = tbReadInt(ctrl, "tb_rotor_dur", maxDur);
    val nextDur = curDur - dmg;
    if (nextDur <= 0) {
        tbWriteInt(ctrl, "tb_rotor_tier", 0);
        tbWriteInt(ctrl, "tb_rotor_dur", 0);
        tbWriteInt(ctrl, "tb_broken_alert", 10);
    } else {
        tbWriteInt(ctrl, "tb_rotor_dur", nextDur);
    }
}

function tbFormatRF(rf as long) as string {
    if (rf >= 100000000L) {
        val yi100 = (rf / 1000000L) as int;
        return "" + (yi100 / 100) + "." + ((yi100 % 100) < 10 ? "0" : "") + (yi100 % 100) + " 亿 RF/t";
    }
    if (rf >= 1000000L) {
        val m10 = (rf / 100000L) as int;
        return "" + (m10 / 10) + "." + (m10 % 10) + " M RF/t";
    }
    return "" + rf + " RF/t";
}

// ============================================================================
// 四、转速惯性心跳（每秒执行 1 次：停机惯性减速）
// ============================================================================
MMEvents.onMachinePostTick(TurbineConfig.MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote) {
        return;
    }
    val tick = ctrl.ticksExisted;
    val delivered = tbReadInt(ctrl, "tb_output_tick", -1) == tick ? tbReadInt(ctrl, "tb_delivered_rf", 0) : 0;
    if (tbReadInt(ctrl, "tb_output_rf", 0) != delivered) {
        tbWriteInt(ctrl, "tb_output_rf", delivered);
    }
    if (tick % 20 != 0) {
        return;
    }

    val rpm = tbReadInt(ctrl, "tb_rpm", 0);
    if (!ctrl.isWorking && rpm > 0) {
        tbWriteInt(ctrl, "tb_rpm", tbClamp(rpm - 180, 0, TurbineConfig.MAX_RPM));
    }
    val alert = tbReadInt(ctrl, "tb_broken_alert", 0);
    if (alert > 0) {
        tbWriteInt(ctrl, "tb_broken_alert", alert - 1);
    }
});

// ============================================================================
// 五、定制涡轮遥测 HUD（复用开发包 A 原生诊断与进度条）
// ============================================================================
MMEvents.onControllerGUIRender(TurbineConfig.MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val tier = tbReadInt(ctrl, "tb_rotor_tier", 0);
    val dur  = tbReadInt(ctrl, "tb_rotor_dur", 0);
    val rpm  = tbReadInt(ctrl, "tb_rpm", 0);
    val lubeType = tbReadInt(ctrl, "tb_lube_type", 0);
    val lubeAmt  = tbReadInt(ctrl, "tb_lube_amt", 0);
    val broken   = tbReadInt(ctrl, "tb_broken_alert", 0);

    val rpmPct = tbClamp(rpm * 100 / TurbineConfig.MAX_RPM, 0, 100);
    val lubePct = tbClamp(lubeAmt * 100 / TurbineConfig.LUBE_MAX, 0, 100);

    var rotorInfo = "§c未安装转子";
    if (tier >= 1 && tier <= ROTOR_NAMES.length) {
        val maxD = ROTOR_MAX_DUR[tier - 1];
        rotorInfo = ROTOR_NAMES[tier - 1] + (maxD <= 0 ? " §e[永不磨损]" : (" §8(" + (dur * 100 / maxD) + "%)"));
    }

    var lubeInfo = "§7无润滑 (×1.0)";
    if (lubeAmt > 0 && (LUBE_NAMES has lubeType)) {
        lubeInfo = LUBE_NAMES[lubeType] + " §7" + lubeAmt + "mB " + verxLib.makeProgressBar(lubePct, 6);
    }

    val hpStart = tbReadInt(ctrl, "tb_hp_start_tick", -100);
    val hpActive = ctrl.isWorking && ctrl.ticksExisted - hpStart <= 25 && ctrl.ticksExisted >= hpStart;
    var estRF = 0L;
    if (ctrl.isWorking) {
        val startEstimate = hpActive ? (tbReadInt(ctrl, "tb_hp_rf_100k", 0) as long) * 100000L : 0L;
        estRF = tbReadInt(ctrl, "tb_output_rf", startEstimate as int) as long;
    }

    var info as string[] = [
        "§8╔═══ §b§l超临界磁悬浮蒸汽涡轮 §8═══╗",
        "§7 ▸ 诊断状态: " + verxLib.diagnoseStatusLine(ctrl, true),
        "§7 ▸ 当前转子: " + rotorInfo,
        "§7 ▸ 转子转速: §e" + rpm + " RPM " + verxLib.makeProgressBar(rpmPct, 10) + (rpm >= TurbineConfig.RESONANCE_RPM ? " §6[共振×1.25]" : ""),
        "§7 ▸ 轴承润滑: " + lubeInfo,
        "§7 ▸ 当前发电: §a" + (tier > 0 ? tbFormatRF(estRF) : "§80 RF/t") + " §8(封顶 5.00 亿 RF/t)"
    ];
    if (broken > 0) {
        info += "§c ⚠ 转子耐久已耗尽并报废，请装入新转子！";
    }
    info += "§8╚══════════════════════════════╝";
    event.extraInfo = info;
});

// ============================================================================
// 六、核心线程 1：转子批量注册（安装 + 安全低速拆卸）
// ============================================================================
function registerRotorTier(idx as int) as void {
    val tierNum = idx + 1;
    val rItem = ROTOR_ITEMS[idx];
    val rName = ROTOR_NAMES[idx];
    val rBase = ROTOR_BASE_MRF[idx];
    val rDur  = ROTOR_MAX_DUR[idx];

    // 安装配方
    RecipeBuilder.newBuilder("tb_install_rotor_" + tierNum, TurbineConfig.MACHINE, 20, 10, false)
        .setThreadName(TurbineConfig.T_INSTALL)
        .setMaxThreads(1)
        .setParallelized(false)
        .addItemInput(rItem * 1)
        .addRecipeTooltip("§b【安装转子】" + rName)
        .addRecipeTooltip("§7基准发电：§e" + rBase + " M RF/t §7| 满配过热蒸汽最高：§a" + (rBase * 375 / 100 > 500 ? 500 : rBase * 375 / 100) + " M RF/t")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            if (tbReadInt(event.controller, "tb_rotor_tier", 0) != 0) {
                event.setFailed("转子仓已有转子，请先安全卸载");
            }
        })
        .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
            val initDur = tbFindInputRotorDur(event.controller, rItem, rDur);
            tbWriteInt(event.controller, "tb_install_dur_buf", initDur);
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            tbWriteInt(event.controller, "tb_rotor_tier", tierNum);
            tbWriteInt(event.controller, "tb_rotor_dur", rDur <= 0 ? 0 : tbReadInt(event.controller, "tb_install_dur_buf", rDur));
        })
        .build();

    // 低速安全拆卸配方（需投入 1 根木棍作为扳手触发，不消耗；且转速必须 < 600 RPM 防卡刷）
    RecipeBuilder.newBuilder("tb_unload_rotor_" + tierNum, TurbineConfig.MACHINE, 20, 5, false)
        .setThreadName(TurbineConfig.T_INSTALL)
        .setMaxThreads(1)
        .setParallelized(false)
        .addItemInput(<minecraft:stick> * 1).setChance(0.0)
        .addItemOutput(rItem * 1)
        .addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
            if (rDur <= 0) {
                return item;
            }
            val rem = tbClamp(tbReadInt(ctrl, "tb_unload_dur_buf", rDur), 1, rDur);
            if (rem >= rDur) {
                return item;
            }
            return item.withTag({verx_rotor_dur: rem}).withLore(["§7剩余耐久: §e" + rem + " §8/ §7" + rDur]);
        })
        .addRecipeTooltip("§e【安全卸载转子】" + rName)
        .addRecipeTooltip("§7放入木棍（不消耗）且转速低于 §b600 RPM §7时无损取回当前转子")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val ctrl = event.controller;
            if (tbReadInt(ctrl, "tb_rotor_tier", 0) != tierNum) {
                event.setFailed("当前安装的不是此型号转子");
                return;
            }
            if (tbReadInt(ctrl, "tb_rpm", 0) >= TurbineConfig.SAFE_UNLOAD_RPM) {
                event.setFailed("转速过高（≥600 RPM），请先断汽停机再拆卸");
            }
        })
        .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
            val ctrl = event.controller;
            val remDur = rDur <= 0 ? 0 : tbClamp(tbReadInt(ctrl, "tb_rotor_dur", rDur), 1, rDur);
            tbWriteInt(ctrl, "tb_unload_dur_buf", remDur);
            tbWriteInt(ctrl, "tb_rotor_tier", 0);
            tbWriteInt(ctrl, "tb_rotor_dur", 0);
        })
        .build();
}

var rIdx = 0;
while (rIdx < ROTOR_ITEMS.length) {
    registerRotorTier(rIdx);
    rIdx += 1;
}

// ============================================================================
// 七、核心线程 2：三档润滑液注入（切换更高等级自动替换油箱）
// ============================================================================
function registerLubeFill(id as string, lubeType as int, fluid as ILiquidStack, amount as int) as void {
    RecipeBuilder.newBuilder("tb_lube_" + id, TurbineConfig.MACHINE, 20, 5, false)
        .setThreadName(TurbineConfig.T_LUBE)
        .setMaxThreads(1)
        .setParallelized(false)
        .addFluidInput(fluid * amount)
        .addRecipeTooltip("§a【轴承润滑注入】" + LUBE_NAMES[lubeType])
        .addRecipeTooltip("§7发电倍率 §e×" + LUBE_POWER_MUL[lubeType] + " §7| 转子磨损 §b×" + LUBE_WEAR_MUL[lubeType])
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val curType = tbReadInt(event.controller, "tb_lube_type", 0);
            val curAmt  = tbReadInt(event.controller, "tb_lube_amt", 0);
            if (curType == lubeType && curAmt + amount > TurbineConfig.LUBE_MAX) {
                event.setFailed("润滑油箱已满");
            }
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            val ctrl = event.controller;
            val curType = tbReadInt(ctrl, "tb_lube_type", 0);
            val curAmt  = tbReadInt(ctrl, "tb_lube_amt", 0);
            if (curType == lubeType) {
                tbWriteInt(ctrl, "tb_lube_amt", tbClamp(curAmt + amount, 0, TurbineConfig.LUBE_MAX));
            } else {
                tbWriteInt(ctrl, "tb_lube_type", lubeType);
                tbWriteInt(ctrl, "tb_lube_amt", tbClamp(amount, 0, TurbineConfig.LUBE_MAX));
            }
        })
        .build();
}

registerLubeFill("oil",  1, <liquid:crude_oil>, 2000);
registerLubeFill("star", 2, <liquid:astralsorcery.liquidstarlight>, 2000);
registerLubeFill("mana", 3, <liquid:fluidedmana>, 2000);

// ============================================================================
// 八、核心线程 3 & 4：高压过热蒸汽缸（联动聚变主腔） + 低压普通蒸汽缸（冷凝闭环）
// ============================================================================
// 每次发电前按控制器本 tick 的剩余额度分配，覆盖任意启动顺序及重载。
function tbLimitTickOutput(event as FactoryRecipeTickEvent, isSuperheated as bool) as void {
    val ctrl = event.controller;
    if (tbReadInt(ctrl, "tb_rotor_tier", 0) <= 0) {
        event.setFailed(true, "请先在转子仓安装涡轮转子");
        return;
    }
    val tick = ctrl.ticksExisted;
    val sameTick = tbReadInt(ctrl, "tb_output_tick", -1) == tick;
    val reserved = sameTick ? (tbReadInt(ctrl, "tb_reserved_rf", 0) as long) : 0L;
    var budgetUsed = reserved;
    if (!isSuperheated) {
        for active in ctrl.activeRecipeList {
            if (active.registryName == "modularmachinery:tb_hp_superheated_steam" && active.tick < active.totalTick) {
                val hpRF = tbReadInt(ctrl, "tb_hp_requested_rf", tbCalcCurrentRF(ctrl, true) as int) as long;
                if (hpRF > budgetUsed) {
                    budgetUsed = hpRF;
                }
            }
        }
    }
    val requestKey = isSuperheated ? "tb_hp_requested_rf" : "tb_lp_requested_rf";
    val requested = tbReadInt(ctrl, requestKey, tbCalcCurrentRF(ctrl, isSuperheated) as int) as long;
    val headroom = TurbineConfig.MAX_RF_PER_TICK - budgetUsed;
    val limited = requested < headroom ? requested : headroom;
    // 32 RF 的整数倍在此功率范围内可经 MMCE 的 float 转换精确表示。
    val output = limited / 32L * 32L;
    val data = ctrl.customData;
    val state = data.asMap();
    state["tb_output_tick"] = tick as IData;
    state["tb_reserved_rf"] = ((reserved + output) as int) as IData;
    state["tb_pending_rf"] = (output as int) as IData;
    if (!sameTick) {
        state["tb_delivered_rf"] = 0 as IData;
    }
    ctrl.customData = data;

    val key = isSuperheated ? "tb_hp_rf_scale" : "tb_lp_rf_scale";
    val offset = (output - TurbineConfig.BASE_RF_UNIT) as float;
    event.factoryRecipeThread.addModifier(
        key,
        RecipeModifierBuilder.create("modularmachinery:energy", "output", offset, 0, false).build()
    );
}

function tbRecordTickOutput(ctrl as IMachineController) as void {
    val delivered = tbReadInt(ctrl, "tb_delivered_rf", 0);
    tbWriteInt(ctrl, "tb_delivered_rf", delivered + tbReadInt(ctrl, "tb_pending_rf", 0));
}

// 高压缸：直吃聚变堆主发电腔产出的 4,000 mB/s 过热蒸汽 → 发电 ×2.0，排出 4,000 mB/s 普通蒸汽
RecipeBuilder.newBuilder("tb_hp_superheated_steam", TurbineConfig.MACHINE, 20, 10, false)
    .setThreadName(TurbineConfig.T_HP_STEAM)
    .setMaxThreads(1)
    .setParallelized(false)
    .addFluidInput(<liquid:ic2superheated_steam> * 4000)
    .addFluidOutput(<liquid:steam> * 4000)
    .addEnergyPerTickOutput(TurbineConfig.BASE_RF_UNIT)
    .addRecipeTooltip("§6【高压超临界缸 · 聚变堆直连】")
    .addRecipeTooltip("§7消耗 4,000 mB/s 过热蒸汽（完美匹配磁约束聚变堆主腔产出），发电倍率 §e×2.0")
    .addRecipeTooltip("§7降温排出 4,000 mB/s 普通蒸汽，可串接低压缸或二号涡轮实现二次余热发电！")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (tbReadInt(event.controller, "tb_rotor_tier", 0) <= 0) {
            event.setFailed("请先在转子仓安装涡轮转子");
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        val rf = tbCalcCurrentRF(event.controller, true);
        tbWriteInt(event.controller, "tb_hp_rf_100k", (rf / 100000L) as int);
        tbWriteInt(event.controller, "tb_hp_start_tick", event.controller.ticksExisted);
        tbWriteInt(event.controller, "tb_hp_requested_rf", rf as int);
        val mult = (rf as float) / (TurbineConfig.BASE_RF_UNIT as float);
        event.factoryRecipeThread.addModifier(
            "tb_hp_rf_scale",
            RecipeModifierBuilder.create("modularmachinery:energy", "output", mult, 1, false).build()
        );
    })
    .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
        tbLimitTickOutput(event, true);
    })
    .addFactoryPostTickHandler(function(event as FactoryRecipeTickEvent) {
        tbRecordTickOutput(event.controller);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        tbWriteInt(ctrl, "tb_last_hp", 1);
        tbWriteInt(ctrl, "tb_rpm", tbClamp(tbReadInt(ctrl, "tb_rpm", 0) + 240, 0, TurbineConfig.MAX_RPM));
        tbApplyWearAndLube(ctrl, true);
    })
    .build();

// 低压缸：吃 8,000 mB/s 普通蒸汽（匹配聚变水冷模式或高压缸尾气）→ 发电 ×1.0，冷凝回收 4,000 mB/s 水
RecipeBuilder.newBuilder("tb_lp_steam", TurbineConfig.MACHINE, 20, 8, false)
    .setThreadName(TurbineConfig.T_LP_STEAM)
    .setMaxThreads(1)
    .setParallelized(false)
    .addFluidInput(<liquid:steam> * 8000)
    .addFluidOutput(<liquid:water> * 4000)
    .addEnergyPerTickOutput(TurbineConfig.BASE_RF_UNIT)
    .addRecipeTooltip("§3【低压冷凝缸 · 闭环回水】")
    .addRecipeTooltip("§7消耗 8,000 mB/s 普通蒸汽（匹配聚变堆水冷产出），发电倍率 §b×1.0")
    .addRecipeTooltip("§7冷凝回收 4,000 mB/s 水，可直接回输聚变堆水冷端口形成零耗水闭环")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (tbReadInt(event.controller, "tb_rotor_tier", 0) <= 0) {
            event.setFailed("请先在转子仓安装涡轮转子");
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        val ctrl = event.controller;
        var lpRF = tbCalcCurrentRF(ctrl, false);
        tbWriteInt(ctrl, "tb_lp_requested_rf", lpRF as int);
        val hpStart = tbReadInt(ctrl, "tb_hp_start_tick", -100);
        if (ctrl.ticksExisted - hpStart <= 25 && ctrl.ticksExisted >= hpStart) {
            val hpRF = (tbReadInt(ctrl, "tb_hp_rf_100k", 0) as long) * 100000L;
            val headroom = TurbineConfig.MAX_RF_PER_TICK - hpRF;
            if (lpRF > headroom) {
                lpRF = headroom > 0L ? headroom : 0L;
            }
        }
        val mult = (lpRF as float) / (TurbineConfig.BASE_RF_UNIT as float);
        event.factoryRecipeThread.addModifier(
            "tb_lp_rf_scale",
            RecipeModifierBuilder.create("modularmachinery:energy", "output", mult, 1, false).build()
        );
    })
    .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
        tbLimitTickOutput(event, false);
    })
    .addFactoryPostTickHandler(function(event as FactoryRecipeTickEvent) {
        tbRecordTickOutput(event.controller);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        tbWriteInt(ctrl, "tb_last_hp", 0);
        tbWriteInt(ctrl, "tb_rpm", tbClamp(tbReadInt(ctrl, "tb_rpm", 0) + 150, 0, TurbineConfig.MAX_RPM));
        tbApplyWearAndLube(ctrl, false);
    })
    .build();
