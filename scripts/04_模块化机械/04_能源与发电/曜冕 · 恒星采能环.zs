// ============================================================================
// 《科技之境 - VerX》虚拟太阳能阵列（曜冕 · 恒星采能环 MK I ~ MK V）
// 定位：以 1 台多方块结构替代成百上千个太阳能方块实体，彻底消除太阳能卡顿。
// 结构复用：MK I ~ MK V 共享完全相同的多方块结构，仅替换控制器方块即可升级装机上限！
//   - MK I   (heliostat_stellar_collector)     : 16  台上限
//   - MK II  (heliostat_stellar_collector_mk2) : 32 台上限
//   - MK III (heliostat_stellar_collector_mk3) : 128 台上限
//   - MK IV  (heliostat_stellar_collector_mk4) : 512 台上限
//   - MK V   (heliostat_stellar_collector_mk5) : 1024 台上限
// 平衡机制：
//   - 基础 100% 全天候等值发电（1 EU = 4 FE），不受昼夜/阴雨衰减
//   - 通入凛冰流体 <liquid:cryotheum> 自动无缝切换 120% 冷却超频模式，断液平滑回落 100%
//   - [平衡调整 2026-12-03] 凛冰单张消耗 ×2：T1~T6 = 4 / 10 / 30 / 80 / 200 / 500 mB/t
//   - 智能数据接口 mode=0 正常收录与发电；mode=1~6 无损取出对应 T1~T6 太阳能板（先扣数后输出，防刷）
//   - 不接入加速火把升级，杜绝白嫖倍速刷电
// 注意：本文件注册事件处理器，不加 #loader reloadable，改动后需重启生效。
// ============================================================================

import crafttweaker.item.IItemStack;
import mods.jei.JEI;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.Sync;
import native.hellfirepvp.modularmachinery.common.lib.ComponentTypesMM;
import native.hellfirepvp.modularmachinery.common.machine.IOType;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;
import native.hellfirepvp.modularmachinery.common.util.ItemUtils;
import native.net.minecraft.nbt.NBTTagCompound;
import native.net.minecraftforge.items.IItemHandlerModifiable;

// ===================== 控制器本体与逐级升级配方 =====================

// MK I（16 台上限）：中期 T2 质子阶段即可制作，引导尽早替代实体太阳能板
recipes.remove(<modularmachinery:heliostat_stellar_collector_factory_controller>);
recipes.addShaped("verx_vsolar_mk1_ctrl", <modularmachinery:heliostat_stellar_collector_factory_controller> * 1, [
    [<super_solar_panels:crafting:17>, <modularmachinery:blockenergyoutputhatch:5>, <super_solar_panels:crafting:17>],
    [<mets:super_circuit>, <contenttweaker:meng_hexin>, <mets:super_circuit>],
    [<super_solar_panels:crafting:17>, <modularmachinery:blockenergyoutputhatch:5>, <super_solar_panels:crafting:17>]
]);

// MK II（32 台上限）：MK I 控制器 + 奇异核心 + 科技金卡
recipes.remove(<modularmachinery:heliostat_stellar_collector_mk2_factory_controller>);
recipes.addShaped("verx_vsolar_mk2_ctrl", <modularmachinery:heliostat_stellar_collector_mk2_factory_controller> * 1, [
    [<super_solar_panels:crafting:21>, <contenttweaker:meng_kp1>, <super_solar_panels:crafting:21>],
    [<mets:living_circuit>, <modularmachinery:heliostat_stellar_collector_factory_controller>, <mets:living_circuit>],
    [<super_solar_panels:crafting:21>, <contenttweaker:meng_kp1>, <super_solar_panels:crafting:21>]
]);

