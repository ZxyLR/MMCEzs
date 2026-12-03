#loader crafttweaker reloadable

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MachineModifier;
import mods.astralsorcery.Altar;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.MachineStructureUpdateEvent;
import mods.emcadapter.RecipeAdapter;

// ===================== 机器设置 =====================
// 并行 = 结构并行控制器（玩家放置，按并行值累加）+ 安装并行（+512，最多 1 次），上限 1024
global GNLZ_MAX_PARALLEL as int = 1024;
global GNLZ_INSTALL_PARALLEL as int = 512;

MachineModifier.setMaxParallelism("GNLZ", 1024);

// ---------- 核心线程 ----------
MachineModifier.addCoreThread("GNLZ", FactoryRecipeThread.createCoreThread("§7§l基础线程"));
MachineModifier.addCoreThread("GNLZ", FactoryRecipeThread.createCoreThread("§a§l物质聚合线程"));
MachineModifier.addCoreThread("GNLZ", FactoryRecipeThread.createCoreThread("§e§l能量聚合线程"));
MachineModifier.addCoreThread("GNLZ", FactoryRecipeThread.createCoreThread("§5§l粒子聚合线程"));
MachineModifier.addCoreThread("GNLZ", FactoryRecipeThread.createCoreThread("§d§l并行安装线程"));

// ---------- 结构扫描：统计玩家放置的并行控制器 ----------
MMEvents.onStructureUpdate("GNLZ", function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();

    map["pc0"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller>);       // 4
    map["pc1"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:1>);     // 16
    map["pc2"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:2>);     // 64
    map["pc3"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:3>);     // 256
    map["pc4"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:4>);     // 512

    // 初始化并行安装次数
    if (isNull(map["gnlzBonusParallel"])) {
        map["gnlzBonusParallel"] = 0;
    }

    c.customData = dat;
});

// ---------- 并行计算：模块并行 + 安装并行 ----------
function calcGnlzParallel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();

    val pc0 = (isNull(map["pc0"]) ? 0 : map["pc0"]) as int;
    val pc1 = (isNull(map["pc1"]) ? 0 : map["pc1"]) as int;
    val pc2 = (isNull(map["pc2"]) ? 0 : map["pc2"]) as int;
    val pc3 = (isNull(map["pc3"]) ? 0 : map["pc3"]) as int;
    val pc4 = (isNull(map["pc4"]) ? 0 : map["pc4"]) as int;
    val bonus = (isNull(map["gnlzBonusParallel"]) ? 0 : map["gnlzBonusParallel"]) as int;

    // 模块并行 = 结构中玩家放置的并行控制器并行值之和
    var moduleParallel = pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512;
    var parallel = moduleParallel + bonus * GNLZ_INSTALL_PARALLEL;
    if (parallel < 1) {
        parallel = 1;
    }
    if (parallel > GNLZ_MAX_PARALLEL) {
        parallel = GNLZ_MAX_PARALLEL;
    }
    return parallel;
}

// 供每条加工配方的 preCheck 调用
function syncGnlzParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    verxParallel.syncCustom(ctrl, recipe, calcGnlzParallel(ctrl));
}

// 高能粒子聚合器集成控制器
mods.avaritia.ExtremeCrafting.addShaped("GNLZ_boos_A", <modularmachinery:gnlz_factory_controller> * 1, [[<mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>], [<super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>],[<avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>],[<super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>],[<contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <modularmachinery:gnlz_controller>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>],[<super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>, <super_solar_panels:crafting:27>],[<avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>, <avaritia:block_resource:0>],[<super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>, <super_solar_panels:crafting:29>],[<mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>, <mekanismecoenergistics:morealloy:9>]]);



