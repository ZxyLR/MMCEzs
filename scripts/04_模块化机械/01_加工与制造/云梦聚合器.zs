//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。
#loader crafttweaker reloadable
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MMEvents;
import mods.emcadapter.RecipeAdapter;

val MACHINE = "jhq";

// ============================================================================
val PER_UPGRADE  = 512;
val MAX_UPGRADES = 1;
val MAX_PARALLEL = 1 + PER_UPGRADE * MAX_UPGRADES;  // = 513


// 并行安装线程



// 并行升级配方
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("jhq", "vxp_jhq", "jhqparallelUpgrades", 512, 1, 513, "云梦聚合器");

// 控制器 GUI：显示并行升级进度
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map  = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§7╔══════ §3云 梦 聚 合 器 §7══════╗";
    info += "§7═══════════════════════";
    info += "§7═══════════════════════";
    if (ctrl.isWorking) { info += "§7工作状态:§b工作中"; } else { info += "§7工作状态:§c空闲中"; }
    info += "§7═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "jhq"), event.controller, true);
});


MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§b金属加工"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§a材料加工"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§1分子聚合"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§a§l高级分子加工"));

// ===================== 层级递进配方 =====================
// 每条配方消耗 1 个上层产物，产出 1 个下层产物
// 都挂载了 syncParallelUpgrade，享受并行安装带来的并行加成

// ---------- 链1：铁 → 你太合金 → 纳米金属 → 简并态中子板 ----------金属加工

// 铁锭 → 你太合金锭
RecipeBuilder.newBuilder("lyjhy_iron_to_niobium", MACHINE, 20)
    // 配方 ID：lyjhy_iron_to_niobium，机器 MACHINE，处理时间 20 ticks（1秒）

    .addEnergyPerTickInput(10000)
    // 每 tick 消耗 10,000 FE

    .addItemInput(<minecraft:iron_ingot> * 1)
    // 输入：铁锭 ×1

    .addItemOutput(<mets:niobium_titanium_ingot> * 1)
    // 输出：你太合金锭 ×1

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    // 挂并行同步：该配方享受并行加成

    .setThreadName("§b金属加工")
    // 分配到"§b金属加工"线程

    .addRecipeTooltip("§b金属加工")
    // JEI 提示

    .build();

// 你太合金锭 → 纳米金属
RecipeBuilder.newBuilder("lyjhy_niobium_to_nano", MACHINE, 20)
    .addEnergyPerTickInput(100000)
    // 每 tick 消耗 100,000 FE

    .addItemInput(<mets:niobium_titanium_ingot> * 1)
    // 输入：你太合金锭 ×1（上一条的产物）

    .addItemOutput(<mets:nano_living_metal> * 1)
    // 输出：纳米金属 ×1

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§b金属加工")
    // 分配到"§b金属加工"线程

    .addRecipeTooltip("§b金属加工")
    // JEI 提示

    .build();

// 纳米金属 → 简并态中子板
RecipeBuilder.newBuilder("lyjhy_nano_to_neutron", MACHINE, 20)
    .addEnergyPerTickInput(1000000)
    // 每 tick 消耗 1,000,000 FE

    .addItemInput(<mets:nano_living_metal> * 1)
    // 输入：纳米金属 ×1（上一条的产物）

    .addItemOutput(<mets:neutron_plate> * 1)
    // 输出：简并态中子板 ×1

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§b金属加工")
    // 分配到"§b金属加工"线程

    .addRecipeTooltip("§b金属加工")
    // JEI 提示

    .build();


// ---------- 链2：高级电路板 → 超级电路板 ----------§e材料加工

// 高级电路板 → 超级电路板
RecipeBuilder.newBuilder("lyjhy_advanced_to_super_circuit", MACHINE, 20)
    .addEnergyPerTickInput(100000)
    // 每 tick 消耗 100,000 FE

    .addItemInput(<ic2:crafting:2> * 1)
    // 输入：IC2 高级电路板 ×1

    .addItemOutput(<mets:super_circuit> * 1)
    // 输出：超级电路板 ×1

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§a材料加工")
    // 分配到"§a材料加工"线程

    .addRecipeTooltip("§a材料加工")
    // JEI 提示

    .build();


// ---------- 链3：煤炭块 → 钻石块 ----------分子聚合

// 煤炭块 → 钻石块
RecipeBuilder.newBuilder("lyjhy_coal_to_diamond_block", MACHINE, 20)
    .addEnergyPerTickInput(100000)
    // 每 tick 消耗 100,000 FE

    .addItemInput(<minecraft:coal_block> * 1)
    // 输入：煤炭块 ×1

    .addItemOutput(<minecraft:diamond_block> * 1)
    // 输出：钻石块 ×1

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§1分子聚合")
    // 分配到"§1分子聚合"线程

    .addRecipeTooltip("§1分子聚合")
    // JEI 提示

    .build();

