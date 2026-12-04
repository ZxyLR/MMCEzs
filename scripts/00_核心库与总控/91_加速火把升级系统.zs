// ============================================================================
// 加速火把升级（ZenScript 实现，不改 MMCE 本体）
// 普通加速火把 +5% / 压缩加速火把 +30% / 超级压缩加速火把 +80%，整机上限 +100%（2 倍速）
// 升级配方占用 1 条线程、1 tick；速度按“消耗后累计百分比”缩放配方时长。
// 注意：本文件不加 #loader reloadable，避免重复注册事件处理器；改动后需重启服务器。
// ============================================================================

import crafttweaker.item.IItemStack;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.Sync;
import native.hellfirepvp.modularmachinery.common.lib.ComponentTypesMM;
import native.hellfirepvp.modularmachinery.common.machine.IOType;
import native.hellfirepvp.modularmachinery.common.tiles.base.TileMultiblockMachineController;
import native.hellfirepvp.modularmachinery.common.util.ItemUtils;
import native.net.minecraft.nbt.NBTTagCompound;
import native.net.minecraftforge.items.IItemHandlerModifiable;

// 主线程内从输入仓真实扣除 1 个火把（物品仓 / 物品流体混合仓均支持），返回实际扣除数量。
function consumeTorchItemSync(tile as TileMultiblockMachineController, item as IItemStack) as int {
    val stack = ItemUtils.copyStackWithSize(item.native, 1);
    for group in tile.getFoundComponents().values {
        for componentTile, processing in group {
            if (componentTile.isInvalid()) { continue; }
            val component = processing.getComponent();
            val componentType = component.getComponentType();
            if (component.getIOType() != IOType.INPUT
                || (componentType != ComponentTypesMM.COMPONENT_ITEM && componentType != ComponentTypesMM.COMPONENT_ITEM_FLUID_GAS)) {
                continue;
            }
            val provided = processing.getProvidedComponent();
            if (isNull(provided) || !(provided instanceof IItemHandlerModifiable)) { continue; }
            if (ItemUtils.consumeAll(provided as IItemHandlerModifiable, stack, null as NBTTagCompound) == 1) {
                return 1;
            }
        }
    }
    return 0;
}

// 完成期原子加速：主线程内先真扣 1 个火把，成功后才累加 torchAccel（上限 100）并强制同步。
function addTorchAccelAtomic(ctrl as IMachineController, item as IItemStack, gain as int) as void {
    if (isNull(ctrl) || isNull(ctrl.world) || ctrl.world.remote) { return; }
    if (!(ctrl instanceof TileMultiblockMachineController)) { return; }
    val tile = ctrl as TileMultiblockMachineController;
    Sync.addSyncTask(function() {
        if (tile.isInvalid() || !tile.isStructureFormed() || ctrl.world.remote) { return; }
        val data = ctrl.customData;
        val map = data.asMap();
        var cur = 0;
        if (!isNull(map["torchAccel"])) {
            cur = map["torchAccel"].asInt();
        }
        if (cur >= 100) { return; }
        if (consumeTorchItemSync(tile, item) != 1) { return; }
        val next = cur + gain;
        map["torchAccel"] = next > 100 ? 100 : next;
        ctrl.customData = data;
        tile.markForUpdateSync();
    });
}

function checkTorchCap(event as RecipeCheckEvent) as void {
    if (verxLib.getTorchAccel(event.controller) >= 100) {
        event.setFailed("§c该机器加速已达上限 100%。");
    }
}

function applyTorchSpeed(ctrl as IMachineController) as void {
    // [性能补丁 2026-12] MachinePostTick 客户端也会触发；totalTick 是服务端权威状态，
    //   客户端写它既无效，又会每 tick 白白遍历一遍 activeRecipeList，这里直接跳过。
    if (ctrl.world.remote) {
        return;
    }
    if (!ctrl.isWorking) {
        return;
    }
    val accel = verxLib.getTorchAccel(ctrl);
    if (accel <= 0) {
        return;
    }
    for ar in ctrl.activeRecipeList {
        if (isNull(ar)) {
            continue;
        }
        if (ar.tick != 1) {
            continue;
        }
        val totalTick = ar.totalTick;
        if (totalTick <= 1) {
            continue;
        }
        val scaled = totalTick * 100 / (100 + accel);
        ar.totalTick = scaled < 1 ? 1 : scaled;
    }
}