MMEvents.onControllerGUIRender("GNLZ", function(event as ControllerGUIRenderEvent) {
    val d = D(event.controller.customData);

    val pc0 = d.getInt("pc0", 0);
    val pc1 = d.getInt("pc1", 0);
    val pc2 = d.getInt("pc2", 0);
    val pc3 = d.getInt("pc3", 0);
    val pc4 = d.getInt("pc4", 0);
    val bonus = d.getInt("gnlzBonusParallel", 0);

    var moduleParallel = pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512;
    var parallel = moduleParallel + bonus * GNLZ_INSTALL_PARALLEL;
    if (parallel < 1) {
        parallel = 1;
    }
    if (parallel > GNLZ_MAX_PARALLEL) {
        parallel = GNLZ_MAX_PARALLEL;
    }

    var info as string[] = [
        "§8╔══════ §e高 能 粒 子 聚 合 器 §8══════╗",
        "§7═══════════════════════",
        "§e ⋙ 模块并行⇛ §f" + moduleParallel,
        "§e ⋙ 并行安装⇛ §f" + bonus + "§7/1（每次 +" + GNLZ_INSTALL_PARALLEL + "）",
        "§7═══════════════════════",
        "§b ⋙ 当前最大并行⇛ §a" + parallel + "§7/§a" + GNLZ_MAX_PARALLEL,
        "§2 ⋙ 核心线程⇛ §7基础 §7/ §a物质聚合 §7/ §e能量聚合 §7/ §5粒子聚合 §7/ §d并行安装",
        "§7 ⋙ 工作状态⇛ " + (event.controller.isWorking ? "§b工作中" : "§c空闲中")
    ];
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

// ---------- 并行安装配方（每次 +512，最多 1 次） ----------
RecipeBuilder.newBuilder("gnlz_parallel_upgrade", "GNLZ", 1)
    .setParallelized(false)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addItemInput(<contenttweaker:meng_chilun> * 20)   // 科技齿轮
    .addItemInput(<contenttweaker:meng_ny1> * 1)       // 能源核心
    .addItemInput(<contenttweaker:meng_hx1> * 10)      // 重组芯片
    .addItemInput(<contenttweaker:meng_hx2> * 10)      // 电极芯片
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        val bonus = (isNull(map["gnlzBonusParallel"]) ? 0 : map["gnlzBonusParallel"]) as int;
        if (bonus >= 1) {
            event.setFailed("§c并行安装只能进行 1 次！");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map  = data.asMap();
        var bonus = (isNull(map["gnlzBonusParallel"]) ? 0 : map["gnlzBonusParallel"]) as int;
        map["gnlzBonusParallel"] = bonus + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .setThreadName("§d§l并行安装线程")
    .addRecipeTooltip("§e并行安装：+512 并行，限 1 次")
    .addRecipeTooltip("§7消耗材料进行并行升级")
    .addRecipeTooltip("§7⇛ §d§l并行安装线程")
    .build();

recipes.addShaped("verx_r_24_1", <modularmachinery:gnlz_controller>, [
    [<mekanismecoenergistics:morecontrolcircuit:5>, <mekanismecoenergistics:morecontrolcircuit:5>, <mekanismecoenergistics:morecontrolcircuit:5>],
    [<super_solar_panels:crafting:27>, <contenttweaker:meng_hexin>, <super_solar_panels:crafting:27>],
    [<mekanismecoenergistics:morecontrolcircuit:5>, <mekanismecoenergistics:morecontrolcircuit:5>, <mekanismecoenergistics:morecontrolcircuit:5>]
]);

// ===================== 机器 GNLZ 配方 =====================
// 基础能耗：60,000 FE/t
// 基础时间：10秒（200 ticks）
// 强化时间：2秒（40 ticks），需输入 100mB 凌冰 Cryotheum，有20%概率输出 1mB 岩浆

// ---------- 配方1：福鲁伊克斯钢锭 ---------- 基础版→基础线程，凌冰版→物质聚合线程
// 基础版
RecipeBuilder.newBuilder("gnlz_fluix_steel", "GNLZ", 200)
    .addEnergyPerTickInput(80000)
    .addItemInput(<ore:dustCoal>*1).setChance(1.0)
    .addItemInput(<minecraft:iron_ingot>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:8>*1).setChance(1.0)  // 福鲁伊克斯粉
    .addItemOutput(<threng:material>*1)  // 福鲁伊克斯钢锭
    .setThreadName("§7§l基础线程")
    .addRecipeTooltip("§7⇛ 所属线程：§7§l基础线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

// 强化版（加入凌冰）
RecipeBuilder.newBuilder("gnlz_fluix_steel_cryo", "GNLZ", 40)
    .addEnergyPerTickInput(150000)
    .addFluidInput(<liquid:cryotheum>*100)
    .addItemInput(<ore:dustCoal>*1).setChance(1.0)
    .addItemInput(<minecraft:iron_ingot>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:8>*1).setChance(1.0)
    .addItemOutput(<threng:material>*1)
    .addFluidOutput(<liquid:lava>*1).setChance(0.2)  // 20%概率产出
    .setThreadName("§a§l物质聚合线程")
    .addRecipeTooltip("§7⇛ 所属线程：§a§l物质聚合线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 配方2：含碳福鲁伊克斯混合物 ---------- 基础版→基础线程，凌冰版→物质聚合线程
RecipeBuilder.newBuilder("gnlz_carbon_fluix", "GNLZ", 200)
    .addEnergyPerTickInput(80000)
    .addItemInput(<ore:dustCoal>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:5>*1).setChance(1.0)  // 硅
    .addItemInput(<appliedenergistics2:material:8>*1).setChance(1.0)  // 福鲁伊克斯粉
    .addItemOutput(<threng:material:1>*1)  // 含碳福鲁伊克斯混合物
    .setThreadName("§7§l基础线程")
    .addRecipeTooltip("§7⇛ 所属线程：§7§l基础线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

RecipeBuilder.newBuilder("gnlz_carbon_fluix_cryo", "GNLZ", 40)
    .addEnergyPerTickInput(150000)
    .addFluidInput(<liquid:cryotheum>*100)
    .addItemInput(<ore:dustCoal>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:5>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:8>*1).setChance(1.0)
    .addItemOutput(<threng:material:1>*1)
    .addFluidOutput(<liquid:lava>*1).setChance(0.2)
    .setThreadName("§a§l物质聚合线程")
    .addRecipeTooltip("§7⇛ 所属线程：§a§l物质聚合线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 配方3：福鲁伊克斯水晶 ---------- 基础版→基础线程，凌冰版→能量聚合线程
RecipeBuilder.newBuilder("gnlz_fluix_crystal", "GNLZ", 200)
    .addEnergyPerTickInput(80000)
    .addItemInput(<appliedenergistics2:material:1>*2).setChance(1.0)  // 充能赛特斯
    .addItemInput(<minecraft:redstone>*2).setChance(1.0)
    .addItemInput(<minecraft:quartz>*2).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:7>*4)  // 福鲁伊克斯水晶
    .setThreadName("§7§l基础线程")
    .addRecipeTooltip("§7⇛ 所属线程：§7§l基础线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

RecipeBuilder.newBuilder("gnlz_fluix_crystal_cryo", "GNLZ", 40)
    .addEnergyPerTickInput(150000)
    .addFluidInput(<liquid:cryotheum>*100)
    .addItemInput(<appliedenergistics2:material:1>*2).setChance(1.0)
    .addItemInput(<minecraft:redstone>*2).setChance(1.0)
    .addItemInput(<minecraft:quartz>*2).setChance(1.0)
    .addItemOutput(<appliedenergistics2:material:7>*4)
    .addFluidOutput(<liquid:lava>*1).setChance(0.2)
    .setThreadName("§e§l能量聚合线程")
    .addRecipeTooltip("§7⇛ 所属线程：§e§l能量聚合线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 配方4：共振水晶（陨石粉+末影粉） ---------- 基础版→基础线程，凌冰版→能量聚合线程
RecipeBuilder.newBuilder("gnlz_fluix_crystal_alt", "GNLZ", 200)
    .addEnergyPerTickInput(80000)
    .addItemInput(<minecraft:diamond>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:45>*1).setChance(1.0)  // 陨石粉
    .addItemInput(<appliedenergistics2:material:46>*1).setChance(1.0)  // 末影粉
    .addItemOutput(<threng:material:5>*1)  // 共振水晶
    .setThreadName("§7§l基础线程")
    .addRecipeTooltip("§7⇛ 所属线程：§7§l基础线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

RecipeBuilder.newBuilder("gnlz_fluix_crystal_alt_cryo", "GNLZ", 40)
    .addEnergyPerTickInput(150000)
    .addFluidInput(<liquid:cryotheum>*100)
    .addItemInput(<minecraft:diamond>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:45>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:46>*1).setChance(1.0)
    .addItemOutput(<threng:material:5>*1)
    .addFluidOutput(<liquid:lava>*1).setChance(0.2)
    .setThreadName("§e§l能量聚合线程")
    .addRecipeTooltip("§7⇛ 所属线程：§e§l能量聚合线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 配方5：1级推测核心 ---------- 基础版→基础线程，凌冰版→粒子聚合线程
RecipeBuilder.newBuilder("gnlz_core_t1", "GNLZ", 200)
    .addEnergyPerTickInput(80000)
    .addItemInput(<threng:material:1>*1).setChance(1.0)  // 含碳福鲁伊克斯混合物
    .addItemInput(<appliedenergistics2:material:45>*1).setChance(1.0)  // 陨石粉
    .addItemInput(<appliedenergistics2:material:6>*1).setChance(1.0)  // 物质球
    .addItemOutput(<threng:material:7>*1)  // 1级推测核心
    .setThreadName("§7§l基础线程")
    .addRecipeTooltip("§7⇛ 所属线程：§7§l基础线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();

RecipeBuilder.newBuilder("gnlz_core_t1_cryo", "GNLZ", 40)
    .addEnergyPerTickInput(150000)
    .addFluidInput(<liquid:cryotheum>*100)
    .addItemInput(<threng:material:1>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:45>*1).setChance(1.0)
    .addItemInput(<appliedenergistics2:material:6>*1).setChance(1.0)
    .addItemOutput(<threng:material:7>*1)
    .addFluidOutput(<liquid:lava>*1).setChance(0.2)
    .setThreadName("§5§l粒子聚合线程")
    .addRecipeTooltip("§7⇛ 所属线程：§5§l粒子聚合线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncGnlzParallel(event.controller, event.activeRecipe);
    })
    .build();
// ---------- 配方6：ps:很明显我懒得导包了 ----------