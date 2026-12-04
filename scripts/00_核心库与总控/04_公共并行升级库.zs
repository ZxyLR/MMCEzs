#priority 15000
#loader crafttweaker reloadable

import crafttweaker.data.IData;
import crafttweaker.item.IItemStack;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.SmartInterfaceUpdateEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.Sync;
import native.hellfirepvp.modularmachinery.common.lib.ComponentTypesMM;
import native.hellfirepvp.modularmachinery.common.machine.IOType;
import native.hellfirepvp.modularmachinery.common.tiles.TileFactoryController;
import native.hellfirepvp.modularmachinery.common.tiles.TileSmartInterface;
import native.hellfirepvp.modularmachinery.common.util.ItemUtils;
import native.net.minecraft.nbt.NBTTagCompound;
import native.net.minecraftforge.items.IItemHandlerModifiable;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;

// VerX 公共并行升级库 v2.3.2（MMCE 2.3.2 · 全包 GUI 退回开关）
// 容量按 MMCE 的规则共享：每个配方线程的基础 1 并行不占用额外并行池。
// 接入前必须迁移该机器的全部可并行生产配方、旧安装线程和 HUD。
// 原生内部并行保持基础值。虚拟升级由本库分配，避免遗漏的配方继承整机硬上限。
// v2.3 新增：
//   - 独立「并行拆卸」单线程 + 开关 parallel_refund（0=正常安装，1=按 512->4 每秒无损退回 1 个）
//   - 同时支持实体智数接口（SmartInterface）与 MMCEGuiExt GUI 滑块/按钮写入 customData["parallel_refund"]
//   - 仅退回新库分阶账本 _p0~_p4，不退回老存档 legacyKey，杜绝退错物品或刷物

