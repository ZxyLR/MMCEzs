#priority 20000
#loader crafttweaker reloadable

import mods.modularmachinery.IMachineController;
import native.hellfirepvp.modularmachinery.common.crafting.helper.CraftingStatus;
import native.hellfirepvp.modularmachinery.common.tiles.TileFactoryController;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;
import native.net.minecraft.nbt.NBTTagCompound;
import native.net.minecraft.util.text.TextFormatting;

// ============================================================================
// 《科技之境 - VerX》公共 GUI / HUD 标准库（开发包 A 升级版）
// 职责：
//   1. 为全服模块化机械提供统一的科技风控制器 HUD 渲染与进度条组件
//   2. 为全服 116 台支持加速火把升级的机器提供实时加速百分比与倍速状态条
//   3. [新增] 通过 TileFactoryController 只读 NBT 快照提供原生核心线程故障诊断
//      （自动识别：结构未成型 / 红石暂停 / 输出堵塞 / 能源不足 / 等待输入）
// 说明：
//   - 本文件只提供纯函数工具，不注册事件处理器，可被普通及 reloadable 脚本安全调用。
//   - 100% 兼容旧版 verxLib 全部方法签名，直接替换 scripts/00_核心库与总控/00_公共HUD标准库.zs 即可。
// ============================================================================