// MK III（128 台上限）：MK II 控制器 + 管理员核心 + 物质能量 + 终极能源输出仓
recipes.remove(<modularmachinery:heliostat_stellar_collector_mk3_factory_controller>);
recipes.addShaped("verx_vsolar_mk3_ctrl", <modularmachinery:heliostat_stellar_collector_mk3_factory_controller> * 1, [
    [<custommc:item498>, <super_solar_panels:crafting:35>, <custommc:item498>],
    [<modularmachinery:blockenergyoutputhatch:7>, <modularmachinery:heliostat_stellar_collector_mk2_factory_controller>, <modularmachinery:blockenergyoutputhatch:7>],
    [<custommc:item498>, <super_solar_panels:crafting:35>, <custommc:item498>]
]);

// MK IV（512 台上限）：极限工作台，以 MK III 控制器为核心升级
recipes.remove(<modularmachinery:heliostat_stellar_collector_mk4_factory_controller>);
mods.avaritia.ExtremeCrafting.addShaped("verx_vsolar_mk4_ctrl", <modularmachinery:heliostat_stellar_collector_mk4_factory_controller> * 1, [
    [<avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>],
    [<avaritia:block_resource:0>, <custommc:item498>, <custommc:item498>, null, null, null, <custommc:item498>, <custommc:item498>, <avaritia:block_resource:0>],
    [<avaritia:block_resource:0>, <custommc:item498>, <super_solar_panels:crafting:35>, <custommc:item499>, <custommc:item499>, <custommc:item499>, <super_solar_panels:crafting:35>, <custommc:item498>, <avaritia:block_resource:0>],
    [<super_solar_panels:crafting:29>, null, <custommc:item499>, <avaritia:resource:5>, <modularmachinery:blockenergyoutputhatch:7>, <avaritia:resource:5>, <custommc:item499>, null, <super_solar_panels:crafting:29>],
    [<super_solar_panels:crafting:29>, null, <custommc:item499>, <modularmachinery:blockenergyoutputhatch:7>, <modularmachinery:heliostat_stellar_collector_mk3_factory_controller>, <modularmachinery:blockenergyoutputhatch:7>, <custommc:item499>, null, <super_solar_panels:crafting:29>],
    [<super_solar_panels:crafting:29>, null, <custommc:item499>, <avaritia:resource:5>, <modularmachinery:blockenergyoutputhatch:7>, <avaritia:resource:5>, <custommc:item499>, null, <super_solar_panels:crafting:29>],
    [<avaritia:block_resource:0>, <custommc:item498>, <super_solar_panels:crafting:35>, <custommc:item499>, <custommc:item499>, <custommc:item499>, <super_solar_panels:crafting:35>, <custommc:item498>, <avaritia:block_resource:0>],
    [<avaritia:block_resource:0>, <custommc:item498>, <custommc:item498>, null, null, null, <custommc:item498>, <custommc:item498>, <avaritia:block_resource:0>],
    [<avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>]
]);

