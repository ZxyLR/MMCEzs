
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineUpgradeBuilder;
import mods.modularmachinery.MachineUpgradeHelper;
import mods.modularmachinery.RecipeModifierBuilder;
import mod.mekanism.gas.IGasStack;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import novaeng.hypernet.HyperNetHelper;
import mods.modularmachinery.RecipeCheckEvent;

// ===================== 配置变量 =====================
// 统一配置倍率参数，方便后续修改
val QUANTITY_MULTIPLIER = 3;    // 物品数量倍率（源 mf.zs = 8 → 本机 = 3）
val CHANCE_MULTIPLIER = 2 as float;      // 概率倍率（原×2）
val MAX_CHANCE = 1.0 as float;           // 概率上限（避免超过100%）
val ENERGY_PER_TICK = 10000;    // 每tick能耗（mf.zs 为 21024，本机下调为 10000）
val PROCESS_TIME = 20;          // 配方处理时间（与 mf.zs 一致）
val MACHINE_ID = "lx_gdkc";      // 环形轨道矿处站机器ID
val MAX_THREADS = 1;            // 单配方最大线程数
val ACID_AMOUNT = 100;          // 每次合成消耗的氢氟酸（mB）

// ===================== 并行升级参数 =====================
// 上限算法：1 + 每次并行 × 次数上限，再封顶 MAX_PARALLEL
val GDHXZ_PER_UPGRADE  = 512;    // 每个终极并行控制器提供的并行数
val GDHXZ_MAX_UPGRADES = 2;      // 最多安装 2 次
val GDHXZ_MAX_PARALLEL = 1024;   // 并行封顶

// ===================== 保活参数 =====================
val GDHXZ_KEEPALIVE_OIL_PER_TICK = 5;
val GDHXZ_KEEPALIVE_TIMEOUT      = 40;      // 心跳超时(tick)，保活配方每 20 tick 刷一次
val GDHXZ_KEEPALIVE_ENERGY       = 21024;   // RF/t
val GDHXZ_KEEPALIVE_COMPUTE      = 16.0F;   // 算力（高新科研场主力是 24.0F）

// ===================== 工具函数（简化配方编写） =====================
// 计算概率（不超过MAX_CHANCE上限）
function calculateChance(baseChance as float) as float {
	val CHANCE_MULTIPLIER = 2 as float;      // 概率倍率（原×2）
	val MAX_CHANCE = 1.0 as float;           // 概率上限（避免超过100%）
    val newChance = baseChance * CHANCE_MULTIPLIER;
    return newChance > MAX_CHANCE ? MAX_CHANCE : newChance;
}

// ============================================================================
//  配方统一门禁：并行升级 + 保活
//  ★ 本包 26 条磨粉配方每条链末尾都要挂 .addPreCheckHandler 调用它
//  ★ CrT 的顶层 function 是【文件作用域】，只能在本文件内被调用。
// ============================================================================
function gdhxzRecipeGate(event as RecipeCheckEvent) as void {
    // CrT 作用域规则：命名函数体内看不到脚本顶层 val，必须重新声明
    val GDHXZ_PER_UPGRADE       = 512;
    val GDHXZ_MAX_PARALLEL      = 1024;
    val GDHXZ_KEEPALIVE_TIMEOUT = 40;
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();

    // ① 并行：tryRestartRecipe() 每 tick 都会把 maxParallelism 重置成
    //    factory.getAvailableParallelism()，所以只能在这里每 tick 重写。
    var upgrades = (isNull(map["GDHXZparallelUpgrades"]) ? 0 : map["GDHXZparallelUpgrades"]) as int;
    var par = 1 + upgrades * GDHXZ_PER_UPGRADE;
    if (par > GDHXZ_MAX_PARALLEL) {
        par = GDHXZ_MAX_PARALLEL;
    }
    verxParallel.syncCustom(event.controller, event.activeRecipe, par);

    // ② 保活：保活线程每完成一批（20 tick）刷新一次心跳；
    //    超过 GDHXZ_KEEPALIVE_TIMEOUT tick 没刷新 ⇒ 本配方不点火。
    var hb = (isNull(map["GDHXZkeepAliveTick"]) ? -1000000 : map["GDHXZkeepAliveTick"]) as int;
    if (ctrl.ticksExisted - hb > GDHXZ_KEEPALIVE_TIMEOUT) {
        event.setFailed("§c保活中断：本机需持续供给石油 100 mB/s");
    }
}

// 接入 HyperNet 网络：proxy 之后 requireResearch / requireComputationPoint 才生效
// ★ 漏 proxy ⇒ NetNodeCache.getCache 抛 IllegalStateException ⇒ 配方永不出现
HyperNetHelper.proxyMachineForHyperNet(MACHINE_ID);