zenClass VerxParallelLib {
    var prefixMap as string[string] = {};
    var legacyKeyMap as string[string] = {};
    var legacyPerMap as int[string] = {};
    var baseMap as int[string] = {};
    var maxMap as int[string] = {};

    zenConstructor() {}

    function register(machineId as string, prefix as string, legacyKey as string, legacyPer as int, baseP as int, maxP as int) as void {
        val safeBase = baseP < 1 ? 1 : baseP;
        prefixMap[machineId] = prefix;
        legacyKeyMap[machineId] = legacyKey;
        legacyPerMap[machineId] = legacyPer < 0 ? 0 : legacyPer;
        baseMap[machineId] = safeBase;
        maxMap[machineId] = maxP < safeBase ? safeBase : maxP;
    }

    function isRegistered(machineId as string) as bool {
        return !isNull(prefixMap[machineId]);
    }

    function isFactoryController(ctrl as IMachineController) as bool {
        return verxLib.isFactoryCtrl(ctrl);
    }

    function isRefundMode(ctrl as IMachineController) as bool {
        if (isNull(ctrl)) { return false; }
        return isRefundModeFromMap(ctrl, ctrl.customData.asMap());
    }

    // 与 MMCEGuiExt 滑块一致，优先读取 customData，实体/虚拟接口提供缺省值。
    function isRefundModeFromMap(ctrl as IMachineController, map as IData[string]) as bool {
        if (isNull(ctrl)) { return false; }
        if (!isNull(map)) {
            val raw = map["parallel_refund"];
            if (!isNull(raw)) { return raw.asFloat() >= 0.5f; }
        }
        val smartData = ctrl.getSmartInterfaceData("parallel_refund");
        return !isNull(smartData) && smartData.value >= 0.5f;
    }

    function syncRefundSmartValue(ctrl as IMachineController, value as float) as void {
        val smartData = ctrl.getSmartInterfaceData("parallel_refund");
        val controllerTile = ctrl as TileMultiblockMachineController;
        val controllerPos = ctrl.pos.native;
        var needsSync = false;
        for provider, typeName in controllerTile.getFoundSmartInterfaces() {
            if (typeName != "parallel_refund") { continue; }
            val bound = provider.getMachineData(controllerPos);
            if (!isNull(bound) && bound.value != value) {
                bound.value = value;
                needsSync = true;
            }
        }
        if (!isNull(smartData) && smartData.value != value) {
            smartData.value = value;
            controllerTile.markForUpdateSync();
        }
        if (!needsSync) { return; }
        // setValue 只改字段；实体方块还需要保存并同步。
        val world = ctrl.world.native;
        for pos in ctrl.getBlockPosInPattern(<modularmachinery:blocksmartinterface>) {
            val tile = world.getTileEntity(pos.native);
            if (tile instanceof TileSmartInterface) {
                val smartTile = tile as TileSmartInterface;
                smartTile.markForUpdateSync();
            }
        }
    }

    function getTierCount(ctrl as IMachineController, machineId as string, tier as int) as int {
        if (isNull(ctrl) || !isRegistered(machineId) || tier < 0 || tier > 4) { return 0; }
        val map = ctrl.customData.asMap();
        return readCount(map, prefixMap[machineId] + "_p" + tier);
    }

    function readCount(map as IData[string], key as string) as int {
        if (isNull(map)) { return 0; }
        val raw = map[key];
        val count = isNull(raw) ? 0 : raw.asInt();
        return count < 0 ? 0 : count;
    }

    function getRefundableCountFromMap(map as IData[string], machineId as string) as int {
        if (isNull(map) || !isRegistered(machineId)) { return 0; }
        val keyPrefix = prefixMap[machineId] + "_p";
        val total = (readCount(map, keyPrefix + "0") as long)
            + readCount(map, keyPrefix + "1")
            + readCount(map, keyPrefix + "2")
            + readCount(map, keyPrefix + "3")
            + readCount(map, keyPrefix + "4");
        return total > 2147483647L ? 2147483647 : total as int;
    }

    function getLegacyBonus(ctrl as IMachineController, machineId as string) as long {
        if (isNull(ctrl) || !isRegistered(machineId)) { return 0L; }
        val map = ctrl.customData.asMap();
        return getLegacyBonusFromMap(map, machineId);
    }

    function getLegacyBonusFromMap(map as IData[string], machineId as string) as long {
        val key = legacyKeyMap[machineId];
        val per as int = legacyPerMap[machineId] as int;
        if (key == "" || per <= 0) { return 0L; }
        return (readCount(map, key) as long) * per;
    }

    function getInstalledBonus(ctrl as IMachineController, machineId as string) as long {
        if (isNull(ctrl) || !isRegistered(machineId)) { return 0L; }
        val map = ctrl.customData.asMap();
        return getInstalledBonusFromMap(map, machineId);
    }

    function getInstalledBonusFromMap(map as IData[string], machineId as string) as long {
        val keyPrefix = prefixMap[machineId] + "_p";
        return getLegacyBonusFromMap(map, machineId)
            + (readCount(map, keyPrefix + "0") as long) * 4L
            + (readCount(map, keyPrefix + "1") as long) * 16L
            + (readCount(map, keyPrefix + "2") as long) * 64L
            + (readCount(map, keyPrefix + "3") as long) * 256L
            + (readCount(map, keyPrefix + "4") as long) * 512L;
    }

    // 从已成型结构读取实体并行控制器，避免重复计算原生内部并行。
    function getStructureBonus(ctrl as IMachineController) as long {
        if (isNull(ctrl) || !(ctrl instanceof TileMultiblockMachineController)) { return 0L; }
        var bonus as long = 0L;
        val providers = (ctrl as TileMultiblockMachineController).getFoundParallelControllers();
        if (isNull(providers)) { return 0L; }
        val size = providers.length;
        var idx = 0;
        while (idx < size) {
            // ZenScript 列表索引调用 List.get(idx)，并保留并行控制器的元素类型。
            val provider = providers[idx];
            if (!isNull(provider)) {
                val p = provider.getParallelism();
                if (p > 0) { bonus += p as long; }
            }
            idx += 1;
        }
        return bonus;
    }

    // 特殊机器的自定义结构模块在成型/模块变化时写入补充额度；不包括实体并行控制器。
    function setExtraModuleParallel(ctrl as IMachineController, machineId as string, amount as int) as void {
        if (isNull(ctrl) || !isRegistered(machineId) || isNull(ctrl.world) || ctrl.world.remote) { return; }
        val data = ctrl.customData;
        val map = data.asMap();
        val key = prefixMap[machineId] + "_module_parallel";
        val value = amount < 0 ? 0 : amount;
        val raw = map[key];
        if (isNull(raw) ? value == 0 : raw.asInt() == value) { return; }
        map[key] = value as IData;
        ctrl.customData = data;
        if (ctrl instanceof TileMultiblockMachineController) {
            (ctrl as TileMultiblockMachineController).markForUpdateSync();
        }
    }

    function getExtraModuleParallel(ctrl as IMachineController, machineId as string) as int {
        if (isNull(ctrl) || !isRegistered(machineId)) { return 0; }
        val map = ctrl.customData.asMap();
        return readCount(map, prefixMap[machineId] + "_module_parallel");
    }

    function getCurrentParallel(ctrl as IMachineController, machineId as string) as int {
        if (!isRegistered(machineId)) { return 1; }
        if (isNull(ctrl)) { return (baseMap[machineId] as int) + 0; }
        val map = ctrl.customData.asMap();
        return getCurrentParallelFromMap(ctrl, map, machineId);
    }

    function getCurrentParallelFromMap(ctrl as IMachineController, map as IData[string], machineId as string) as int {
        val extra = readCount(map, prefixMap[machineId] + "_module_parallel");
        var total as long = (baseMap[machineId] as long) + getStructureBonus(ctrl) + (extra as long);
        if (isFactoryController(ctrl)) { total += getInstalledBonusFromMap(map, machineId); }
        val cap as int = maxMap[machineId] as int;
        if (total > cap) { return cap + 0; }
        return total < 1L ? 1 : total as int;
    }

    function getRemainingSpace(ctrl as IMachineController, machineId as string) as int {
        if (!isRegistered(machineId)) { return 0; }
        val remaining = maxMap[machineId] - getCurrentParallel(ctrl, machineId);
        return remaining > 0 ? remaining : 0;
    }

    // 按 MMCE 的共享池语义扣除已运行线程的额外并行。仅在 PreCheck 调用。
    // 这是读取快照，不是跨线程原子预留；需要实机验证异步配方搜索的并发行为。
    function getSharedFromDesired(ctrl as IMachineController, desired as int) as int {
        var remaining as long = desired < 1 ? 1L : desired as long;
        if (isFactoryController(ctrl)) {
            for active in (ctrl as TileFactoryController).getActiveRecipeList() {
                if (!isNull(active)) {
                    val occupied = active.parallelism - 1;
                    if (occupied > 0) { remaining -= occupied as long; }
                }
            }
        }
        return remaining < 1L ? 1 : remaining as int;
    }

    function getSharedAvailable(ctrl as IMachineController, recipe as ActiveMachineRecipe, machineId as string) as int {
        var available = getSharedFromDesired(ctrl, getCurrentParallel(ctrl, machineId));
        // 集成控制器的虚拟升级不属于原生内部并行；普通控制器仍服从原生额度。
        if (!isFactoryController(ctrl) && !isNull(recipe)) {
            val nativeBudget = recipe.maxParallelism;
            if (nativeBudget < available) { available = nativeBudget; }
        }
        return available < 1 ? 1 : available;
    }

    // 特殊机器沿用其自身结构/超频/专用升级计算，公共库仅负责共享池裁剪。
    function syncCustom(ctrl as IMachineController, recipe as ActiveMachineRecipe, desired as int) as int {
        val effective = getSharedFromDesired(ctrl, desired);
        if (!isNull(recipe)) { recipe.maxParallelism = effective; }
        return effective;
    }

    // 设备明确采用独立配方上限（例如不同星链、各蓄能通道）时保留原口径。
    // 不预先修改实际 parallelism，也不改变原控制器的结构或资源规则。
    function syncRecipeLimit(recipe as ActiveMachineRecipe, desired as int) as int {
        val effective = desired < 1 ? 1 : desired;
        if (!isNull(recipe)) { recipe.maxParallelism = effective; }
        return effective;
    }

    function sync(ctrl as IMachineController, recipe as ActiveMachineRecipe, machineId as string) as int {
        return syncWithCap(ctrl, recipe, machineId, 0);
    }

    function syncWithCap(ctrl as IMachineController, recipe as ActiveMachineRecipe, machineId as string, recipeCap as int) as int {
        var effective = getSharedAvailable(ctrl, recipe, machineId);
        if (recipeCap > 0 && recipeCap < effective) { effective = recipeCap; }
        if (!isNull(recipe)) { recipe.maxParallelism = effective; }
        return effective;
    }

    function syncWithBudget(event as RecipeCheckEvent, machineId as string, pool as int, cost as int, label as string) as int {
        if (cost <= 0) { return sync(event.controller, event.activeRecipe, machineId); }
        if (pool < cost) {
            event.setFailed("§c" + label + "不足！需要 " + cost + "，当前 " + pool);
            return 0;
        }
        // 在 MMCE 完成资源检查前只裁剪 maxParallelism，不提前重写 actual parallelism。
        return syncWithCap(event.controller, event.activeRecipe, machineId, pool / cost);
    }

    function getHighestRegisteredTier(machineId as string) as int {
        val room = maxMap[machineId] - baseMap[machineId];
        if (room >= 256) { return 4; }
        if (room >= 128) { return 3; }
        if (room >= 32) { return 2; }
        if (room >= 8) { return 1; }
        return room > 0 ? 0 : -1;
    }

    function getHighestRefundTier(map as IData[string], machineId as string) as int {
        val keyPrefix = prefixMap[machineId] + "_p";
        var tier = getHighestRegisteredTier(machineId);
        while (tier >= 0) {
            if (readCount(map, keyPrefix + tier) > 0) { return tier; }
            tier -= 1;
        }
        return -1;
    }

    // 仅在 Sync.addSyncTask 的主线程阶段调用；MMCE 已等待异步任务完成。
    function transferTierItem(ctrl as TileMultiblockMachineController, item as IItemStack, direction as IOType) as bool {
        val stack = ItemUtils.copyStackWithSize(item.native, 1);
        for group in ctrl.getFoundComponents().values {
            for tile, processing in group {
                if (tile.isInvalid()) { continue; }
                val component = processing.getComponent();
                val componentType = component.getComponentType();
                if (component.getIOType() != direction
                    || (componentType != ComponentTypesMM.COMPONENT_ITEM && componentType != ComponentTypesMM.COMPONENT_ITEM_FLUID_GAS)) {
                    continue;
                }
                val provided = processing.getProvidedComponent();
                if (isNull(provided) || !(provided instanceof IItemHandlerModifiable)) { continue; }
                val handler = provided as IItemHandlerModifiable;
                if (direction == IOType.OUTPUT) {
                    if (ItemUtils.insertAll(stack, handler, 1) == 1) { return true; }
                } else {
                    if (ItemUtils.consumeAll(handler, stack, null as NBTTagCompound) == 1) { return true; }
                }
            }
        }
        return false;
    }

    // ===== v2.4 主线程安全写档（供手写并行升级机器 / 恒星熔炼场 MK3 / 模块化数字组装机复用） =====
    // 统一在主线程执行：结构校验 + 客户端过滤 + 上限二次校验 + 即时落盘同步，杜绝吞件或超上限吃件。
    function safeIncrementCustomCap(ctrl as IMachineController, key as string, maxVal as int, requireFactory as bool) as void {
        if (isNull(ctrl) || isNull(ctrl.world) || ctrl.world.remote) { return; }
        if (!(ctrl instanceof TileMultiblockMachineController)) { return; }
        if (requireFactory && !isFactoryController(ctrl)) { return; }
        val tile = ctrl as TileMultiblockMachineController;
        val lib = this;
        Sync.addSyncTask(function() {
            if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote) { return; }
            if (requireFactory && !lib.isFactoryController(ctrl)) { return; }
            val data = ctrl.customData;
            val map = data.asMap();
            val cur = lib.readCount(map, key);
            if (cur >= maxVal) { return; }
            map[key] = (cur + 1) as IData;
            ctrl.customData = data;
            tile.markForUpdateSync();
        });
    }

    // 顺序等级升级（如超频仓 0->1->2->3）：仅当当前等级仍等于 expectedCur 时写入 nextVal。
    function safeAdvanceCustomLevel(ctrl as IMachineController, key as string, expectedCur as int, nextVal as int, requireFactory as bool) as void {
        if (isNull(ctrl) || isNull(ctrl.world) || ctrl.world.remote) { return; }
        if (!(ctrl instanceof TileMultiblockMachineController)) { return; }
        if (requireFactory && !isFactoryController(ctrl)) { return; }
        val tile = ctrl as TileMultiblockMachineController;
        val lib = this;
        Sync.addSyncTask(function() {
            if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote) { return; }
            if (requireFactory && !lib.isFactoryController(ctrl)) { return; }
            val data = ctrl.customData;
            val map = data.asMap();
            val cur = lib.readCount(map, key);
            if (cur != expectedCur) { return; }
            map[key] = nextVal as IData;
            ctrl.customData = data;
            tile.markForUpdateSync();
        });
    }

    // 顺序等级升级 + 旧键镜像（如粉碎机 FSJocLevel 与 FSJoverclockParallel 同步写入）。
    function safeAdvanceCustomLevelMirror(ctrl as IMachineController, key as string, expectedCur as int, nextVal as int, mirrorKey as string, mirrorVal as int, requireFactory as bool) as void {
        if (isNull(ctrl) || isNull(ctrl.world) || ctrl.world.remote) { return; }
        if (!(ctrl instanceof TileMultiblockMachineController)) { return; }
        if (requireFactory && !isFactoryController(ctrl)) { return; }
        val tile = ctrl as TileMultiblockMachineController;
        val lib = this;
        Sync.addSyncTask(function() {
            if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote) { return; }
            if (requireFactory && !lib.isFactoryController(ctrl)) { return; }
            val data = ctrl.customData;
            val map = data.asMap();
            var cur = lib.readCount(map, key);
            if (isNull(map[key]) && mirrorKey != "") {
                val legacy = lib.readCount(map, mirrorKey);
                if (legacy >= 3584) { cur = 3; }
                else if (legacy >= 1536) { cur = 2; }
                else if (legacy >= 512) { cur = 1; }
            }
            if (cur != expectedCur) { return; }
            map[key] = nextVal as IData;
            if (mirrorKey != "") { map[mirrorKey] = mirrorVal as IData; }
            ctrl.customData = data;
            tile.markForUpdateSync();
        });
    }

    function getInstallFailure(ctrl as IMachineController, machineId as string, add as int) as string {
        if (!isFactoryController(ctrl)) { return "§c并行安装仅限集成控制器！"; }
        if (isRefundMode(ctrl)) { return "§e当前处于并行退回模式，已暂停安装！"; }
        val remaining = getRemainingSpace(ctrl, machineId);
        if (remaining <= 0 || (add > 4 && remaining < add / 2)) {
            return "§e剩余并行空间 " + remaining + "，请选择合适的控制器档位。";
        }
        return "";
    }

    function registerTierInstall(machineId as string, prefix as string, threadName as string, display as string, tier as int, item as IItemStack, add as int, research as string) as void {
        val dataKey = prefix + "_p" + tier;
        val lib = this;
        var builder = RecipeBuilder.newBuilder(prefix + "_install_p" + tier, machineId, 1)
            .setParallelized(false)
            .setMaxThreads(1)
            .setThreadName(threadName)
            .addItemInput(item)
            // MMCE 的物品检查及 JEI 仍使用原始物品；实际扣除由完成后的主线程任务处理。
            .addItemModifier(function(ctrl as IMachineController, stack as IItemStack) as IItemStack {
                return null;
            })
            .addPreCheckHandler(function(event as RecipeCheckEvent) {
                val reason = lib.getInstallFailure(event.controller, machineId, add);
                if (reason != "") { event.setFailed(reason); }
            })
            .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
                if (event.activeRecipe.tick != 0) { return; }
                val ctrl = event.controller;
                val reason = lib.getInstallFailure(ctrl, machineId, add);
                if (reason != "") {
                    event.setFailed(true, reason);
                    return;
                }
            })
            .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
                val ctrl = event.controller;
                val tile = ctrl as TileMultiblockMachineController;
                Sync.addSyncTask(function() {
                    if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote
                        || lib.getInstallFailure(ctrl, machineId, add) != "") { return; }
                    val data = ctrl.customData;
                    val map = data.asMap();
                    val count = lib.readCount(map, dataKey);
                    if (!lib.transferTierItem(tile, item, IOType.INPUT)) { return; }
                    map[dataKey] = (count + 1) as IData;
                    ctrl.customData = data;
                    tile.markForUpdateSync();
                });
            })
            .addRecipeTooltip("§d[并行安装] §7为 §b" + display + " §7增加 §f" + add + " §7并行")
            .addRecipeTooltip("§7支持五阶混搭；仅集成控制器可用，受机器容量限制。");
        if (research != "") { builder = builder.requireResearch(research); }
        builder.build();
    }

    function isRefundCoolingDown(map as IData[string], key as string, now as long) as bool {
        val last = map[key];
        if (isNull(last)) { return false; }
        val lastTick = last.asLong();
        return now >= lastTick && now - lastTick < 20L;
    }

    function registerTierRefund(machineId as string, prefix as string, threadName as string, display as string, tier as int, item as IItemStack, add as int, prio as int) as void {
        val dataKey = prefix + "_p" + tier;
        val cooldownKey = prefix + "_refund_last_tick";
        val lib = this;
        RecipeBuilder.newBuilder(prefix + "_refund_p" + tier, machineId, 1, prio)
            .setLoadJEI(tier == getHighestRegisteredTier(machineId))
            .setParallelized(false)
            .setMaxThreads(1)
            .setThreadName(threadName)
            .addItemOutput(item)
            // 保留 MMCE 的输出空间检查和 JEI 展示，禁用常规完成阶段的产出。
            .addItemModifier(function(ctrl as IMachineController, stack as IItemStack) as IItemStack {
                return null;
            })
            .addPreCheckHandler(function(event as RecipeCheckEvent) {
                val ctrl = event.controller;
                if (!lib.isFactoryController(ctrl)) {
                    event.setFailed("§c并行退回仅限集成控制器！");
                    return;
                }
                val map = ctrl.customData.asMap();
                val highestTier = lib.getHighestRefundTier(map, machineId);
                if (highestTier < 0) {
                    event.setFailed("§7当前没有可退回的已安装并行控制器");
                    return;
                }
                if (!lib.isRefundModeFromMap(ctrl, map)) {
                    event.setFailed("§7退回开关未开启，请点击集成控台的退回按钮");
                    return;
                }
                if (highestTier != tier) {
                    event.setFailed("§7当前没有可退回的 +" + add + " 档控制器");
                }
            })
            .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
                val ctrl = event.controller;
                val map = ctrl.customData.asMap();
                if (!lib.isRefundModeFromMap(ctrl, map) || lib.getHighestRefundTier(map, machineId) != tier) {
                    event.setFailed(true, "§7退回已停止，或可退回档位已变化");
                    return;
                }
                if (lib.isRefundCoolingDown(map, cooldownKey, ctrl.world.native.getTotalWorldTime())) {
                    event.setFailed(false, "§7等待并行退回冷却");
                }
            })
            .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
                // MMCE 等待输出空间时会跳过 PreTick，完成时必须重新校验。
                val ctrl = event.controller;
                val tile = ctrl as TileMultiblockMachineController;
                Sync.addSyncTask(function() {
                    if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote
                        || !lib.isFactoryController(ctrl)) { return; }
                    val data = ctrl.customData;
                    val map = data.asMap();
                    val now = ctrl.world.native.getTotalWorldTime();
                    if (!lib.isRefundModeFromMap(ctrl, map) || lib.getHighestRefundTier(map, machineId) != tier
                        || lib.isRefundCoolingDown(map, cooldownKey, now)) { return; }
                    if (!lib.transferTierItem(tile, item, IOType.OUTPUT)) { return; }
                    map[dataKey] = (lib.readCount(map, dataKey) - 1) as IData;
                    map[cooldownKey] = now as IData;
                    val empty = lib.getRefundableCountFromMap(map, machineId) == 0;
                    if (empty) { map["parallel_refund"] = 0 as IData; }
                    ctrl.customData = data;
                    if (empty) { lib.syncRefundSmartValue(ctrl, 0.0f); }
                    tile.markForUpdateSync();
                });
            })
            .addRecipeTooltip("§6[并行拆卸] §7无损退回 §b" + display + " §7已安装的 §f+" + add + " §7并行控制器")
            .addRecipeTooltip("§7点击集成控制器右下角的并行退回按钮，按 512→4 每秒退回 1 个。")
            .addRecipeTooltip("§7输出仓满时等待；退完自动关闭；旧存档升级和结构并行不参与退回。")
            .build();
    }

    function setupAllTiers(machineId as string, prefix as string, legacyKey as string, legacyPer as int, baseP as int, maxP as int, display as string) as void {
        setupAllTiersWithResearch(machineId, prefix, legacyKey, legacyPer, baseP, maxP, display, "");
    }

    function setupAllTiersWithResearch(machineId as string, prefix as string, legacyKey as string, legacyPer as int, baseP as int, maxP as int, display as string, research as string) as void {
        if (isRegistered(machineId)) { return; }
        register(machineId, prefix, legacyKey, legacyPer, baseP, maxP);
        val cap as int = maxMap[machineId] as int;
        val base as int = baseMap[machineId] as int;
        // 保持原生基础。任何漏接入配方仍只能依赖原生结构并行，不会直接获得虚拟升级上限。
        MachineModifier.setMaxParallelism(machineId, cap);
        MachineModifier.setInternalParallelism(machineId, base);
        val highestTier = getHighestRegisteredTier(machineId);
        if (highestTier < 0) { return; }

        // 注册退回开关（同时支持实体智数接口与 MMCEGuiExt GUI 滑块/按钮）
        MachineModifier.addSmartInterfaceType(machineId,
            SmartInterfaceType.create("parallel_refund", 0.0f)
                .setPriority(-1)
                .setHeaderInfo("§e并行件无损退回开关 (parallel_refund)")
                .setValueInfo("当前模式 §e%.0f")
                .setFooterInfo("§70=正常安装 | 1=开启退回 (按 512→4 每秒弹出 1 个)")
                .setNotEqualMessage("§e并行退回开关状态已更新")
        );

        val lib = this;
        MMEvents.onSmartInterfaceUpdate(machineId, function(event as SmartInterfaceUpdateEvent) {
            val ctrl = event.controller;
            val newData = event.newData;
            if (isNull(newData) || newData.interfaceType != "parallel_refund"
                || !lib.isFactoryController(ctrl) || ctrl.world.remote) { return; }
            // 物理仓自动绑定时事件早于入表，不能覆盖已有 GUI 状态。
            val tile = ctrl.world.native.getTileEntity(event.interfacePos.native);
            if (!(tile instanceof TileSmartInterface)) { return; }
            val controllerTile = ctrl as TileMultiblockMachineController;
            var boundFound = false;
            for provider, typeName in controllerTile.getFoundSmartInterfaces() {
                if (typeName != "parallel_refund") { continue; }
                val bound = provider.getMachineData(ctrl.pos.native);
                if (!isNull(bound) && bound.value == newData.value) {
                    boundFound = true;
                    break;
                }
            }
            if (!boundFound) { return; }
            val requested = newData.value >= 0.5f;
            // 原版接口包在网络线程触发事件；主线程只更新开关键。
            Sync.addSyncTask(function() {
                if (controllerTile.isInvalid() || !controllerTile.isStructureFormed()) { return; }
                val value = requested && lib.getRefundableCountFromMap(ctrl.customData.asMap(), machineId) > 0 ? 1 : 0;
                controllerTile.getCustomDataTag().setInteger("parallel_refund", value);
                lib.syncRefundSmartValue(ctrl, value as float);
                controllerTile.markForUpdateSync();
            });
        });
        MMEvents.onMachinePreTick(machineId, function(event as MachineTickEvent) {
            val ctrl = event.controller;
            if (!lib.isFactoryController(ctrl) || ctrl.world.remote) { return; }
            val tile = ctrl as TileMultiblockMachineController;
            if (!tile.isStructureFormed()) { return; }
            val tag = tile.getCustomDataTag();
            // GUI 按钮也能在无实体智数接口时操作。没有可退回件时自动关闭，避免安装线程被空开关锁住。
            if (lib.isRefundMode(ctrl) && lib.getRefundableCountFromMap(ctrl.customData.asMap(), machineId) == 0) {
                Sync.addSyncTask(function() {
                    if (tile.isInvalid() || !tile.isStructureFormed()) { return; }
                    if (!lib.isRefundMode(ctrl) || lib.getRefundableCountFromMap(ctrl.customData.asMap(), machineId) > 0) { return; }
                    tile.getCustomDataTag().setInteger("parallel_refund", 0);
                    lib.syncRefundSmartValue(ctrl, 0.0f);
                    tile.markForUpdateSync();
                });
                return;
            }
            // [修复] 首次接触时为开关补 key，否则 GUI 按钮写入会被服务端策略二次校验拒绝
            if (!tag.hasKey("parallel_refund", 99)) {
                tag.setInteger("parallel_refund", 0);
            }
            lib.syncRefundSmartValue(ctrl, tag.getFloat("parallel_refund") >= 0.5f ? 1.0f : 0.0f);
        });

        val items as IItemStack[] = [
            <modularmachinery:blockparallelcontroller:0>,
            <modularmachinery:blockparallelcontroller:1>,
            <modularmachinery:blockparallelcontroller:2>,
            <modularmachinery:blockparallelcontroller:3>,
            <modularmachinery:blockparallelcontroller:4>
        ];
        val values as int[] = [4, 16, 64, 256, 512];
        var installThread = FactoryRecipeThread.createCoreThread("并行安装");
        var refundThread = FactoryRecipeThread.createCoreThread("并行拆卸");
        var idx = 0;
        while (idx <= highestTier) {
            installThread = installThread.addRecipe(prefix + "_install_p" + idx);
            refundThread = refundThread.addRecipe(prefix + "_refund_p" + idx);
            idx += 1;
        }
        MachineModifier.addCoreThread(machineId, installThread);
        MachineModifier.addCoreThread(machineId, refundThread);

        idx = 0;
        while (idx <= highestTier) {
            registerTierInstall(machineId, prefix, "并行安装", display, idx, items[idx], values[idx], research);
            registerTierRefund(machineId, prefix, "并行拆卸", display, idx, items[idx], values[idx], 50 - 10 * idx);
            idx += 1;
        }
    }

    function formatInstalledDetail(ctrl as IMachineController, machineId as string) as string {
        if (isNull(ctrl) || !isRegistered(machineId)) { return "§7无"; }
        val map = ctrl.customData.asMap();
        return formatInstalledDetailFromMap(map, machineId);
    }

    function formatInstalledDetailFromMap(map as IData[string], machineId as string) as string {
        val values as int[] = [4, 16, 64, 256, 512];
        val keyPrefix = prefixMap[machineId] + "_p";
        var text = "";
        var idx = 0;
        while (idx < 5) {
            val count = readCount(map, keyPrefix + idx);
            if (count > 0) { text += (text == "" ? "" : " §7+ ") + values[idx] + "×" + count; }
            idx += 1;
        }
        val legacy = getLegacyBonusFromMap(map, machineId);
        if (legacy > 0L) { text += (text == "" ? "" : " §7+ ") + "旧存档 " + legacy; }
        return text == "" ? "§7无" : text;
    }

    function appendHud(lines as string[], ctrl as IMachineController, machineId as string) as string[] {
        var out as string[] = lines;
        if (!isRegistered(machineId)) { return out; }
        var map as IData[string] = null;
        if (!isNull(ctrl)) { map = ctrl.customData.asMap(); }
        val cur = getCurrentParallelFromMap(ctrl, map, machineId);
        val factory = isFactoryController(ctrl);
        val cap = maxMap[machineId];
        val pct = ((cur as long) * 100L / (cap as long)) as int;
        out += "§7 ▸ 控制器: " + (factory ? "§a集成" : "§7普通");
        out += "§b ▸ 并行额度: §f" + cur + "§7/" + cap + " " + verxLib.makeProgressBar(pct, 10);
        out += "§e ▸ 已装并行件: " + formatInstalledDetailFromMap(map, machineId);
        if (factory) {
            val refundable = getRefundableCountFromMap(map, machineId);
            val mode = isRefundModeFromMap(ctrl, map);
            out += "§6 ▸ 并行退回: " + (mode ? "§e§l开启中" : "§a已关闭") + " §7| 可退回 §f" + refundable + " §7个";
            if (refundable > 0) { out += "§8   集成控台右下角切换，输出仓满时等待。"; }
            if (getLegacyBonusFromMap(map, machineId) > 0L) { out += "§8   旧存档并行额度不参与退回。"; }
        }
        if (!factory) { out += "§c ▸ 升级需要集成控制器"; }
        return out;
    }
}

global verxParallel as VerxParallelLib = VerxParallelLib();