// MK V（1024 台上限）：终局极限工作台，以 MK IV 控制器为核心升级
recipes.remove(<modularmachinery:heliostat_stellar_collector_mk5_factory_controller>);
mods.avaritia.ExtremeCrafting.addShaped("verx_vsolar_mk5_ctrl", <modularmachinery:heliostat_stellar_collector_mk5_factory_controller> * 1, [
    [<avaritia:resource:6>, <mets:field_generator>, <mets:field_generator>, <super_solar_panels:crafting:30>, <super_solar_panels:crafting:30>, <super_solar_panels:crafting:30>, <mets:field_generator>, <mets:field_generator>, <avaritia:resource:6>],
    [<mets:field_generator>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, null, null, null, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <mets:field_generator>],
    [<mets:field_generator>, <super_solar_panels:crafting:29>, <avaritia:resource:6>, <custommc:item499>, <custommc:item499>, <custommc:item499>, <avaritia:resource:6>, <super_solar_panels:crafting:29>, <mets:field_generator>],
    [<super_solar_panels:crafting:30>, null, <custommc:item499>, <avaritia:resource:5>, <avaritia:resource:6>, <avaritia:resource:5>, <custommc:item499>, null, <super_solar_panels:crafting:30>],
    [<super_solar_panels:crafting:30>, null, <custommc:item499>, <avaritia:resource:6>, <modularmachinery:heliostat_stellar_collector_mk4_factory_controller>, <avaritia:resource:6>, <custommc:item499>, null, <super_solar_panels:crafting:30>],
    [<super_solar_panels:crafting:30>, null, <custommc:item499>, <avaritia:resource:5>, <avaritia:resource:6>, <avaritia:resource:5>, <custommc:item499>, null, <super_solar_panels:crafting:30>],
    [<mets:field_generator>, <super_solar_panels:crafting:29>, <avaritia:resource:6>, <custommc:item499>, <custommc:item499>, <custommc:item499>, <avaritia:resource:6>, <super_solar_panels:crafting:29>, <mets:field_generator>],
    [<mets:field_generator>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, null, null, null, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <mets:field_generator>],
    [<avaritia:resource:6>, <mets:field_generator>, <mets:field_generator>, <super_solar_panels:crafting:30>, <super_solar_panels:crafting:30>, <super_solar_panels:crafting:30>, <mets:field_generator>, <mets:field_generator>, <avaritia:resource:6>]
]);

// ===================== 内部工具函数（全部使用 long 防止高阶溢出） =====================

function vsolarGetCount(ctrl as IMachineController, key as string) as int {
    val map = ctrl.customData.asMap();
    if (isNull(map[key])) {
        return 0;
    }
    val v = map[key].asInt();
    return v < 0 ? 0 : v;
}

function vsolarTotalInstalled(ctrl as IMachineController) as int {
    return vsolarGetCount(ctrl, "vs1")
         + vsolarGetCount(ctrl, "vs2")
         + vsolarGetCount(ctrl, "vs3")
         + vsolarGetCount(ctrl, "vs4")
         + vsolarGetCount(ctrl, "vs5")
         + vsolarGetCount(ctrl, "vs6");
}

function vsolarAddCount(ctrl as IMachineController, key as string, delta as int) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    var cur = 0;
    if (!isNull(map[key])) {
        cur = map[key].asInt();
    }
    var next = cur + delta;
    if (next < 0) {
        next = 0;
    }
    map[key] = next;
    ctrl.customData = data;
    if (ctrl instanceof TileMultiblockMachineController) {
        (ctrl as TileMultiblockMachineController).markForUpdateSync();
    }
}

// 主线程内原子批量转账：单次最多 64 张，返回真实转移数量（物品仓与物品流体混合仓均支持）。
function vsolarTransferBatch(tile as TileMultiblockMachineController, item as IItemStack, maxCount as int, direction as IOType) as int {
    if (maxCount <= 0) { return 0; }
    val limit = maxCount > 64 ? 64 : maxCount;
    var moved = 0;
    for group in tile.getFoundComponents().values {
        for componentTile, processing in group {
            if (moved >= limit) { return moved; }
            if (componentTile.isInvalid()) { continue; }
            val component = processing.getComponent();
            val componentType = component.getComponentType();
            if (component.getIOType() != direction
                || (componentType != ComponentTypesMM.COMPONENT_ITEM && componentType != ComponentTypesMM.COMPONENT_ITEM_FLUID_GAS)) {
                continue;
            }
            val provided = processing.getProvidedComponent();
            if (isNull(provided) || !(provided instanceof IItemHandlerModifiable)) { continue; }
            val handler = provided as IItemHandlerModifiable;
            val stack = ItemUtils.copyStackWithSize(item.native, limit - moved);
            if (direction == IOType.OUTPUT) {
                moved += ItemUtils.insertAll(stack, handler, limit - moved);
            } else {
                moved += ItemUtils.consumeAll(handler, stack, null as NBTTagCompound);
            }
        }
    }
    return moved;
}

