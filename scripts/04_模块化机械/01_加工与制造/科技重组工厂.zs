//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

import mods.modularmachinery.FactoryRecipeFinishEvent;
import crafttweaker.item.IIngredient;
import crafttweaker.item.IItemStack;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineStructureUpdateEvent;

MachineModifier.setMaxParallelism("kjczgc", 4096);
MachineModifier.setMaxThreads("kjczgc", 16);

MachineModifier.addCoreThread("kjczgc", FactoryRecipeThread.createCoreThread("并行安装线程")
    .addRecipe("kjczgc_parallel_upgrade"));
MachineModifier.addCoreThread("kjczgc", FactoryRecipeThread.createCoreThread("超频安装线程")
    .addRecipe("kjczgc_oc_upgrade_mk1")
    .addRecipe("kjczgc_oc_upgrade_mk2")
    .addRecipe("kjczgc_oc_upgrade_mk3"));

// ---------- 结构扫描：统计并行控制器 ----------
MMEvents.onStructureUpdate("kjczgc", function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();

    map["pc0"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller>);       // 4
    map["pc1"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:1>);     // 16
    map["pc2"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:2>);     // 64
    map["pc3"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:3>);     // 256
    map["pc4"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:4>);     // 512

    if (isNull(map["kjBonusParallel"])) {
        map["kjBonusParallel"] = 0;
    }

    if (isNull(map["kjOcLevel"])) {
        map["kjOcLevel"] = 0;
    }

    c.customData = dat;
});

function kjModuleParallel(pc0 as int, pc1 as int, pc2 as int, pc3 as int, pc4 as int) as int {
    return pc0 * 4 + pc1 * 16 + pc2 * 64 + pc3 * 256 + pc4 * 512;
}

function kjOcPoints(ocLevel as int) as int {
    return (ocLevel >= 1 ? 512 : 0) + (ocLevel >= 2 ? 1024 : 0) + (ocLevel >= 3 ? 2048 : 0);
}

function clampKjParallel(parallel as int, maxParallel as int) as int {
    if (parallel < 1) {
        return 1;
    }
    if (parallel > maxParallel) {
        return maxParallel;
    }
    return parallel;
}

function calcKjParallel(ctrl as IMachineController) as int {
    val maxParallel = 4096;
    val installPer = 512;
    val map = ctrl.customData.asMap();
    val pc0 = (isNull(map["pc0"]) ? 0 : map["pc0"]) as int;
    val pc1 = (isNull(map["pc1"]) ? 0 : map["pc1"]) as int;
    val pc2 = (isNull(map["pc2"]) ? 0 : map["pc2"]) as int;
    val pc3 = (isNull(map["pc3"]) ? 0 : map["pc3"]) as int;
    val pc4 = (isNull(map["pc4"]) ? 0 : map["pc4"]) as int;
    val bonus = (isNull(map["kjBonusParallel"]) ? 0 : map["kjBonusParallel"]) as int;
    val ocLevel = (isNull(map["kjOcLevel"]) ? 0 : map["kjOcLevel"]) as int;
    val moduleParallel = kjModuleParallel(pc0, pc1, pc2, pc3, pc4);
    val ocPoints = kjOcPoints(ocLevel);
    val parallel = moduleParallel + bonus * installPer + ocPoints;
    return clampKjParallel(parallel, maxParallel);
}

function syncKjParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    verxParallel.syncCustom(ctrl, recipe, calcKjParallel(ctrl));
}

MMEvents.onControllerGUIRender("kjczgc", function(e as ControllerGUIRenderEvent) {
    val d = D(e.controller.customData);
    val moduleParallel = kjModuleParallel(d.getInt("pc0", 0), d.getInt("pc1", 0), d.getInt("pc2", 0),
        d.getInt("pc3", 0), d.getInt("pc4", 0));
    val bonus = d.getInt("kjBonusParallel", 0);
    val ocLevel = d.getInt("kjOcLevel", 0);
    val installed = bonus * 512;
    val ocPoints = kjOcPoints(ocLevel);
    val parallel = clampKjParallel(moduleParallel + installed + ocPoints, 4096);

    var info as string[] = [
        "§8╔══════ §b科 技 重 组 工 厂 §8══════╗",
        "§e ⋙ 模块并行⇛ §f" + moduleParallel,
        "§e ⋙ 并行安装⇛ §f" + bonus + "§7/1 = §f" + installed,
        "§e ⋙ 超频安装⇛ §f" + ocLevel + "§7/3 = §f" + ocPoints + "§7/3584",
        "§b ⋙ 当前最大并行⇛ §a" + parallel + "§7/4096",
        "§2 ⋙ 并发模式⇛ §b16 自由线程（全配方并发）",
        "§7 ⋙ 工作状态⇛ " + (e.controller.isWorking ? "§b工作中" : "§c空闲中")
    ];
    e.extraInfo = verxLib.appendDiagAndTorchHud(info, e.controller, true);
});

// ---------- 并行安装配方（每次 +512，最多 1 次） ----------
RecipeBuilder.newBuilder("kjczgc_parallel_upgrade", "kjczgc", 1)
    .setParallelized(false)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        val bonus = (isNull(map["kjBonusParallel"]) ? 0 : map["kjBonusParallel"]) as int;
        if (bonus >= 1) {
            event.setFailed("§c并行安装已达上限（1 次）！");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map  = data.asMap();
        map["kjBonusParallel"] = 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .setThreadName("并行安装线程")
    .addRecipeTooltip("§e+512 并行，限 1 次")
    .addRecipeTooltip("§7⇛ §7并行安装线程")
    .build();

// ---------- 超频仓安装：每一级只能按顺序安装一次 ----------
function checkKjOcUpgrade(event as RecipeCheckEvent, requiredLevel as int) as void {
    val map = event.controller.customData.asMap();
    val level = (isNull(map["kjOcLevel"]) ? 0 : map["kjOcLevel"]) as int;
    if (level != requiredLevel) {
        event.setFailed("§c需要超频等级 " + requiredLevel + "，当前等级 " + level + "。每级只能安装一次。");
    }
}

function installKjOc(ctrl as IMachineController, level as int) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    map["kjOcLevel"] = level;
    ctrl.customData = data;
}

