import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import crafttweaker.item.IItemStack;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;

// ===================== 配置变量 =====================
// 统一配置倍率参数，方便后续修改
val QUANTITY_MULTIPLIER = 8;    // 物品数量倍率（原×8）
val CHANCE_MULTIPLIER = 2 as float;      // 概率倍率（原×2）
val MAX_CHANCE = 1.0 as float;           // 概率上限（避免超过100%）
val ENERGY_PER_TICK = 21024;    // 每tick能耗
val PROCESS_TIME = 20;          // 配方处理时间
val MACHINE_ID = "mf";          // 磨粉机机器ID
val MAX_THREADS = 1;            // 单配方最大线程数：同一配方只允许 1 条线程（不同配方仍可用满机器 32 线程）

// ===================== 基础设置 =====================
// 为磨粉机控制器添加 tooltip 说明


// ===================== 工厂控制器（多线程） =====================
// 机器 JSON 已加 "has-factory": true，会额外注册工厂控制器。
// 只有工厂控制器才有线程列表；集成控制器永远只有 1 条线程，改多少 setMaxThreads 都没用。

// 集成控制器 = 控制器 + 科技金卡（与 集成控制器配方.zs 里的其它机器一致）
recipes.remove(<modularmachinery:mf_factory_controller>);
recipes.addShaped("verx_r_901_1", <modularmachinery:mf_factory_controller> * 1, [[<modularmachinery:mf_controller>, <contenttweaker:meng_kp1>, null], [null, null, null], [null, null, null]]);

// 设置磨粉机（mf）的并行数和最大线程
MachineModifier.setInternalParallelism(MACHINE_ID, 32);
MachineModifier.setMaxParallelism(MACHINE_ID, 512);   // 并行上限 512：基础 256，科技金卡每张 +256（最高 512）
MachineModifier.setMaxThreads(MACHINE_ID, 32);        // 机器线程上限 32：基础可用 8，科技金卡每张解锁 +16（最高 32）

// 并行安装核心线程（科技金卡升级）
MachineModifier.addCoreThread(MACHINE_ID, FactoryRecipeThread.createCoreThread("§e并行安装").addRecipe("mf_parallel_upgrade"));

// ===================== 工作模式（智能数据接口） =====================
// 结构里控制器左侧 1 格 (1,0,0) 已改为 modularmachinery:blocksmartinterface。
// 1 = 无尽磨珠模式：只执行带无限磨珠输入的 _catalyst 配方
// 2 = 普通处理模式：只执行不带磨珠的普通配方
val MODE_BALL = 1;
val MODE_NORMAL = 2;
val MODE_BALL_LONG = 3;   // 无尽磨珠模式 + 长耗时
val MODE_NORMAL_LONG = 4; // 普通处理模式 + 长耗时

MachineModifier.addSmartInterfaceType(MACHINE_ID,
    SmartInterfaceType.create("mode", MODE_NORMAL)
        .setHeaderInfo("§b工作模式设置")
        .setValueInfo("当前模式 §b%.0f")
        .setFooterInfo("§71=磨珠 §72=普通 §73=磨珠+长耗时 §74=普通+长耗时")
        .setJeiTooltip("工作模式 §b%.0f", 1)
        .setNotEqualMessage("§c当前工作模式与配方不匹配！")
);

MMEvents.onMachinePostTick(MACHINE_ID, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    // [性能补丁 2026-12] 客户端同样会收到 MachinePostTick：模式夹取与 customData 写回都是服务端状态，
    //   客户端跳过可省掉每 tick 的 NBT<->IData 深转（原实现只在服务端有意义）。
    if (ctrl.world.remote) {
        return;
    }
    val iface = ctrl.getSmartInterfaceData("mode");
    var mode = isNull(iface) ? 2 : iface.value as int;
    if (mode < 1) { mode = 1; iface.value = mode; }
    else if (mode > 4) { mode = 4; iface.value = mode; }
    // 长耗时模式（3/4）：每条线程启动后的第一 tick 把总时长拉到 600 tick（30 秒）
    if (mode >= 3 && ctrl.isWorking) {
        for ar in ctrl.activeRecipeList {
            if (isNull(ar)) { continue; }
            if (ar.registryName == "mf_parallel_upgrade") { continue; }
            if (ar.tick <= 1 && ar.totalTick != 600) { ar.totalTick = 600; }
        }
    }
    if (ctrl.ticksExisted % 20 != 0) {
        return;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    val last = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    if (last != mode) { map["mode"] = mode; ctrl.customData = data; }
});