function vsolarGetMode(ctrl as IMachineController) as int {
    val iface = ctrl.getSmartInterfaceData("mode");
    if (isNull(iface)) {
        return 0;
    }
    return iface.value as int;
}

// 格式化超大 long 数值（支持 K / M / G / T，避免 32 位 int 溢出）
function vsolarFormatEnergy(valNum as long) as string {
    val K = 1000 as long;
    val M = 1000000 as long;
    val G = 1000000000 as long;
    val T = 1000000000000 as long;
    if (valNum >= T) {
        val whole = valNum / T;
        val dec = (valNum % T) / (10000000000 as long);
        if (dec < 10) { return "" + whole + ".0" + dec + " T"; }
        return "" + whole + "." + dec + " T";
    }
    if (valNum >= G) {
        val whole = valNum / G;
        val dec = (valNum % G) / (10000000 as long);
        if (dec < 10) { return "" + whole + ".0" + dec + " G"; }
        return "" + whole + "." + dec + " G";
    }
    if (valNum >= M) {
        val whole = valNum / M;
        val dec = (valNum % M) / (10000 as long);
        if (dec < 10) { return "" + whole + ".0" + dec + " M"; }
        return "" + whole + "." + dec + " M";
    }
    if (valNum >= K) {
        val whole = valNum / K;
        val dec = (valNum % K) / (10 as long);
        if (dec < 10) { return "" + whole + ".0" + dec + " K"; }
        return "" + whole + "." + dec + " K";
    }
    return "" + valNum + " ";
}

