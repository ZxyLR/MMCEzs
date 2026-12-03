#priority 15000
#loader crafttweaker reloadable

import crafttweaker.data.IData;
import crafttweaker.item.IItemStack;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MachineModifier;
import native.hellfirepvp.modularmachinery.common.tiles.TileFactoryController;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;

// VerX 公共并行升级库 v2.2（MMCE 2.3.2）
// 容量按 MMCE 的规则共享：每个配方线程的基础 1 并行不占用额外并行池。
// 接入前必须迁移该机器的全部可并行生产配方、旧安装线程和 HUD。
// 原生内部并行保持基础值。虚拟升级由本库分配，避免遗漏的配方继承整机硬上限。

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

    function registerTierInstall(machineId as string, prefix as string, threadName as string, display as string, tier as int, item as IItemStack, add as int, research as string) as void {
        val dataKey = prefix + "_p" + tier;
        // 回调捕获当前库实例，避免 zenClass 编译时引用尚未声明的全局对象。
        val lib = this;
        var builder = RecipeBuilder.newBuilder(prefix + "_install_p" + tier, machineId, 1)
            .setParallelized(false)
            .setMaxThreads(1)
            .setThreadName(threadName)
            .addItemInput(item)
            .addPreCheckHandler(function(event as RecipeCheckEvent) {
                val ctrl = event.controller;
                if (!lib.isFactoryController(ctrl)) {
                    event.setFailed("§c并行安装仅限集成控制器！");
                    return;
                }
                val rem = lib.getRemainingSpace(ctrl, machineId);
                if (rem <= 0 || (add > 4 && rem < add / 2)) {
                    event.setFailed("§e剩余并行空间 " + rem + "，请选择合适的控制器档位。");
                }
            })
            .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
                val ctrl = event.controller;
                val data = ctrl.customData;
                val map = data.asMap();
                map[dataKey] = (lib.readCount(map, dataKey) + 1) as IData;
                ctrl.customData = data;
                if (ctrl instanceof TileMultiblockMachineController) {
                    (ctrl as TileMultiblockMachineController).markForUpdateSync();
                }
            })
            .addRecipeTooltip("§d[并行安装] §7为 §b" + display + " §7增加 §f" + add + " §7并行")
            .addRecipeTooltip("§7支持五阶混搭；仅集成控制器可用，受机器容量限制。");
        if (research != "") { builder = builder.requireResearch(research); }
        builder.build();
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
        val maxRoom = cap - base;
        if (maxRoom <= 0) { return; }
        val items as IItemStack[] = [<modularmachinery:blockparallelcontroller:0>, <modularmachinery:blockparallelcontroller:1>, <modularmachinery:blockparallelcontroller:2>, <modularmachinery:blockparallelcontroller:3>, <modularmachinery:blockparallelcontroller:4>];
        val values as int[] = [4, 16, 64, 256, 512];
        var thread = FactoryRecipeThread.createCoreThread("并行安装");
        var idx = 0;
        while (idx < 5) {
            val add = values[idx];
            if (add == 4 || maxRoom >= add / 2) {
                thread = thread.addRecipe(prefix + "_install_p" + idx);
            }
            idx += 1;
        }
        MachineModifier.addCoreThread(machineId, thread);
        idx = 0;
        while (idx < 5) {
            val add = values[idx];
            if (add == 4 || maxRoom >= add / 2) {
                registerTierInstall(machineId, prefix, "并行安装", display, idx, items[idx], add, research);
            }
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
        if (!factory) { out += "§c ▸ 升级需要集成控制器"; }
        return out;
    }
}

global verxParallel as VerxParallelLib = VerxParallelLib();