MMEvents.onControllerGUIRender(MACHINE_ID, function(event as ControllerGUIRenderEvent) {
    val map = event.controller.customData.asMap();
    val mode = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    var name = "§c未初始化";
    if (mode == 1) { name = "§b无尽磨珠模式"; }
    else if (mode == 2) { name = "§a普通处理模式"; }
    else if (mode == 3) { name = "§b无尽磨珠模式 §7+ §e长耗时处理"; }
    else if (mode == 4) { name = "§a普通处理模式 §7+ §e长耗时处理"; }
    var info as string[] = ["§l§7当前工作模式: " + name];
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

function currentMode(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();
    val m = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    if (m < 1) { return 1; }
    if (m > 4) { return 4; }
    return m;
}

// 配方门禁：磨珠配方只在模式 1 允许，普通配方只在模式 2 允许
// 并行升级：读 NBT 卡片数，1024 基础 + 388/张，最高 2576
// 并行升级：读 NBT 卡片数，基础 256 + 256/张，最高 512
function syncMfParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    if (isNull(recipe)) { return; }
    val map = ctrl.customData.asMap();
    var cards = isNull(map["mf_parallel_cards"]) ? 0 : map["mf_parallel_cards"].asInt();
    if (cards < 0) { cards = 0; }
    if (cards > 2) { cards = 2; }
    var parallel = 256 + cards * 256;
    if (parallel > 512) { parallel = 512; }
    verxParallel.syncCustom(ctrl, recipe, parallel);
}

function addMfParallelCard(ctrl as IMachineController) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    var cards = isNull(map["mf_parallel_cards"]) ? 0 : map["mf_parallel_cards"].asInt();
    if (cards < 2) { cards = cards + 1; }
    map["mf_parallel_cards"] = cards;
    ctrl.customData = data;
}

function checkRecipeMode(event as RecipeCheckEvent) as void {
    if (isNull(event.activeRecipe)) { return; }
    val name = event.activeRecipe.registryName;
    syncMfParallel(event.controller, event.activeRecipe);
    // 线程数门禁：基础 8 条，每张金卡 +16，最高 32
    val m = event.controller.customData.asMap();
    val cards = isNull(m["mf_parallel_cards"]) ? 0 : m["mf_parallel_cards"].asInt();
    var allowed = 8 + cards * 16;
    if (allowed > 32) { allowed = 32; }
    if (event.controller.activeRecipeList.length >= allowed) {
        event.setFailed("§c线程未解锁：当前科技金卡 " + cards + " 张，最多同时 " + allowed + " 条线程（并行安装金卡可解锁更多线程）");
        return;
    }
    val needBall = name.endsWith("_catalyst");
    val mode = currentMode(event.controller);
    if (needBall && mode != 1 && mode != 3) {
        event.setFailed("§c当前是普通处理模式，带磨珠的配方已停用（智能数据接口切到 1 或 3 即可启用）");
    } else if (!needBall && mode != 2 && mode != 4) {
        event.setFailed("§c当前是无尽磨珠模式，普通配方已停用（智能数据接口切到 2 或 4 即可启用）");
    }
}

// 定义催化剂（无限磨珠）并添加 tooltip
val CatalystItem as IItemStack = <avaritiaio:grindingballinfinity>;
CatalystItem.addTooltip("§9产物增加数量 §6x" + QUANTITY_MULTIPLIER + "§f");
CatalystItem.addTooltip("§9产物增加概率 §6x" + CHANCE_MULTIPLIER + "§f");

// ===================== 工具函数（简化配方编写） =====================
// 计算概率（不超过MAX_CHANCE上限）
function calculateChance(baseChance as float) as float {
	val CHANCE_MULTIPLIER = 2 as float;      // 概率倍率（原×2）
	val MAX_CHANCE = 1.0 as float;           // 概率上限（避免超过100%）
    val newChance = baseChance * CHANCE_MULTIPLIER;
    return newChance > MAX_CHANCE ? MAX_CHANCE : newChance;
}

//漩涡合金磨粉机控制器 —— 2026-10-02 已「移动」到高新科研场（lx_yjc）制成，原 3x3 有序合成删除。
//新配方见 scripts/模块化配方/改动/高新科研场.zs 末尾：
//  60t / 5,120,000 FE·t⁻¹ / dlbsky_liquid×100 / 8 种材料（星夜电路板·灵宝块·能量核心·线圈·
//  宇宙合金·简并态中子板·恒星合金块·科技核心）。