function registerTorchUpgrade(machineId as string, tier as int, input as IItemStack, gain as int, tooltip as string) as void {
    RecipeBuilder.newBuilder(machineId + "_torch_speed_" + tier, machineId, 1)
        .addItemInput(input)
        // MMCE 的物品检查与 JEI 仍使用原始物品；原生扣物关闭，改由完成期主线程真扣。
        .addItemModifier(function(ctrl as IMachineController, stack as IItemStack) as IItemStack {
            return null;
        })
        .setParallelized(false)
        .setMaxThreads(1)
        .addRecipeTooltip(tooltip)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            checkTorchCap(event);
        })
        .addFinishHandler(function(event as RecipeFinishEvent) {
            addTorchAccelAtomic(event.controller, input, gain);
        })
        .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
            addTorchAccelAtomic(event.controller, input, gain);
        })
        .build();
}

val TORCH_MACHINES as string[] = [
    "Computing_Matrix_t1",
    "FHXCNS",
    "FXYJS",
    "GNLZ",
    "HECHENG",
    "HXRLC",
    "HXRLCMK2",
    "KCZHQ",
    "KJYS",
    "MDTC",
    "MKMEK",
    "MLHLHH",
    "Neutron_activator",
    "SKDYMK2",
    "TWGJDJT",
    "XLDY",
    "XMFYSLBDJ",
    "alloy_furnace",
    "as_gmjt",
    "as_jhq",
    "as_jnsj",
    "as_thjt",
    "as_wcjt",
    "as_xhjt",
    "as_ysjz",
    "assembly_line",
    "bootes_ritual",
    "computation_center_t1",
    "database_t1",
    "dcfdj",
    "dxhjl",
    "engineering_inscriber",
    "fzj",
    "gyl",
    "gyl_mk2",
    "hengxMK3",
    "hyjhc",
    "hypernet_terminal",
    "iron_centrifuge",
    "jhalloy_furnace",
    "jhjz",
    "jhq",
    "jichu",
    "jxkj",
    "jyrl",
    "kjczgc",
    "kjczgc_mk2",
    "kun",
    "luoxing",
    "lx_Blood_Altar",
    "lx_aosgzt1",
    "lx_chfsh",
    "lx_cmjhjt",
    "lx_cqyjs",
    "lx_dragonsoul_furnace",
    "lx_fsj",
    "lx_fsj_mk2",
    "lx_gdkc",
    "lx_gjdl",
    "lx_gnyjz",
    "lx_gyjt",
    "lx_gyzzj",
    "lx_hgljl",
    "lx_hxclq",
    "lx_hxclq_mk2",
    "lx_jgskj",
    "lx_jhzzs",
    "lx_jjzzq",
    "lx_jnljl",
    "lx_jxxm",
    "lx_jyjgf",
    "lx_loot",
    "lx_lqt",
    "lx_lyjhy",
    "lx_mlc",
    "lx_mxmns",
    "lx_mxyyj",
    "lx_olflc",
    "lx_qxyst",
    "lx_rss",
    "lx_sksdwyj",
    "lx_stellar_crucible",
    "lx_xhjqpt",
    "lx_xnc",
    "lx_yhz",
    "lx_yjc",
    "lx_yjzzc",
    "lx_ysjsq",
    "lx_zmjt",
    "mekFactory",
    "mekandlong",
    "mf",
    "mlyhq",
    "mofayishi",
    "mzlt",
    "numerical_control_machine",
    "pcb",
    "pcbpro",
    "research_station_t1",
    "research_station_t2",
    "shudao",
    "transformer",
    "tudoumolifengche",
    "tuzai",
    "uuwz",
    "wencha",
    "xhjhjt",
    "xhwzyh",
    "xiangjiao_zhongzhi",
    "xkj",
    "xxzrj",
    "yhqd_hcj",
    "ysj",
    "zhandou",
    "zlt",
    "zqs",
    "zwfwjt",
    "zwjlm",
    "zwnjjt",
    "zwwzzh",
    "zzlt"
];

for machineId in TORCH_MACHINES {
    registerTorchUpgrade(machineId, 1, <torcherino:blocktorcherino>, 5, "§6加速升级：§7消耗 §e加速火把 §7×1，整机永久加速 §a+5%§7（上限 §e100%§7）");
    registerTorchUpgrade(machineId, 2, <torcherino:blockcompressedtorcherino>, 30, "§6加速升级：§7消耗 §e压缩加速火把 §7×1，整机永久加速 §a+30%§7（上限 §e100%§7）");
    registerTorchUpgrade(machineId, 3, <torcherino:blockdoublecompressedtorcherino>, 80, "§6加速升级：§7消耗 §e超级压缩加速火把 §7×1，整机永久加速 §a+80%§7（上限 §e100%§7）");
    MMEvents.onMachinePostTick(machineId, function(event as MachineTickEvent) {
        applyTorchSpeed(event.controller);
    });
}