// ---------- 链4：玻璃线 → 超级玻璃线 ----------§e材料加工

// 玻璃线 → 超级玻璃线
RecipeBuilder.newBuilder("lyjhy_glass_to_super_cable", MACHINE, 20)
    .addEnergyPerTickInput(100000)
    // 每 tick 消耗 100,000 FE

    .addItemInput(<ic2:cable:1>.withTag({type: 1 as byte, insulation: 0 as byte}) * 1)
    // 输入：IC2 玻璃线 ×1

    .addItemOutput(<mets:superconducting_cable> * 1)
    // 输出：超级玻璃线 ×1

    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§a材料加工")
    // 分配到"§a材料加工"线程

    .addRecipeTooltip("§a材料加工")
    // JEI 提示

    .build();

// ===================== jhq 自身的配方 =====================

RecipeBuilder.newBuilder("jh1", MACHINE, 20, 0)//橡木 分子聚合
    .addItemInput(<minecraft:log> * 1)
    .addItemOutput(<minecraft:planks> * 10)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§1分子聚合")
    // 分配到"§1分子聚合"线程

    .addRecipeTooltip("§1分子聚合")
    // JEI 提示

    .build();

RecipeBuilder.newBuilder("jh2", MACHINE, 20, 0)//恶魂之泪 分子聚合
    .addItemInput(<minecraft:skull:1> * 1)
    .addItemOutput(<minecraft:ghast_tear> * 2)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§1分子聚合")
    // 分配到"§1分子聚合"线程

    .addRecipeTooltip("§1分子聚合")
    // JEI 提示

    .build();

RecipeBuilder.newBuilder("jh4", MACHINE, 20, 0)//ancient块  1秒 分子聚合
    .addEnergyPerTickInput(1000000)
    .addItemInput(<avaritia:resource:4> * 1)
    .addItemOutput(<jaopca:block_blockancientdebris> * 2)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§1分子聚合")
    // 分配到"§1分子聚合"线程

    .addRecipeTooltip("§1分子聚合")
    // JEI 提示

    .build();

RecipeBuilder.newBuilder("jh5", MACHINE, 120, 0)//下届合金碎片  6秒 材料加工
    .addEnergyPerTickInput(10000)
    .addItemInput(<mets:super_iridium_alloy> * 1)
    .addItemOutput(<futuremc:netherite_scrap> * 4)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§a材料加工")
    // 分配到"§a材料加工"线程

    .addRecipeTooltip("§a材料加工")
    // JEI 提示

    .build();

RecipeBuilder.newBuilder("jh6", MACHINE, 1200, 0)//下届合金碎片  60秒分子聚合
    .addItemInput(<minecraft:stone> * 1)
    .addItemOutput(<futuremc:netherite_scrap> * 1).setChance(0.2)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§1分子聚合")
    // 分配到"§1分子聚合"线程

    .addRecipeTooltip("§1分子聚合")
    // JEI 提示

    .build();

RecipeBuilder.newBuilder("jh7", MACHINE, 3600, 0)//龙心  60秒  分子聚合
    .addEnergyPerTickInput(6000000)
    .addItemInput(<draconicevolution:wyvern_core> * 8)
    .addItemInput(<extrabotany:blockorichalcos> * 4)
    .addItemInput(<mets:living_circuit> * 4)
    .addItemInput(<avaritia:block_resource> * 4)
    .addItemInput(<mekanism:controlcircuit:4> * 1)
    .addItemOutput(<draconicevolution:dragon_heart> * 1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§1分子聚合")
    // 分配到"§1分子聚合"线程

    .addRecipeTooltip("§1分子聚合")
    // JEI 提示

    .build();

//龙研聚合仪控制器 —— 云梦聚合器（高成本 + 前置产物：必须先玩通环聚矩阵MKII）
//前置：混沌核心 / 混沌水晶 都是 环聚矩阵MKII 的产物；本配方只新增产出，不改动 MKII 本体。  高级分子加工
RecipeBuilder.newBuilder("jh_lyjhy_ctrl", MACHINE, 3600, 0)
    .addEnergyPerTickInput(50000000)
    .addFluidPerTickInput(<liquid:neutron> * 1000)
    .addItemInput(<draconicevolution:chaotic_core> * 8)
    .addItemInput(<draconicadditions:chaos_crystal_stable> * 4)
    .addItemInput(<contenttweaker:lx9> * 4)
    .addItemInput(<contenttweaker:lbk> * 4)
    .addItemInput(<avaritia:block_resource:2> * 16)
    .addItemInput(<contenttweaker:energy_core> * 16)
    .addItemOutput(<modularmachinery:lx_lyjhy_controller>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "jhq");
    })
    .setThreadName("§a§l高级分子加工")
    // 分配到"§a§l高级分子加工"线程

    .addRecipeTooltip("§a§l高级分子加工")
    // JEI 提示

    .build();