RecipeBuilder.newBuilder("kjczgc_oc_upgrade_mk1", "kjczgc", 1)
    .setParallelized(false)
    .addItemInput(<mmce_complement:overclock_hatch>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        checkKjOcUpgrade(event, 0);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        installKjOc(event.controller, 1);
    })
    .setMaxThreads(1)
    .setThreadName("超频安装线程")
    .addRecipeTooltip("§e安装超频仓 Mk.I：等级 0 → 1，+512 并行，限 1 次")
    .build();

RecipeBuilder.newBuilder("kjczgc_oc_upgrade_mk2", "kjczgc", 1)
    .setParallelized(false)
    .addItemInput(<mmce_complement:overclock_hatch:1>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        checkKjOcUpgrade(event, 1);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        installKjOc(event.controller, 2);
    })
    .setMaxThreads(1)
    .setThreadName("超频安装线程")
    .addRecipeTooltip("§e安装超频仓 Mk.II：等级 1 → 2，+1024 并行，限 1 次")
    .build();

RecipeBuilder.newBuilder("kjczgc_oc_upgrade_mk3", "kjczgc", 1)
    .setParallelized(false)
    .addItemInput(<mmce_complement:overclock_hatch:2>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        checkKjOcUpgrade(event, 2);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        installKjOc(event.controller, 3);
    })
    .setMaxThreads(1)
    .setThreadName("超频安装线程")
    .addRecipeTooltip("§e安装超频仓 Mk.III：等级 2 → 3，+2048 并行，限 1 次")
    .build();

// ---------- 集成控制器 ----------
recipes.remove(<modularmachinery:kjczgc_factory_controller>);
recipes.addShaped("verx_r_902_1", <modularmachinery:kjczgc_factory_controller> * 1, [[<modularmachinery:kjczgc_controller>, <contenttweaker:meng_kp1>, null], [null, null, null], [null, null, null]]);

// ---------- 重组配方 ----------
function registerRecombRecipe(id as string, rfPerTick as int, input as IIngredient, output as IItemStack) as void {
    RecipeBuilder.newBuilder(id, "kjczgc", 40)
        .addEnergyPerTickInput(rfPerTick)
        .addItemInput(input)
        .addItemOutput(output)
        .setMaxThreads(1)
        .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            syncKjParallel(event.controller, event.activeRecipe);
        })
        .build();
}

// 木炭 → 煤炭
registerRecombRecipe("kjczgc1", 1600, <minecraft:coal:1>, <minecraft:coal>);
// 锡锭 → 银锭（ic2:ingot:4）
registerRecombRecipe("kjczgc3", 1400, <ore:ingotTin>, <ic2:ingot:4>);
// 煤炭 → 工业钻石（ic2:crafting:19）
registerRecombRecipe("kjczgc4", 2800, <minecraft:coal>, <ic2:crafting:19>);
// 工业钻石 → 钻石
registerRecombRecipe("kjczgc6", 3200, <ic2:crafting:19>, <minecraft:diamond>);
// 萤石 → 大阳光化合物（super_solar_panels:crafting:1）
registerRecombRecipe("kjczgc9", 18000, <minecraft:glowstone>, <super_solar_panels:crafting:1>);
// 萤石粉 → 小阳光化合物（super_solar_panels:crafting:2）
registerRecombRecipe("kjczgc10", 3200, <minecraft:glowstone_dust>, <super_solar_panels:crafting:2>);
// 铁锭 → 铱碎片（ic2:misc_resource:1）
registerRecombRecipe("kjczgc12", 7200, <minecraft:iron_ingot>, <ic2:misc_resource:1>);
// 铱碎片 → 光子（super_solar_panels:crafting:52）
registerRecombRecipe("kjczgc13", 30000, <ic2:misc_resource:1>, <super_solar_panels:crafting:52>);
// 金锭 → 铂粉（thermalfoundation:material:134）
registerRecombRecipe("kjczgc5", 16000, <minecraft:gold_ingot>, <thermalfoundation:material:134>);
// 铜锭 → 镍粉（thermalfoundation:material:133）
registerRecombRecipe("kjczgc15", 1200, <ore:ingotCopper>, <thermalfoundation:material:133>);
// 下界石英 → 氟石簇（mekanism:fluoriteclump）
registerRecombRecipe("kjczgc16", 1200, <minecraft:quartz>, <mekanism:fluoriteclump>);
// 沙子 → 沙砾
registerRecombRecipe("kjczgc8", 1200, <minecraft:sand>, <minecraft:gravel>);
// 下界岩 → 火药 ×2
registerRecombRecipe("kjczgc11", 3200, <minecraft:netherrack>, <minecraft:gunpowder> * 2);
// 泥土 → 黏土
registerRecombRecipe("kjczgc14", 1200, <minecraft:dirt>, <minecraft:clay>);
// 凋灵骷髅头颅 → 下界之星
registerRecombRecipe("kjczgc2", 1120000, <minecraft:skull:1>, <minecraft:nether_star>);
