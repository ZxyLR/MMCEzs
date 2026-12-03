// 矿词研究所（KCZHQ）—— 星型主锚点互换
// MMEvents 处理器随整合包启动注册，修改后需重启服务端或客户端。

import crafttweaker.item.IItemStack;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.SmartInterfaceType;

// ===================== 控制器合成 =====================
recipes.remove(<modularmachinery:kczhq_controller>);
recipes.addShaped("verx_r_29_1", <modularmachinery:kczhq_controller> * 1, [
    [<mekanism:controlcircuit:3>, <thermalfoundation:tome_lexicon>, <mekanism:controlcircuit:3>],
    [<thermalfoundation:tome_lexicon>, <mekanism:machineblock3:3>, <thermalfoundation:tome_lexicon>],
    [<mekanism:controlcircuit:3>, <thermalfoundation:tome_lexicon>, <mekanism:controlcircuit:3>]
]);

recipes.remove(<modularmachinery:kczhq_factory_controller>);
recipes.addShaped("verx_r_29_2", <modularmachinery:kczhq_factory_controller> * 1, [
    [<enderio:item_capacitor_totemic>, <mekanism:speedupgrade>, <enderio:item_capacitor_totemic>],
    [<mekanism:speedupgrade>, <modularmachinery:kczhq_controller>, <mekanism:speedupgrade>],
    [<moreplates:crystalline_pink_slime_gear>, <bloodmagic:base_item_filter:3>, <moreplates:crystalline_pink_slime_gear>]
]);

// ===================== 机器配置 =====================
static machine as string = "KCZHQ";
static recipeCounter as int = 0;
static maxModeValue as int = 1;

static TARGET_PREFIXES as string[] = ["ingot", "ore", "plate", "dust"];

static MOD_PRIORITY as string[] = [
    "minecraft",
    "novaeng_core",
    "thermalfoundation",
    "mekanism",
    "mets",
    "enderio",
    "taiga",
    "tconstruct",
    "astraladditions"
];

MachineModifier.setMaxThreads(machine, 0);
for i in 1 to 12 {
    MachineModifier.addCoreThread(machine, FactoryRecipeThread.createCoreThread("转换线程# " + i));
}

MachineModifier.setMaxParallelism(machine, 50000);
MachineModifier.setInternalParallelism(machine, 4545);

// ===================== 智能数据接口 (mode) =====================
MachineModifier.addSmartInterfaceType(machine,
    SmartInterfaceType.create("mode", 1)
        .setHeaderInfo("§b矿词转换数据接口")
        .setValueInfo("当前模式 §b%.0f")
        .setFooterInfo("§71..N: 主版本 ⇄ 变体(N+1) | 适配数据样板供应器")
        .setJeiTooltip("目标模式 §b%.0f", 1)
        .setNotEqualMessage("§c当前智能数据接口模式与配方不匹配！")
);

MMEvents.onMachinePostTick(machine, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote || ctrl.ticksExisted % 20 != 0) {
        return;
    }

    val iface = ctrl.getSmartInterfaceData("mode");
    val hasIface = isNull(iface) ? 0 : 1;
    val mode = isNull(iface) ? (0 as float) : iface.value;
    val data = ctrl.customData;
    val map = data.asMap();
    val lastHas = isNull(map["hasModeIface"]) ? -1 : map["hasModeIface"].asInt();
    val lastMode = isNull(map["mode"]) ? (-1 as float) : map["mode"].asFloat();

    if (lastHas != hasIface || lastMode != mode) {
        map["hasModeIface"] = hasIface;
        map["mode"] = mode;
        ctrl.customData = data;
    }
});

MMEvents.onControllerGUIRender(machine, function(event as ControllerGUIRenderEvent) {
    val map = event.controller.customData.asMap();
    val hasIface = isNull(map["hasModeIface"]) ? 0 : map["hasModeIface"].asInt();
    val mode = isNull(map["mode"]) ? (0 as float) : map["mode"].asFloat();

    var info as string[] = [
        "§8====== §b矿词研究所 §8======"
    ];

    if (hasIface == 0) {
        info += "§c未检测到智能数据接口 (mode)";
    } else {
        info += "§b当前接口模式: §e" + mode;
    }

    info += "§7核心线程: §e11 §7| 单线程并行: §e4545 §7| 理论并行: §b49995";
    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
});