// ===================== 轨道精炼增产升级模块（升级总线插件） =====================
MachineUpgradeBuilder.newBuilder("gdkc_ore_yield_50", "§b轨道精炼增产模块 §6(+50%)", 1.0F, 1)
    .addCompatibleMachines(MACHINE_ID)
    .addDescriptions(
        "§a物品产出 ×1.5 §7（6倍矿 → 9倍矿）",
        "§c电力消耗 ×1.5 §7（+50% 能耗）",
        "§7放入环形轨道矿处站的「升级总线」生效，单机上限 1 枚"
    )
    .addModifier(false, "gdkc_yield_output_50",
        RecipeModifierBuilder.create("modularmachinery:item", "output", 1.5, 1, false).build())
    .addModifier(false, "gdkc_yield_energy_50",
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 1.5, 1, false).build())
    .buildAndRegister();

MachineUpgradeHelper.registerSupportedItem(<contenttweaker:gdkc_yield_module>);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:gdkc_yield_module>, "gdkc_ore_yield_50");

<contenttweaker:gdkc_yield_module>.addTooltip("§b§l环形轨道矿处站专属升级模块");
<contenttweaker:gdkc_yield_module>.addTooltip("§a物品产出 +50% §7（6倍矿 → 9倍矿） §8| §c电力消耗 +50%");
<contenttweaker:gdkc_yield_module>.addTooltip("§e安装方式: §f放入轨道站「升级总线」生效，单机限 1 枚");

// ===================== 轨道气相循环升级模块（氢氟酸 -90%） =====================
MachineUpgradeBuilder.newBuilder("gdkc_gas_save_90", "§a轨道气相循环模块 §2(-90% 氢氟酸)", 1.0F, 1)
    .addCompatibleMachines(MACHINE_ID)
    .addDescriptions(
        "§a气体消耗 ×0.1 §7（氢氟酸消耗减少 90%：100 mB → 10 mB）",
        "§7可与「轨道精炼增产模块」同时安装在同一升级总线中",
        "§7放入环形轨道矿处站的「升级总线」生效，单机上限 1 枚"
    )
    .addModifier(false, "gdkc_gas_save_90_mod",
        RecipeModifierBuilder.create("modularmachinery:gas", "input", 0.1, 1, false).build())
    .buildAndRegister();

MachineUpgradeHelper.registerSupportedItem(<contenttweaker:gdkc_gas_module>);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:gdkc_gas_module>, "gdkc_gas_save_90");

<contenttweaker:gdkc_gas_module>.addTooltip("§a§l环形轨道矿处站专属气相升级模块");
<contenttweaker:gdkc_gas_module>.addTooltip("§a氢氟酸消耗 -90% §7（100 mB/次 → 10 mB/次）");
<contenttweaker:gdkc_gas_module>.addTooltip("§e安装方式: §f放入轨道站「升级总线」生效，单机限 1 枚");

// 核心线程：配方名必须与 setThreadName 完全一致
// ★ 并行升级线程
MachineModifier.addCoreThread(MACHINE_ID, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("GDHXZparallel_upgrade"));
// ★ 保活线程：不供油 ⇒ 心跳断 ⇒ 26 条磨粉配方全部不点火
MachineModifier.addCoreThread(MACHINE_ID, FactoryRecipeThread.createCoreThread("§6运行").addRecipe("gdhxz_keepalive"));

// 控制器 GUI
MMEvents.onControllerGUIRender(MACHINE_ID, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [];
    info += "§b╔══════ §3轨 道 环 形 站 §b══════╗";
    if (ctrl.isWorking) {
        info += "§b║ §7状态: §b磨粉中";
    } else {
        info += "§b║ §7状态: §c空闲中";
		     }  
    val data = ctrl.customData;
    val map = data.asMap();
    var upgrades = (isNull(map["GDHXZparallelUpgrades"]) ? 0 : map["GDHXZparallelUpgrades"]) as int;
    var maxPar = 1 + upgrades * 512;
    if (maxPar > 1024) {
        maxPar = 1024;
    }
    var hb = (isNull(map["GDHXZkeepAliveTick"]) ? -1000000 : map["GDHXZkeepAliveTick"]) as int;
    info += "§b║ §7并行升级: §a" + upgrades + "§r / §a2§7    最大并行: §b" + maxPar + "§r / §b1024";
    if (ctrl.ticksExisted - hb > 40) {
        info += "§b║ §7状态: §c已中断（需石油 100 mB/s）";
    } else {
        info += "§b║ §7状态: §a运行中（石油 100 mB/s）";
    }
    if (ctrl.hasMachineUpgrade("gdkc_ore_yield_50")) {
        info += "§b║ §7矿产倍率: §a9× §6(增产模块已启用 | 能耗 ×1.5)";
    } else {
        info += "§b║ §7矿产倍率: §e6× §8(未安装)";
    }
    if (ctrl.hasMachineUpgrade("gdkc_gas_save_90")) {
        info += "§b║ §7氢氟酸耗: §a10 mB/次 §2(气相循环模块已启用 | -90%)";
    } else {
        info += "§b║ §7氢氟酸耗: §e100 mB/次 §8(未安装)";
    }
    info += "§b║ " + verxLib.overclockHudLine(ctrl);
    info += "§b╚═══════════════════════════╝";
    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
});