// 注册单档太阳能的「并行收录 + 并行安全取出 + 普通/超频双发电配方」
function registerSolarTier(
    machineId as string,
    tier as int,
    key as string,
    tierLabel as string,
    threadName as string,
    solarItem as IItemStack,
    euPerPanel as int,
    feNormal as int,
    feOverclock as int,
    coolantPerTick as int,
    maxPanels as int,
    loadJei as bool
) as void {
    // 1. 并行收录（原生并行关闭；完成期主线程原子批量入账，最高 64 张/次，绝不超容吞板）
    RecipeBuilder.newBuilder(machineId + "_absorb_t" + tier, machineId, 2, 5)
        .setLoadJEI(loadJei)
        .addItemInput(solarItem * 1)
        .setParallelized(false)
        .setMaxThreads(1)
        .setThreadName("§a§l阵列收录与卸载")
        .addItemModifier(function(ctrl as IMachineController, stack as IItemStack) as IItemStack {
            return null;
        })
        .addRecipeTooltip("§a并行收录：§f投入 " + tierLabel + " §7转为虚拟太阳能（完成期批量原子收录）")
        .addRecipeTooltip("§7单张产能：§e" + euPerPanel + " EU/t §8(§b" + feNormal + " FE/t§8)")
        .addRecipeTooltip("§7需智能数据接口 mode = §a0")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            if (vsolarGetMode(event.controller) != 0) {
                event.setFailed("§c当前为提取模式，请将数据接口设为 0 以收录！");
                return;
            }
            if (maxPanels - vsolarTotalInstalled(event.controller) <= 0) {
                event.setFailed("§c阵列容量已满（上限 " + maxPanels + " 台），请先取出低阶或升级控制器！");
            }
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            if (vsolarGetMode(event.controller) != 0) {
                event.setFailed(true, "§c当前为提取模式，已停止收录");
            }
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            val ctrl = event.controller;
            val tile = ctrl as TileMultiblockMachineController;
            Sync.addSyncTask(function() {
                if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote || vsolarGetMode(ctrl) != 0) { return; }
                val rem = maxPanels - vsolarTotalInstalled(ctrl);
                if (rem <= 0) { return; }
                val moved = vsolarTransferBatch(tile, solarItem, rem, IOType.INPUT);
                if (moved <= 0) { return; }
                vsolarAddCount(ctrl, key, moved);
            });
        })
        .build();

    // 2. 并行无损取出（原生并行关闭；完成期主线程原子批量弹出，真吐几张扣几张）
    RecipeBuilder.newBuilder(machineId + "_extract_t" + tier, machineId, 2, 5)
        .setLoadJEI(loadJei)
        .addItemOutput(solarItem * 1)
        .setParallelized(false)
        .setMaxThreads(1)
        .setThreadName("§a§l阵列收录与卸载")
        .addItemModifier(function(ctrl as IMachineController, stack as IItemStack) as IItemStack {
            return null;
        })
        .addRecipeTooltip("§e并行卸载：§f无损取出 " + tierLabel + " §7（完成期批量原子弹出）")
        .addRecipeTooltip("§7需将智能数据接口设为 §e" + tier + " §7并留出输出总线空间")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            if (vsolarGetMode(event.controller) != tier) {
                event.setFailed("§7需将数据接口设为 " + tier + " 才可取出 " + tierLabel);
                return;
            }
            if (vsolarGetCount(event.controller, key) <= 0) {
                event.setFailed("§c尚未收录 " + tierLabel);
            }
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            if (vsolarGetMode(event.controller) != tier) {
                event.setFailed(true, "§7提取模式已切换，已停止卸载");
            }
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            val ctrl = event.controller;
            val tile = ctrl as TileMultiblockMachineController;
            Sync.addSyncTask(function() {
                if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote || vsolarGetMode(ctrl) != tier) { return; }
                val cnt = vsolarGetCount(ctrl, key);
                if (cnt <= 0) { return; }
                val moved = vsolarTransferBatch(tile, solarItem, cnt, IOType.OUTPUT);
                if (moved <= 0) { return; }
                vsolarAddCount(ctrl, key, -moved);
            });
        })
        .build();

    // 3a. 冷却超频虚拟发电（120%，优先级 10：通入极寒之凛冰自动开启，断液自动回落普通模式）
    RecipeBuilder.newBuilder(machineId + "_gen_t" + tier + "_oc", machineId, 20, 10)
        .setLoadJEI(loadJei)
        .addFluidPerTickInput(<liquid:cryotheum> * coolantPerTick)
        .addEnergyPerTickOutput(feOverclock)
        .setParallelized(true)
        .setMaxThreads(1)
        .setThreadName(threadName)
        .addRecipeTooltip("§b⚡ 凛冰超频发电（120%）：§f" + tierLabel)
        .addRecipeTooltip("§7单张输出：§b" + feOverclock + " FE/t §7| 冷却消耗：§3" + coolantPerTick + " mB/t 极寒之凛冰")
        .addRecipeTooltip("§7自动按已收录数量并行放大；断液时无缝回落 100% 普通模式")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val cnt = vsolarGetCount(event.controller, key);
            if (cnt <= 0) {
                event.setFailed("§7尚未收录 " + tierLabel);
                return;
            }
            verxParallel.syncRecipeLimit(event.activeRecipe, cnt);
        })
        .build();

    // 3b. 标准虚拟发电（100%，优先级 0：零消耗全天候稳定产能）
    RecipeBuilder.newBuilder(machineId + "_gen_t" + tier + "_base", machineId, 20, 0)
        .setLoadJEI(loadJei)
        .addEnergyPerTickOutput(feNormal)
        .setParallelized(true)
        .setMaxThreads(1)
        .setThreadName(threadName)
        .addRecipeTooltip("§a☀ 标准虚拟发电（100%）：§f" + tierLabel)
        .addRecipeTooltip("§7单张输出：§a" + feNormal + " FE/t §8(§e" + euPerPanel + " EU/t§8) §7| 零维护消耗")
        .addRecipeTooltip("§7全天候满载输出，自动按已收录数量并行放大")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val cnt = vsolarGetCount(event.controller, key);
            if (cnt <= 0) {
                event.setFailed("§7尚未收录 " + tierLabel);
                return;
            }
            verxParallel.syncRecipeLimit(event.activeRecipe, cnt);
        })
        .build();
}