// ===================== 矿辞过滤与排序 =====================
function isTargetOreName(oreName as string) as bool {
    if (oreName.startsWith("dustSmall") || oreName.startsWith("dustTiny") || oreName.startsWith("plateDense")) {
        return false;
    }

    for prefix in TARGET_PREFIXES {
        if (oreName.startsWith(prefix) && oreName.length > prefix.length) {
            val first = oreName[prefix.length];
            return first >= "A" && first <= "Z";
        }
    }
    return false;
}

function stackKey(item as IItemStack) as string {
    return item.definition.id + ":" + item.metadata;
}

function sanitizeItems(rawItems as IItemStack[]) as IItemStack[] {
    var clean as IItemStack[] = [];
    val seen as IItemStack[string] = {};
    for item in rawItems {
        if (isNull(item) || item.isEmpty || item.metadata == 32767 || item.hasTag) {
            continue;
        }

        val key = stackKey(item);
        if (!isNull(seen[key])) {
            continue;
        }
        seen[key] = item;
        clean += item * 1;
    }
    return clean;
}

function sortItems(items as IItemStack[]) as void {
    var i = 1;
    while (i < items.length) {
        val item = items[i];
        val key = stackKey(item);
        var index = i;
        while (index > 0 && key < stackKey(items[index - 1])) {
            items[index] = items[index - 1];
            index -= 1;
        }
        items[index] = item;
        i += 1;
    }
}

function pickPrimaryIndex(items as IItemStack[]) as int {
    // 同一优先模组存在多个变体时，取排序键最小的一个。
    for modId in MOD_PRIORITY {
        for index, item in items {
            if (item.definition.owner == modId) {
                return index;
            }
        }
    }
    return 0;
}

// ===================== 星型互换配方 =====================
function addConversionRecipe(tag as string, modeVal as int, src as IItemStack, dst as IItemStack, tip as string) as void {
    RecipeBuilder.newBuilder(tag + "_" + recipeCounter, machine, 1)
        .addItemInput(src)
        .addSmartInterfaceDataInput("mode", modeVal, modeVal)
        .addItemOutput(dst)
        .addRecipeTooltip(tip)
        .setMaxThreads(1)
        .build();
    recipeCounter += 1;
}

function registerOreGroup(tag as string, rawItems as IItemStack[]) as void {
    val items = sanitizeItems(rawItems);
    if (items.length < 2) {
        return;
    }

    sortItems(items);
    val primaryIndex = pickPrimaryIndex(items);
    val primary = items[primaryIndex];
    var variants as IItemStack[] = [];
    for index, item in items {
        if (index != primaryIndex) {
            variants += item;
        }
    }

    if (variants.length > maxModeValue) {
        maxModeValue = variants.length;
    }

    for i, variant in variants {
        val modeVal = i + 1;
        addConversionRecipe(
            tag, modeVal, primary, variant,
            "§b[模式 " + modeVal + "] §7主版本 -> §e" + variant.definition.owner
        );
        addConversionRecipe(
            tag, modeVal, variant, primary,
            "§a[模式 " + modeVal + "] §7归位主版本 -> §e" + primary.definition.owner
        );
    }
}

for entry in oreDict.entries {
    val oreName = entry.name;
    if (isTargetOreName(oreName)) {
        registerOreGroup("oredict", entry.itemArray);
    }
}

// ===================== 手动补漏矿辞对 =====================
function registerManualPair(itemA as IItemStack, itemB as IItemStack) as void {
    val pair as IItemStack[] = [itemA, itemB];
    registerOreGroup("manual", pair);
}

registerManualPair(<mets:titanium_plate>, <jaopca:item_platetitanium>);