// ============================================================================
RecipeBuilder.newBuilder("GDHXZparallel_upgrade", MACHINE_ID, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["GDHXZparallelUpgrades"]) ? 0 : map["GDHXZparallelUpgrades"]) as int;
        if (current >= 2) {
            event.setFailed("已达到并行升级上限！无法继续升级。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["GDHXZparallelUpgrades"]) ? 0 : map["GDHXZparallelUpgrades"]) as int;
        map["GDHXZparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗 1 个终极并行控制器，为机器增加 512 并行")
    .addRecipeTooltip("[并行安装] 最多 2 次，并行封顶 1024")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .build();

// ============================================================================
//  保活配方（核心线程「§6运行」的唯一配方）
//  · 每 tick 5 mB 石油 ⇒ 20 tick 一批 ⇒ 100 mB/s，不产出
//  · setParallelized(false)：消耗固定，不随并行数放大
//  · 每完成一批刷新一次心跳；心跳断了 26 条磨粉配方全被门禁锁死
//  · 算力 16.0 TFLoPS < 高新科研场的 24.0
// ============================================================================
RecipeBuilder.newBuilder("gdhxz_keepalive", MACHINE_ID, 20)
    .requireComputationPoint(16.0F)
    .setParallelized(false)
    .addEnergyPerTickInput(21024)
    .addFluidPerTickInput(<liquid:crude_oil> * 5)
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["GDHXZkeepAliveTick"] = ctrl.ticksExisted;
        ctrl.customData = data;
    })
    .setThreadName("§6运行")
    .build();

// ===========================================================================
//  01. 铁（Iron）  奇点：<avaritia:singularity>
//      来源 mf.zs 的 mf_45_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_01_iron", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreIron>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:65>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.1))
    .addItemOutput(<thermalfoundation:material:69>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.2))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  02. 金（Gold）  奇点：<avaritia:singularity:1>