zenClass VerxPublicLib {
    zenConstructor() {}

    // ------------------------------------------------------------------------
    // 基础工具：去除格式化码与换行，防止脏文本撑破 GUI
    // ------------------------------------------------------------------------
    function stripFormatting(text as string) as string {
        if (isNull(text)) {
            return "";
        }
        return TextFormatting.getTextWithoutFormattingCodes(text).replace("\n", " ").replace("\r", " ");
    }

    // 读取机器已安装的加速火把累计百分比（0 ~ 100）
    function getTorchAccel(ctrl as IMachineController) as int {
        if (isNull(ctrl)) {
            return 0;
        }
        val map = ctrl.customData.asMap();
        if (isNull(map["torchAccel"])) {
            return 0;
        }
        var accel = map["torchAccel"].asInt();
        if (accel < 0) {
            accel = 0;
        }
        if (accel > 100) {
            accel = 100;
        }
        return accel;
    }

    // 渲染彩色进度条，例如 §8[§a████████§7░░§8]
    function makeProgressBar(pct as int, width as int) as string {
        var clamped = pct;
        if (clamped < 0) {
            clamped = 0;
        }
        if (clamped > 100) {
            clamped = 100;
        }
        val filled = clamped * width / 100;
        var bar = "§8[§a";
        var i = 0;
        while (i < width) {
            if (i == filled) {
                bar += "§7";
            }
            if (i < filled) {
                bar += "█";
            } else {
                bar += "░";
            }
            i += 1;
        }
        bar += "§8]";
        return bar;
    }

    // 将加速百分比 (0~100) 格式化为倍速字符串，例如 "1.00"、"1.35"、"2.00"
    function formatSpeedMult(accel as int) as string {
        val total = 100 + accel;
        val whole = total / 100;
        val frac = total % 100;
        if (frac < 10) {
            return "" + whole + ".0" + frac;
        }
        return "" + whole + "." + frac;
    }

    function isSliderOverclock(ctrl as IMachineController) as bool {
        if (isNull(ctrl)) {
            return false;
        }
        val smartData = ctrl.getSmartInterfaceData("overclock");
        if (!isNull(smartData)) {
            return smartData.value >= 0.5f;
        }
        val oc = ctrl.customData.asMap()["overclock"];
        return !isNull(oc) && oc.asFloat() >= 0.5f;
    }

    function overclockHudLine(ctrl as IMachineController) as string {
        if (isSliderOverclock(ctrl)) {
            return "§6⚡ 超频模式: §e§l超频激活 §8[§6█████§8] §a产出 ×1.5 §8| §c能耗 ×3.0";
        }
        return "§b◇ 超频模式: §f标准模式 §8[§7░░░░░§8] §7产出 ×1.0 §8| §7能耗 ×1.0";
    }

    // 统计控制器当前正在运行的非空配方数
    function countActiveRecipes(ctrl as IMachineController) as int {
        if (isNull(ctrl)) {
            return 0;
        }
        var count = 0;
        for ar in ctrl.activeRecipeList {
            if (!isNull(ar)) {
                count += 1;
            }
        }
        return count;
    }

    // ------------------------------------------------------------------------
    // [新增] 原生控制器与工厂核心线程故障诊断（只读快照，零副作用）
    // ------------------------------------------------------------------------
    function isFactoryCtrl(ctrl as IMachineController) as bool {
        return !isNull(ctrl) && (ctrl instanceof TileFactoryController);
    }

    function isStructureFormedNative(ctrl as IMachineController) as bool {
        if (isNull(ctrl)) {
            return false;
        }
        if (ctrl instanceof TileMultiblockMachineController) {
            return (ctrl as TileMultiblockMachineController).isStructureFormed();
        }
        return true;
    }

    function isRedstonePaused(ctrl as IMachineController) as bool {
        if (isNull(ctrl)) {
            return false;
        }
        if (ctrl instanceof TileMultiblockMachineController) {
            val tile = ctrl as TileMultiblockMachineController;
            val world = tile.getWorld();
            if (!isNull(world)) {
                return world.getStrongPower(tile.getPos()) > 0;
            }
        }
        return false;
    }

    // 将核心线程状态序列化到临时内存 NBTTagCompound 中读取，绝不回写控制器
    function snapshotCoreThreadMessages(ctrl as IMachineController) as string[string] {
        var messages as string[string] = {};
        if (!isFactoryCtrl(ctrl)) {
            return messages;
        }
        val factory = ctrl as TileFactoryController;
        val coreMap = factory.getCoreRecipeThreads();
        if (isNull(coreMap) || coreMap.length == 0) {
            return messages;
        }
        val tag = NBTTagCompound();
        factory.writeCustomNBT(tag);
        val threads = tag.getTagList("coreThreadList", 10);
        var index = 0;
        val count = threads.tagCount();
        while (index < count) {
            val threadTag = threads.getCompoundTagAt(index);
            val tName = threadTag.getString("coreThreadName");
            val statusTag = threadTag.getCompoundTag("status");
            if (!isNull(tName) && tName != "" && !isNull(statusTag) && statusTag.hasKey("type", 1)) {
                messages[tName] = CraftingStatus.deserialize(statusTag).getUnlocMessage();
            }
            index += 1;
        }
        return messages;
    }

    function getControllerStatusMsg(ctrl as IMachineController) as string {
        if (isNull(ctrl) || !(ctrl instanceof TileMultiblockMachineController)) {
            return "";
        }
        val status = (ctrl as TileMultiblockMachineController).getControllerStatus();
        if (isNull(status)) {
            return "";
        }
        val msg = status.getUnlocMessage();
        return isNull(msg) ? "" : msg;
    }

    function isOutputBlockedMsg(msg as string) as bool {
        if (isNull(msg)) {
            return false;
        }
        return msg.contains(".output.") || msg.contains("output.space") || msg.contains("输出堵塞") || msg.contains("输出空间");
    }

    function isEnergyMissingMsg(msg as string) as bool {
        if (isNull(msg)) {
            return false;
        }
        return msg.contains("energy.input") || msg.contains("等待供能") || msg.contains("能量不足") || msg.contains("能源不足");
    }

    function isInputWaitingMsg(msg as string) as bool {
        if (isNull(msg)) {
            return false;
        }
        return msg.contains(".input") || msg.contains("no_recipe") || msg.contains("等待输入") || msg.contains("原料不足");
    }

    // 汇总单行运行诊断状态（兼容普通控制器与工厂控制器）
    function diagnoseStatusLine(ctrl as IMachineController, hasFactory as bool) as string {
        if (isNull(ctrl)) {
            return "§c○ 控制器无效";
        }
        if (!isStructureFormedNative(ctrl)) {
            return "§c✖ 结构未成型";
        }
        if (isRedstonePaused(ctrl)) {
            return "§7⏸ 红石暂停";
        }

        var waitingCount = 0;
        if (isFactoryCtrl(ctrl)) {
            val coreThreads = (ctrl as TileFactoryController).getCoreRecipeThreads();
            if (!isNull(coreThreads) && coreThreads.length > 0) {
                val messages = snapshotCoreThreadMessages(ctrl);
                var energyThread as string = null;
                for thread in coreThreads.values {
                    val tName = thread.threadName;
                    val msg = messages[tName];
                    if (isNull(msg)) {
                        continue;
                    }
                    if (isOutputBlockedMsg(msg)) {
                        return "§c⚠ 输出堵塞 §8(§7" + stripFormatting(tName) + "§8)";
                    }
                    if (isEnergyMissingMsg(msg)) {
                        if (isNull(energyThread)) {
                            energyThread = stripFormatting(tName);
                        }
                    } else if (isInputWaitingMsg(msg)) {
                        waitingCount += 1;
                    }
                }
                if (!isNull(energyThread)) {
                    return "§e⚡ 能源不足 §8(§7" + energyThread + "§8)";
                }
            }
        }

        val ctrlMsg = getControllerStatusMsg(ctrl);
        if (isOutputBlockedMsg(ctrlMsg)) {
            return "§c⚠ 输出堵塞";
        }
        if (isEnergyMissingMsg(ctrlMsg)) {
            return "§e⚡ 能源不足";
        }
        if (ctrl.isWorking) {
            val active = countActiveRecipes(ctrl);
            return "§a● 运转中 §8(§e" + active + " §7条活跃配方§8)";
        }
        if (waitingCount > 0) {
            return "§e○ 等待原料 §8(§7" + waitingCount + " 线程就绪§8)";
        }
        if (isInputWaitingMsg(ctrlMsg)) {
            return "§e○ 等待原料";
        }
        return "§7○ 待机中";
    }

    // 供自定义 GUI 机器按需追加的多行核心线程诊断明细（最多显示 4 条异常/运行线程）
    function buildDiagnosticLines(ctrl as IMachineController) as string[] {
        var out as string[] = [];
        if (!isFactoryCtrl(ctrl) || !isStructureFormedNative(ctrl)) {
            return out;
        }
        val coreThreads = (ctrl as TileFactoryController).getCoreRecipeThreads();
        if (isNull(coreThreads) || coreThreads.length == 0) {
            return out;
        }
        val messages = snapshotCoreThreadMessages(ctrl);
        var shown as int = 0;
        for thread in coreThreads.values {
            if (shown >= 4) {
                break;
            }
            val tName = thread.threadName;
            val plainName = stripFormatting(tName);
            val msg = messages[tName];
            if (isOutputBlockedMsg(msg)) {
                out += "§7 ▸ §f" + plainName + "§8: §c输出堵塞";
                shown += 1;
            } else if (isEnergyMissingMsg(msg)) {
                out += "§7 ▸ §f" + plainName + "§8: §e能源不足";
                shown += 1;
            } else if (thread.isWorking) {
                out += "§7 ▸ §f" + plainName + "§8: §a运行中";
                shown += 1;
            }
        }
        return out;
    }

    // 生成单行加速火把实时 HUD 文本（供公共 HUD 与自定义 HUD 复用）
    function torchHudLine(ctrl as IMachineController) as string {
        val accel = getTorchAccel(ctrl);
        if (accel <= 0) {
            return "§6⚡ 加速火把: §70%§8/100% §8[§7░░░░░░░░░░§8]";
        }
        if (accel >= 100) {
            return "§6⚡ 加速火把: §a+100% §e[MAX] §8[§a██████████§8] §b×2.00";
        }
        return "§6⚡ 加速火把: §a+" + accel + "%§7/100% " + makeProgressBar(accel, 10) + " §b×" + formatSpeedMult(accel);
    }

    // 为已有自定义 HUD 的信息数组安全追加加速火把状态行
    function appendTorchHud(lines as string[], ctrl as IMachineController) as string[] {
        var out as string[] = lines;
        out += "§8────────────────────────";
        out += torchHudLine(ctrl);
        return out;
    }

    // [新增] 为自定义 HUD 同时追加原生故障诊断 + 加速火把状态行
    function appendDiagAndTorchHud(lines as string[], ctrl as IMachineController, hasFactory as bool) as string[] {
        var out as string[] = lines;
        out += "§8────────────────────────";
        out += "§7 ▸ 诊断状态: " + diagnoseStatusLine(ctrl, hasFactory);
        out += "§7 ▸ " + torchHudLine(ctrl);
        return out;
    }

    // 为没有自定义 GUI 的模块化机械构建标准 VerX 公共科技风 HUD（自动启用原生故障诊断）
    function buildPublicHud(title as string, ctrl as IMachineController, supportsTorch as bool, hasFactory as bool) as string[] {
        var info as string[] = [];
        info += "§8╔════ §b§l" + title + " §8════╗";
        info += "§7 ▸ 运行状态: " + diagnoseStatusLine(ctrl, hasFactory);
        if (supportsTorch) {
            info += "§7 ▸ " + torchHudLine(ctrl);
        }
        info += "§8╚════════════════════════╝";
        return info;
    }
}

global verxLib as VerxPublicLib = VerxPublicLib();