// 为指定型号（MK I ~ MK V）完整注册线程、数据接口、6 档配方与实时 HUD
function registerVirtualSolarMachine(machineId as string, displayName as string, maxPanels as int, loadJei as bool) as void {
    MachineModifier.setMaxThreads(machineId, 8);
    MachineModifier.setInternalParallelism(machineId, maxPanels);
    MachineModifier.setMaxParallelism(machineId, maxPanels);

    // 7 条专属核心线程；「阵列收录与卸载」显式绑定全部 12 条收录/提取配方
    var ioThread = FactoryRecipeThread.createCoreThread("§a§l阵列收录与卸载");
    var ioIdx = 1;
    while (ioIdx <= 6) {
        ioThread = ioThread.addRecipe(machineId + "_absorb_t" + ioIdx);
        ioThread = ioThread.addRecipe(machineId + "_extract_t" + ioIdx);
        ioIdx += 1;
    }
    MachineModifier.addCoreThread(machineId, ioThread);
    MachineModifier.addCoreThread(machineId, FactoryRecipeThread.createCoreThread("§7§l光谱虚拟阵列"));
    MachineModifier.addCoreThread(machineId, FactoryRecipeThread.createCoreThread("§b§l质子虚拟阵列"));
    MachineModifier.addCoreThread(machineId, FactoryRecipeThread.createCoreThread("§9§l奇异虚拟阵列"));
    MachineModifier.addCoreThread(machineId, FactoryRecipeThread.createCoreThread("§c§l管理员虚拟阵列"));
    MachineModifier.addCoreThread(machineId, FactoryRecipeThread.createCoreThread("§e§l光子虚拟阵列"));
    MachineModifier.addCoreThread(machineId, FactoryRecipeThread.createCoreThread("§5§l中子虚拟阵列"));

    // 智能数据接口：0 = 收录与发电，1~6 = 无损取出 T1~T6
    MachineModifier.addSmartInterfaceType(machineId,
        SmartInterfaceType.create("mode", 0)
            .setHeaderInfo("§e虚拟太阳能阵列控制")
            .setValueInfo("当前指令 §b%.0f")
            .setFooterInfo("§70=收录与发电 | 1光谱 2质子 3奇异 4管理 5光子 6中子")
            .setJeiTooltip("阵列模式 §b%.0f", 1)
            .setNotEqualMessage("§c当前模式不匹配！")
    );

    // 注册 6 档太阳能（T1 光谱 ~ T6 中子）
    registerSolarTier(machineId, 1, "vs1", "§7光谱太阳能", "§7§l光谱虚拟阵列", <super_solar_panels:machines:5>,  8192,      32768,      39322,      4,     maxPanels, loadJei);
    registerSolarTier(machineId, 2, "vs2", "§b质子太阳能", "§b§l质子虚拟阵列", <super_solar_panels:machines:11>, 187500,    750000,     900000,     10,    maxPanels, loadJei);
    registerSolarTier(machineId, 3, "vs3", "§9奇异太阳能", "§9§l奇异虚拟阵列", <super_solar_panels:machines:6>,  1000000,   4000000,    4800000,    30,    maxPanels, loadJei);
    registerSolarTier(machineId, 4, "vs4", "§c管理太阳能", "§c§l管理员虚拟阵列", <super_solar_panels:machines:7>,  5000000,   20000000,   24000000,   80,    maxPanels, loadJei);
    registerSolarTier(machineId, 5, "vs5", "§e光子太阳能", "§e§l光子虚拟阵列", <super_solar_panels:machines:8>,  25000000,  100000000,  120000000,  200,   maxPanels, loadJei);
    registerSolarTier(machineId, 6, "vs6", "§5中子太阳能", "§5§l中子虚拟阵列", <super_solar_panels:machines:9>,  275000000, 1100000000, 1320000000, 500,   maxPanels, loadJei);

    // 实时 VerX 科技风 HUD
    MMEvents.onControllerGUIRender(machineId, function(event as ControllerGUIRenderEvent) {
        val ctrl = event.controller;
        val s1 = vsolarGetCount(ctrl, "vs1");
        val s2 = vsolarGetCount(ctrl, "vs2");
        val s3 = vsolarGetCount(ctrl, "vs3");
        val s4 = vsolarGetCount(ctrl, "vs4");
        val s5 = vsolarGetCount(ctrl, "vs5");
        val s6 = vsolarGetCount(ctrl, "vs6");
        val total = s1 + s2 + s3 + s4 + s5 + s6;
        val pct = maxPanels > 0 ? (total * 100 / maxPanels) : 0;

        val euTotal as long = (s1 as long) * (8192 as long)
                            + (s2 as long) * (187500 as long)
                            + (s3 as long) * (1000000 as long)
                            + (s4 as long) * (5000000 as long)
                            + (s5 as long) * (25000000 as long)
                            + (s6 as long) * (275000000 as long);
        val feBase as long = euTotal * (4 as long);
        val feOc as long = feBase * (120 as long) / (100 as long);

        val mode = vsolarGetMode(ctrl);
        var modeText = "§a收录与发电 §8(通入凛冰自动120%超频)";
        if (mode >= 1 && mode <= 6) {
            val tierNames = ["光谱", "质子", "奇异", "管理", "光子", "中子"] as string[];
            modeText = "§e无损提取模式 -> 取出 " + tierNames[mode - 1] + " 太阳能";
        }

        var info as string[] = [];
        info += "§8╔════ " + displayName + " §8════╗";
        info += "§7 ▸ 运行指令: " + modeText;
        info += "§7 ▸ 已替代实体: §e" + total + "§7/§a" + maxPanels + " 台 " + verxLib.makeProgressBar(pct, 10);
        info += "§7 ▸ 装机分布: §7光谱:§f" + s1 + " §b质子:§f" + s2 + " §9奇异:§f" + s3 + " §c管理:§f" + s4 + " §e光子:§f" + s5 + " §5中子:§f" + s6;
        info += "§7 ▸ 虚拟基准: §e" + vsolarFormatEnergy(euTotal) + "EU/t §8(§a" + vsolarFormatEnergy(feBase) + "FE/t§8)";
        info += "§7 ▸ 凛冰超频: §b" + vsolarFormatEnergy(feOc) + "FE/t §8(×1.20)";
        info += "§8╚══════════════════════════════╝";
        event.extraInfo = info;
    });
}