// ===================== 配方定义 =====================
// ========== mf_1 基础配方（无磨珠） ==========
RecipeBuilder.newBuilder("mf_1", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:bedrock>)
    .addItemOutput(<minecraft:bedrock>)
    .addItemOutput(<enderio:item_material:20>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_1 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_1_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:bedrock>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:bedrock>)
    .addItemOutput(<enderio:item_material:20>*QUANTITY_MULTIPLIER)
    .addItemOutput(<minecraft:bedrock>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .addItemOutput(<enderio:item_material:20>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_2 基础配方（无磨珠） ==========
RecipeBuilder.newBuilder("mf_2", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<astralsorcery:blockcustomsandore>)
    .addItemOutput(<astralsorcery:itemcraftingcomponent>*2)
    .addItemOutput(<astralsorcery:itemcraftingcomponent>).setChance(0.7)
    .addItemOutput(<minecraft:cobblestone>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_2 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_2_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<astralsorcery:blockcustomsandore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<astralsorcery:itemcraftingcomponent>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<astralsorcery:itemcraftingcomponent>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.7))
    .addItemOutput(<minecraft:cobblestone>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_3 基础配方（无磨珠） ==========
RecipeBuilder.newBuilder("mf_3", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:oreblock:3>)
    .addItemOutput(<mekanism:fluoriteclump>*2)
    .addItemOutput(<mekanism:fluoriteclump>).setChance(0.7)
    .addItemOutput(<minecraft:end_stone>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_3 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_3_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<mekanism:oreblock:3>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<mekanism:fluoriteclump>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<mekanism:fluoriteclump>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.7))
    .addItemOutput(<minecraft:end_stone>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_4 基础配方（无磨珠） ==========
RecipeBuilder.newBuilder("mf_4", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:wheat>)
    .addItemOutput(<appliedenergistics2:material:4>)
    .addItemOutput(<minecraft:wheat_seeds>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_4 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_4_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:wheat>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<appliedenergistics2:material:4>*QUANTITY_MULTIPLIER)
    .addItemOutput(<minecraft:wheat_seeds>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_5 基础配方（无磨珠） ==========
RecipeBuilder.newBuilder("mf_5", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:coal:1>)
    .addItemOutput(<thermalfoundation:material:768>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_5 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_5_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:coal:1>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:768>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_7 基础配方 ==========
RecipeBuilder.newBuilder("mf_7", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:logWood>)
    .addItemOutput(<mekanism:sawdust>).setMinMaxAmount(1,4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_7 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_7_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:logWood>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<mekanism:sawdust>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 4*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_7_2 基础配方 ==========
RecipeBuilder.newBuilder("mf_7_2", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:plankWood>)
    .addItemOutput(<mekanism:sawdust>).setChance(0.9)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_7_2 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_7_2_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:plankWood>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<mekanism:sawdust>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.9))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_8 基础配方 ==========
RecipeBuilder.newBuilder("mf_8", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:stone>)
    .addItemOutput(<minecraft:cobblestone>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_8 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_8_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:stone>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:cobblestone>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_9 基础配方 ==========
RecipeBuilder.newBuilder("mf_9", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:cobblestone>)
    .addItemOutput(<minecraft:gravel>).setChance(0.9)
    .addItemOutput(<minecraft:gravel>).setChance(0.6)
    .addItemOutput(<minecraft:sand>).setChance(0.2)
    .addItemOutput(<minecraft:flint>).setChance(0.1)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_9 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_9_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:cobblestone>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:gravel>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.9))
    .addItemOutput(<minecraft:gravel>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.6))
    .addItemOutput(<minecraft:sand>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .addItemOutput(<minecraft:flint>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_10 基础配方 ==========
RecipeBuilder.newBuilder("mf_10", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:sandstone>)
    .addItemOutput(<minecraft:sand>*2)
    .addItemOutput(<minecraft:sand>*2).setChance(0.8)
    .addItemOutput(<thermalfoundation:material:772>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_10 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_10_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:sandstone>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:sand>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:sand>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.8))
    .addItemOutput(<thermalfoundation:material:772>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_11 基础配方 ==========
RecipeBuilder.newBuilder("mf_11", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:netherrack>)
    .addItemOutput(<thermalfoundation:material:771>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_11 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_11_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:netherrack>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:771>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_12 基础配方 ==========
RecipeBuilder.newBuilder("mf_12", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:blaze_rod>)
    .addItemOutput(<minecraft:blaze_powder>*4)
    .addItemOutput(<thermalfoundation:material:771>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_12 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_12_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:blaze_rod>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:blaze_powder>*(4*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:771>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_13 基础配方 ==========
RecipeBuilder.newBuilder("mf_13", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:glowstone>)
    .addItemOutput(<minecraft:glowstone_dust>*3)
    .addItemOutput(<minecraft:glowstone_dust>).setChance(0.9)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_13 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_13_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:glowstone>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:glowstone_dust>*(3*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:glowstone_dust>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.9))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_14 基础配方 ==========
RecipeBuilder.newBuilder("mf_14", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:bone>)
    .addItemOutput(<minecraft:dye:15>*6)
    .addItemOutput(<minecraft:dye:15>*2).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_14 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_14_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:bone>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:15>*(6*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:dye:15>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_15 基础配方 ==========
RecipeBuilder.newBuilder("mf_15", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:bone_block>)
    .addItemOutput(<minecraft:dye:15>*9)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_15 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_15_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:bone_block>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:15>*(9*QUANTITY_MULTIPLIER))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_16 基础配方 ==========
RecipeBuilder.newBuilder("mf_16", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:clay>)
    .addItemOutput(<minecraft:clay_ball>*2)
    .addItemOutput(<minecraft:clay_ball>).setChance(0.2)
    .addItemOutput(<appliedenergistics2:material:5>*2).setChance(0.9)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_16 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_16_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:clay>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:clay_ball>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:clay_ball>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .addItemOutput(<appliedenergistics2:material:5>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.9))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_17 基础配方 ==========
RecipeBuilder.newBuilder("mf_17", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:wool>)
    .addItemOutput(<minecraft:string>*3)
    .addItemOutput(<minecraft:string>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_17 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_17_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:wool>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:string>*(3*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:string>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_18 基础配方 ==========
RecipeBuilder.newBuilder("mf_18", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:blockQuartz>)
    .addItemOutput(<minecraft:quartz>*2)
    .addItemOutput(<minecraft:quartz>*2).setChance(0.5)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_18 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_18_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:blockQuartz>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:quartz>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:quartz>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.5))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_19 基础配方 ==========
RecipeBuilder.newBuilder("mf_19", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:yellow_flower>)
    .addItemOutput(<minecraft:dye:11>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_19 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_19_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:yellow_flower>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:11>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_20 基础配方 ==========
RecipeBuilder.newBuilder("mf_20", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower>)
    .addItemOutput(<minecraft:dye:1>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_20 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_20_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:1>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_21 基础配方 ==========
RecipeBuilder.newBuilder("mf_21", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:1>)
    .addItemOutput(<minecraft:dye:12>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_21 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_21_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:1>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:12>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_22 基础配方 ==========
RecipeBuilder.newBuilder("mf_22", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:2>)
    .addItemOutput(<minecraft:dye:13>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_22 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_22_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:2>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:13>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_23 基础配方 ==========
RecipeBuilder.newBuilder("mf_23", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:3>)
    .addItemOutput(<minecraft:dye:7>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_23 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_23_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:3>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:7>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_24 基础配方 ==========
RecipeBuilder.newBuilder("mf_24", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:7>)
    .addItemOutput(<minecraft:dye:9>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_24 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_24_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:7>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:9>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_25 基础配方 ==========
RecipeBuilder.newBuilder("mf_25", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:8>)
    .addItemOutput(<minecraft:dye:7>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_25 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_25_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:8>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:7>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_26 基础配方 ==========
RecipeBuilder.newBuilder("mf_26", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:deadbush>)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1,3)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_26 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_26_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:deadbush>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_27 基础配方 ==========
RecipeBuilder.newBuilder("mf_27", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:deadbush>)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1,3)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_27 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_27_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:deadbush>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_28 基础配方 ==========
RecipeBuilder.newBuilder("mf_28", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:tallgrass:1>)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.1)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_28 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_28_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:tallgrass:1>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_29 基础配方 ==========
RecipeBuilder.newBuilder("mf_29", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:tallgrass:2>)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.1)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_29 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_29_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:tallgrass:2>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:47>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_30 基础配方 ==========
RecipeBuilder.newBuilder("mf_30", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:treeLeaves>)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1,2)
    .addItemOutput(<enderio:item_material:47>).setChance(0.04)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_30 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_30_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:treeLeaves>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 2*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:47>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.04))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_31 基础配方 ==========
RecipeBuilder.newBuilder("mf_31", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:vine>)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1,2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_31 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_31_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:vine>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 2*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_32 基础配方 ==========
RecipeBuilder.newBuilder("mf_32", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:cactus>)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(3,12)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_32 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_32_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:cactus>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(3*QUANTITY_MULTIPLIER, 12*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_33 基础配方 ==========
RecipeBuilder.newBuilder("mf_33", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:waterlily>)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(3,6)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_33 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_33_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:waterlily>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(3*QUANTITY_MULTIPLIER, 6*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_34 基础配方 ==========
RecipeBuilder.newBuilder("mf_34", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:4>)
    .addItemOutput(<minecraft:dye:1>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_34 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_34_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:4>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:1>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_35 基础配方 ==========
RecipeBuilder.newBuilder("mf_35", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:5>)
    .addItemOutput(<minecraft:dye:14>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_35 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_35_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:5>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:14>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_36 基础配方 ==========
RecipeBuilder.newBuilder("mf_36", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:6>)
    .addItemOutput(<minecraft:dye:7>).setMinMaxAmount(1,3)
    .addItemOutput(<enderio:item_material:46>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_36 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_36_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:red_flower:6>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:7>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_37 基础配方 ==========
RecipeBuilder.newBuilder("mf_37", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant>)
    .addItemOutput(<minecraft:dye:11>).setMinMaxAmount(1,5)
    .addItemOutput(<enderio:item_material:46>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_37 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_37_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:11>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 5*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_38 基础配方 ==========
RecipeBuilder.newBuilder("mf_38", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:1>)
    .addItemOutput(<minecraft:dye:13>).setMinMaxAmount(1,5)
    .addItemOutput(<enderio:item_material:46>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_38 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_38_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:1>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:13>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 5*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_39 基础配方 ==========
RecipeBuilder.newBuilder("mf_39", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:2>)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1,5)
    .addItemOutput(<enderio:item_material:47>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_39 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_39_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:2>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 5*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:47>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_40 基础配方 ==========
RecipeBuilder.newBuilder("mf_40", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:3>)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1,5)
    .addItemOutput(<enderio:item_material:47>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_40 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_40_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:3>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:46>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 5*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:47>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_41 基础配方 ==========
RecipeBuilder.newBuilder("mf_41", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:4>)
    .addItemOutput(<minecraft:dye:1>).setMinMaxAmount(1,5)
    .addItemOutput(<enderio:item_material:46>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_41 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_41_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:4>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:1>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 5*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_42 基础配方 ==========
RecipeBuilder.newBuilder("mf_42", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:5>)
    .addItemOutput(<minecraft:dye:9>).setMinMaxAmount(1,5)
    .addItemOutput(<enderio:item_material:46>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_42 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_42_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:double_plant:5>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:9>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 5*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:item_material:46>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_43 基础配方 ==========
RecipeBuilder.newBuilder("mf_43", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:reeds>)
    .addItemOutput(<minecraft:sugar>).setMinMaxAmount(1,3)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_43 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_43_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:reeds>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:sugar>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 3*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_44 基础配方 ==========
RecipeBuilder.newBuilder("mf_44", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:prismarine_shard>)
    .addItemOutput(<minecraft:prismarine_crystals>).setMinMaxAmount(1,2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_44 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_44_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:prismarine_shard>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:prismarine_crystals>).setMinMaxAmount(1*QUANTITY_MULTIPLIER, 2*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_45 基础配方 ==========
RecipeBuilder.newBuilder("mf_45", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreIron>)
    .addItemOutput(<thermalfoundation:material>*2)
    .addItemOutput(<thermalfoundation:material:65>).setChance(0.1)
    .addItemOutput(<thermalfoundation:material:69>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_45 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_45_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreIron>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:65>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .addItemOutput(<thermalfoundation:material:69>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_46 基础配方 ==========
RecipeBuilder.newBuilder("mf_46", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreGold>)
    .addItemOutput(<thermalfoundation:material:1>*2)
    .addItemOutput(<thermalfoundation:material:64>).setChance(0.4)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_46 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_46_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreGold>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:1>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:64>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_47 基础配方 ==========
RecipeBuilder.newBuilder("mf_47", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreCopper>)
    .addItemOutput(<thermalfoundation:material:64>*2)
    .addItemOutput(<thermalfoundation:material:1>).setChance(0.24)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_47 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_47_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreCopper>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:64>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:1>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.24))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_48 基础配方 ==========
RecipeBuilder.newBuilder("mf_48", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreTin>)
    .addItemOutput(<thermalfoundation:material:65>*2)
    .addItemOutput(<thermalfoundation:material>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_48 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_48_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreTin>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:65>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_49 基础配方 ==========
RecipeBuilder.newBuilder("mf_49", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreLead>)
    .addItemOutput(<thermalfoundation:material:67>*2)
    .addItemOutput(<thermalfoundation:material:66>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_49 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_49_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreLead>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:67>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:66>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_50 基础配方 ==========
RecipeBuilder.newBuilder("mf_50", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreSilver>)
    .addItemOutput(<thermalfoundation:material:66>*2)
    .addItemOutput(<thermalfoundation:material:67>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_50 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_50_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreSilver>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:66>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:67>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_51 基础配方 ==========
RecipeBuilder.newBuilder("mf_51", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreNickel>)
    .addItemOutput(<thermalfoundation:material:69>*2)
    .addItemOutput(<thermalfoundation:material:70>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_51 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_51_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreNickel>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:69>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:70>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_52 基础配方 ==========
RecipeBuilder.newBuilder("mf_52", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreAluminum>)
    .addItemOutput(<thermalfoundation:material:68>*2)
    .addItemOutput(<thermalfoundation:material>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_52 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_52_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreAluminum>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:68>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_53 基础配方 ==========
RecipeBuilder.newBuilder("mf_53", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreCoal>)
    .addItemOutput(<minecraft:coal>*3)
    .addItemOutput(<thermalfoundation:material:768>).setChance(0.80)
    .addItemOutput(<minecraft:diamond>).setChance(0.02)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_53 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_53_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreCoal>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:coal>*(3*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:768>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.80))
    .addItemOutput(<minecraft:diamond>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.02))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_54 基础配方 ==========
RecipeBuilder.newBuilder("mf_54", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreRedstone>)
    .addItemOutput(<minecraft:redstone>*8)
    .addItemOutput(<minecraft:redstone>).setChance(0.40)
    .addItemOutput(<appliedenergistics2:material:5>).setChance(0.9)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_54 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_54_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreRedstone>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:redstone>*(8*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:redstone>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .addItemOutput(<appliedenergistics2:material:5>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.9))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_55 基础配方 ==========
RecipeBuilder.newBuilder("mf_55", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreDiamond>)
    .addItemOutput(<minecraft:diamond>*2)
    .addItemOutput(<minecraft:diamond>).setChance(0.50)
    .addItemOutput(<thermalfoundation:material:768>).setChance(0.1)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_55 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_55_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreDiamond>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:diamond>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:diamond>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.50))
    .addItemOutput(<thermalfoundation:material:768>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_56 基础配方 ==========
RecipeBuilder.newBuilder("mf_56", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreEmerald>)
    .addItemOutput(<minecraft:emerald>*2)
    .addItemOutput(<minecraft:emerald>).setChance(0.50)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_56 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_56_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreEmerald>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:emerald>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:emerald>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.50))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_57 基础配方 ==========
RecipeBuilder.newBuilder("mf_57", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreLapis>)
    .addItemOutput(<minecraft:dye:4>*8)
    .addItemOutput(<minecraft:dye:4>).setChance(0.40)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_57 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_57_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreLapis>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:dye:4>*(8*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:dye:4>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_58 基础配方 ==========
RecipeBuilder.newBuilder("mf_58", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreQuartz>)
    .addItemOutput(<minecraft:quartz>*2)
    .addItemOutput(<appliedenergistics2:material:3>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_58 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_58_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreQuartz>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:quartz>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<appliedenergistics2:material:3>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_59 基础配方 ==========
RecipeBuilder.newBuilder("mf_59", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:quartz_ore>)
    .addItemOutput(<appliedenergistics2:material>*2)
    .addItemOutput(<appliedenergistics2:material:2>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_59 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_59_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:quartz_ore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<appliedenergistics2:material>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<appliedenergistics2:material:2>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_60 基础配方 ==========
RecipeBuilder.newBuilder("mf_60", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:charged_quartz_ore>)
    .addItemOutput(<appliedenergistics2:material:1>*2)
    .addItemOutput(<appliedenergistics2:material:2>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_60 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_60_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:charged_quartz_ore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<appliedenergistics2:material:1>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<appliedenergistics2:material:2>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_61 基础配方 ==========
RecipeBuilder.newBuilder("mf_61", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreAmber>)
    .addItemOutput(<thaumcraft:amber>*2)
    .addItemOutput(<thaumcraft:amber>).setChance(0.90)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_61 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_61_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreAmber>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thaumcraft:amber>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thaumcraft:amber>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.90))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_62 基础配方 ==========
RecipeBuilder.newBuilder("mf_62", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:orePlatinum>)
    .addItemOutput(<thermalfoundation:material:70>*2)
    .addItemOutput(<thermalfoundation:material:71>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_62 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_62_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:orePlatinum>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:70>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:71>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_63 基础配方 ==========
RecipeBuilder.newBuilder("mf_63", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore:8>)
    .addItemOutput(<thermalfoundation:material:72>*2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_63 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_63_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore:8>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:72>*(2*QUANTITY_MULTIPLIER))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_64 基础配方 ==========
RecipeBuilder.newBuilder("mf_64", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreOsmium>)
    .addItemOutput(<mekanism:dust:2>*2)
    .addItemOutput(<mekanism:dust:2>).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_64 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_64_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreOsmium>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<mekanism:dust:2>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<mekanism:dust:2>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_65 基础配方 ==========
RecipeBuilder.newBuilder("mf_65", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<tconstruct:ore:1>)
    .addItemOutput(<enderio:item_material:30>*2)
    .addItemOutput(<minecraft:netherrack>).setChance(0.40)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_65 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_65_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<tconstruct:ore:1>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:30>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:netherrack>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_66 基础配方 ==========
RecipeBuilder.newBuilder("mf_66", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<tconstruct:ore>)
    .addItemOutput(<enderio:item_material:31>*2)
    .addItemOutput(<minecraft:netherrack>).setChance(0.40)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_66 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_66_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<tconstruct:ore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:31>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:netherrack>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_68 基础配方 ==========
RecipeBuilder.newBuilder("mf_68", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreUranium>)
    .addItemOutput(<mekanism:dust:7>*2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_68 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_68_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreUranium>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<mekanism:dust:7>*(2*QUANTITY_MULTIPLIER))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_69 基础配方 ==========
RecipeBuilder.newBuilder("mf_69", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreTitanium>)
    .addItemOutput(<mets:titanium_dust>*2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_69 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_69_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreTitanium>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<mets:titanium_dust>*(2*QUANTITY_MULTIPLIER))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_70 基础配方 ==========
RecipeBuilder.newBuilder("mf_70", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<draconicevolution:draconium_ore>)
    .addItemOutput(<draconicevolution:draconium_dust>*1).setMinMaxAmount(3,7)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_70 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_70_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<draconicevolution:draconium_ore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<draconicevolution:draconium_dust>*1).setMinMaxAmount(3*QUANTITY_MULTIPLIER, 7*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_71 基础配方 ==========
RecipeBuilder.newBuilder("mf_71", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore_fluid:4>)
    .addItemOutput(<thermalfoundation:material:895>*2)
    .addItemOutput(<thermalfoundation:material:895>*2).setChance(0.50)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_71 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_71_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore_fluid:4>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:895>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:895>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.50))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_72 基础配方 ==========
RecipeBuilder.newBuilder("mf_72", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreClathrateOilSand>)
    .addItemOutput(<thermalfoundation:material:892>*2)
    .addItemOutput(<thermalfoundation:material:892>*2).setChance(0.50)
    .addItemOutput(<thermalfoundation:material:833>).setChance(0.40)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_72 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_72_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreClathrateOilSand>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:892>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:892>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.50))
    .addItemOutput(<thermalfoundation:material:833>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_73 基础配方 ==========
RecipeBuilder.newBuilder("mf_73", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore_fluid:2>)
    .addItemOutput(<thermalfoundation:material:893>*2)
    .addItemOutput(<thermalfoundation:material:893>*2).setChance(0.50)
    .addItemOutput(<thermalfoundation:material:866>).setChance(0.90)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_73 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_73_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore_fluid:2>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:893>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:893>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.50))
    .addItemOutput(<thermalfoundation:material:866>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.90))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_74 基础配方 ==========
RecipeBuilder.newBuilder("mf_74", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore_fluid:3>)
    .addItemOutput(<thermalfoundation:material:894>*2)
    .addItemOutput(<thermalfoundation:material:894>*2).setChance(0.50)
    .addItemOutput(<thermalfoundation:material:771>).setChance(0.90)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_74 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_74_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore_fluid:3>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:894>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:894>*(2*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.50))
    .addItemOutput(<thermalfoundation:material:771>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.90))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_75 基础配方 ==========
RecipeBuilder.newBuilder("mf_75", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreIridium>)
    .addItemOutput(<thermalfoundation:material:71>*2)
    .addItemOutput(<thermalfoundation:material:70>*1).setChance(0.20)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_75 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_75_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreIridium>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<thermalfoundation:material:71>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:70>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_76 基础配方 ==========
RecipeBuilder.newBuilder("mf_76", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<astralsorcery:blockcustomore:1>)
    .addItemOutput(<astralsorcery:itemcraftingcomponent:2>*2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_76 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_76_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<astralsorcery:blockcustomore:1>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<astralsorcery:itemcraftingcomponent:2>*(2*QUANTITY_MULTIPLIER))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_78 基础配方 ==========
RecipeBuilder.newBuilder("mf_78", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:sand>)
    .addItemOutput(<appliedenergistics2:material:5>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_78 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_78_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:sand>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<appliedenergistics2:material:5>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_79 基础配方 ==========
RecipeBuilder.newBuilder("mf_79", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:14>)
    .addItemOutput(<enderio:item_material:36>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_79 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_79_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:14>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:36>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_80 基础配方 ==========
RecipeBuilder.newBuilder("mf_80", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:15>)
    .addItemOutput(<enderio:item_material:35>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_80 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_80_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:15>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:35>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_81 基础配方 ==========
RecipeBuilder.newBuilder("mf_81", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:16>)
    .addItemOutput(<enderio:item_material:37>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_81 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_81_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:16>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:37>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_82 基础配方 ==========
RecipeBuilder.newBuilder("mf_82", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:19>)
    .addItemOutput(<enderio:item_material:34>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_82 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_82_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:19>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:34>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_83 基础配方 ==========
RecipeBuilder.newBuilder("mf_83", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:20>)
    .addItemOutput(<enderio:block_infinity_fog>)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_83 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_83_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:20>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:block_infinity_fog>*QUANTITY_MULTIPLIER)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_84 基础配方 ==========
RecipeBuilder.newBuilder("mf_84", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:76>)
    .addItemOutput(<enderio:block_holier_fog>)
    .addItemOutput(<minecraft:glowstone_dust>).setChance(0.2)
    .addItemOutput(<minecraft:clay_ball>).setChance(0.2)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_84 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_84_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:item_material:76>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:block_holier_fog>*QUANTITY_MULTIPLIER)
    .addItemOutput(<minecraft:glowstone_dust>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .addItemOutput(<minecraft:clay_ball>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_85 基础配方 ==========
RecipeBuilder.newBuilder("mf_85", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:block_infinity>)
    .addItemOutput(<enderio:item_material:20>)
    .addItemOutput(<enderio:block_infinity_fog>).setChance(0.1)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_85 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_85_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<enderio:block_infinity>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<enderio:item_material:20>*QUANTITY_MULTIPLIER)
    .addItemOutput(<enderio:block_infinity_fog>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();


// ========== mf_86 基础配方 ==========
RecipeBuilder.newBuilder("mf_86", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<rftools:dimensional_shard_ore>)
    .addItemOutput(<rftools:dimensional_shard>*4)
    .addItemOutput(<rftools:dimensional_shard>*3).setChance(0.15)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_86 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_86_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<rftools:dimensional_shard_ore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<rftools:dimensional_shard>*(4*QUANTITY_MULTIPLIER))
    .addItemOutput(<rftools:dimensional_shard>*(3*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.15))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();



// ========== mf_88 基础配方 ==========
RecipeBuilder.newBuilder("mf_88", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<biomesoplenty:gem_ore>)
    .addItemOutput(<ore:gemAmethyst>*2)
    .addItemOutput(<ore:gemAmethyst>*1).setChance(0.5)
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();

// ========== mf_88 增强配方（带磨珠） ==========
RecipeBuilder.newBuilder("mf_88_catalyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<biomesoplenty:gem_ore>)
    .addItemInput(CatalystItem*10).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<ore:gemAmethyst>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<ore:gemAmethyst>*(1*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.5))
    .setMaxThreads(MAX_THREADS)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { checkRecipeMode(event); })
    .build();
// ========== 并行安装（科技金卡） ==========
RecipeBuilder.newBuilder("mf_parallel_upgrade", MACHINE_ID, 1)
    .setThreadName("§e并行安装")
    .addItemInput(<contenttweaker:meng_kp1>)
    .setParallelized(false)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val map = event.controller.customData.asMap();
        val cards = isNull(map["mf_parallel_cards"]) ? 0 : map["mf_parallel_cards"].asInt();
        if (cards >= 2) {
            event.setFailed("§c并行安装已达上限（2 张科技金卡：32 线程 / 512 并行）！");
        }
    })
    .addFinishHandler(function(event as RecipeFinishEvent) { addMfParallelCard(event.controller); })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) { addMfParallelCard(event.controller); })
    .addRecipeTooltip("§e并行安装")
    .addRecipeTooltip("§7消耗 1 张科技金卡：§b线程 +16§7、§d并行 +256")
    .addRecipeTooltip("§7最多 2 张，最高 §e32§7 线程 / §e512§7 并行")
    .build();