//      来源 mf.zs 的 mf_46_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_02_gold", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreGold>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:1>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:64>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  03. 青金石（Lapis）  奇点：<avaritia:singularity:2>
//      来源 mf.zs 的 mf_57_catalyst（原 16 倍链），主产物 ×24（=8×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_03_lapis", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreLapis>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<minecraft:dye:4>*(8*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:dye:4>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  04. 红石（Redstone）  奇点：<avaritia:singularity:3>
//      来源 mf.zs 的 mf_54_catalyst（原 16 倍链），主产物 ×24（=8×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_04_redstone", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreRedstone>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<minecraft:redstone>*(8*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:redstone>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .addItemOutput(<appliedenergistics2:material:5>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.9))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  05. 下界石英（Quartz）  奇点：<avaritia:singularity:4>
//      来源 mf.zs 的 mf_58_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_05_quartz", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreQuartz>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<minecraft:quartz>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<appliedenergistics2:material:3>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  06. 铜（Copper）  奇点：<avaritia:singularity:5>
//      来源 mf.zs 的 mf_47_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_06_copper", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreCopper>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:64>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:1>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.24))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  07. 锡（Tin）  奇点：<avaritia:singularity:6>
//      来源 mf.zs 的 mf_48_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_07_tin", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreTin>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:65>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  08. 铅（Lead）  奇点：<avaritia:singularity:7>
//      来源 mf.zs 的 mf_49_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_08_lead", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreLead>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:67>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:66>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  09. 银（Silver）  奇点：<avaritia:singularity:8>
//      来源 mf.zs 的 mf_50_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_09_silver", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreSilver>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:66>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:67>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  10. 镍（Nickel）  奇点：<avaritia:singularity:9>
//      来源 mf.zs 的 mf_51_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_10_nickel", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreNickel>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:69>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:70>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  11. 铝（Aluminum）  奇点：<jaopca:item_singularityaluminium>
//      来源 mf.zs 的 mf_52_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_11_aluminum", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreAluminum>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:68>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  12. 阿迪特（Ardite）  奇点：<jaopca:item_singularityardite>
//      来源 mf.zs 的 mf_65_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_12_ardite", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<tconstruct:ore:1>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<enderio:item_material:30>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:netherrack>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  13. 星辉（AstralStarmetal）  奇点：<jaopca:item_singularityastralstarmetal>
//      来源 mf.zs 的 mf_76_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_13_astralstarmetal", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<astralsorcery:blockcustomore:1>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<astralsorcery:itemcraftingcomponent:2>*(2*QUANTITY_MULTIPLIER))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  14. 钴（Cobalt）  奇点：<jaopca:item_singularitycobalt>
//      来源 mf.zs 的 mf_66_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_14_cobalt", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<tconstruct:ore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<enderio:item_material:31>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<minecraft:netherrack>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.40))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  15. 龙（Draconium）  奇点：<jaopca:item_singularitydraconium>
//      来源 mf.zs 的 mf_70_catalyst（原 16 倍链），主产物 9~21（随机）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_15_draconium", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<draconicevolution:draconium_ore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<draconicevolution:draconium_dust>*1).setMinMaxAmount(3*QUANTITY_MULTIPLIER, 7*QUANTITY_MULTIPLIER)
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  16. 秘银（Mithril）  奇点：<jaopca:item_singularitymithril>
//      来源 mf.zs 的 mf_63_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_16_mithril", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<thermalfoundation:ore:8>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thermalfoundation:material:72>*(2*QUANTITY_MULTIPLIER))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  17. 锇（Osmium）  奇点：<jaopca:item_singularityosmium>
//      来源 mf.zs 的 mf_64_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_17_osmium", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreOsmium>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<mekanism:dust:2>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<mekanism:dust:2>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  18. 钛（Titanium）  奇点：<jaopca:item_singularitytitanium>
//      来源 mf.zs 的 mf_69_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_18_titanium", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreTitanium>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<mets:titanium_dust>*(2*QUANTITY_MULTIPLIER))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  19. 铀（Uranium）  奇点：<jaopca:item_singularityuranium>
//      来源 mf.zs 的 mf_68_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_19_uranium", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreUranium>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<mekanism:dust:7>*(2*QUANTITY_MULTIPLIER))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  20. 琥珀（Amber）  奇点：<jaopca:item_singularityamber>
//      来源 mf.zs 的 mf_61_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_20_amber", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreAmber>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<thaumcraft:amber>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<thaumcraft:amber>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.90))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  21. 紫水晶（Amethyst）  奇点：<jaopca:item_singularityamethyst>
//      来源 mf.zs 的 mf_88_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_21_amethyst", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<biomesoplenty:gem_ore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<ore:gemAmethyst>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<ore:gemAmethyst>*(1*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.5))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  22. 海蓝宝石（Aquamarine）  奇点：<jaopca:item_singularityaquamarine>
//      来源 mf.zs 的 mf_2_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_22_aquamarine", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<astralsorcery:blockcustomsandore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<astralsorcery:itemcraftingcomponent>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<astralsorcery:itemcraftingcomponent>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.7))
    .addItemOutput(<minecraft:cobblestone>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.4))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  23. 赛特斯石英（CertusQuartz）  奇点：<jaopca:item_singularitycertusquartz>
//      来源 mf.zs 的 mf_59_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_23_certusquartz", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:quartz_ore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<appliedenergistics2:material>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<appliedenergistics2:material:2>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  24. 充能赛特斯石英（ChargedCertusQuartz）  奇点：<jaopca:item_singularitychargedcertusquartz>
//      来源 mf.zs 的 mf_60_catalyst（原 16 倍链），主产物 ×6（=2×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_24_chargedcertusquartz", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:charged_quartz_ore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<appliedenergistics2:material:1>*(2*QUANTITY_MULTIPLIER))
    .addItemOutput(<appliedenergistics2:material:2>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.20))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  25. 煤炭（Coal）  奇点：<jaopca:item_singularitycoal>
//      来源 mf.zs 的 mf_53_catalyst（原 16 倍链），主产物 ×9（=3×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_25_coal", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:oreCoal>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<minecraft:coal>*(3*QUANTITY_MULTIPLIER))
    .addItemOutput(<thermalfoundation:material:768>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.80))
    .addItemOutput(<minecraft:diamond>*QUANTITY_MULTIPLIER).setChance(calculateChance(0.02))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();

// ===========================================================================
//  26. 空间碎片（DimensionalShard）  奇点：<jaopca:item_singularitydimensionalshard>
//      来源 mf.zs 的 mf_86_catalyst（原 16 倍链），主产物 ×12（=4×3）；氢氟酸 100 mB/次
// ===========================================================================
RecipeBuilder.newBuilder("gdhxz_26_dimensionalshard", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<rftools:dimensional_shard_ore>)
    .addGasInput(<gas:hydrofluoricacid>*ACID_AMOUNT)
    .addItemOutput(<rftools:dimensional_shard>*(4*QUANTITY_MULTIPLIER))
    .addItemOutput(<rftools:dimensional_shard>*(3*QUANTITY_MULTIPLIER)).setChance(calculateChance(0.15))
    .addPreCheckHandler(function(event as RecipeCheckEvent) { gdhxzRecipeGate(event); })
    .setMaxThreads(MAX_THREADS)
    .build();