// ===================== 批量注册 MK I ~ MK V（完全复用同一套结构） =====================
registerVirtualSolarMachine("heliostat_stellar_collector",     "§e§l曜冕 · 恒星采能环 MK I",   16, true);
registerVirtualSolarMachine("heliostat_stellar_collector_mk2", "§b§l曜冕 · 恒星采能环 MK II",  32, false);
registerVirtualSolarMachine("heliostat_stellar_collector_mk3", "§d§l曜冕 · 恒星采能环 MK III", 128, false);
registerVirtualSolarMachine("heliostat_stellar_collector_mk4", "§6§l曜冕 · 恒星采能环 MK IV",  512, false);
registerVirtualSolarMachine("heliostat_stellar_collector_mk5", "§c§l曜冕 · 恒星采能环 MK V",   1024, false);

// 仅保留 MK I 的 JEI 配方页，禁用 MK II ~ MK V 的 4 个重复 JEI 配方分类（控制器合成配方仍可在 JEI 正常查看）
JEI.hideCategory("modularmachinery.recipes.heliostat_stellar_collector_mk2");
JEI.hideCategory("modularmachinery.recipes.heliostat_stellar_collector_mk3");
JEI.hideCategory("modularmachinery.recipes.heliostat_stellar_collector_mk4");
JEI.hideCategory("modularmachinery.recipes.heliostat_stellar_collector_mk5");
