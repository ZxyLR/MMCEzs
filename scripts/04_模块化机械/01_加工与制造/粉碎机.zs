import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.Sync;
import crafttweaker.world.IBlockPos;
import crafttweaker.world.IWorld;
import crafttweaker.item.IItemStack;
import crafttweaker.data.IData;
import crafttweaker.item.IIngredient;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.WeightedItemStack;
import mod.mekanism.gas.IGasStack;
import mods.astralsorcery.Altar;
import crafttweaker.item.IWeightedIngredient;

recipes.remove(<modularmachinery:lx_fsj_factory_controller>);
recipes.addShaped("verx_r_33_1", <modularmachinery:lx_fsj_factory_controller> * 1, [
    [<modularmachinery:lx_fsj_controller>, <contenttweaker:meng_kp1>, null],
    [null, null, null],
    [null, null, null]
]);


val MACHINE = "lx_fsj";          //机器ID
var counter = 0;

MachineModifier.setMaxThreads(MACHINE, 10);
MachineModifier.setMaxParallelism(MACHINE, 4097);

// ===================== 并行升级配置 =====================
val FSJ_PER_UPGRADE  = 512;      // 每个终极并行控制器提供的并行数
val FSJ_MAX_UPGRADES = 1;        // 上限 1 个
val FSJ_OC_MK1       = 512;      // 超频仓 Mk.I 提供 512 并行（每种只能安装 1 次）
val FSJ_OC_MK2       = 1024;     // 超频仓 Mk.II 提供 1024 并行（须先装 Mk.I，每种 1 次）
val FSJ_OC_MK3       = 2048;     // 超频仓 Mk.III 提供 2048 并行（须先装 Mk.II，每种 1 次）
val FSJ_OC_MAX       = 3584;     // 三种各装一次：512 + 1024 + 2048
val FSJ_MAX_PARALLEL = 4097;     // 整机并行上限（1 + 并行安装 512 + 超频 3584）


// 并行安装线程：只挂载下面那一条升级配方
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("FSJparallel_upgrade"));

// 超频安装线程：挂载三条超频仓升级配方
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("超频安装")
    .addRecipe("FSJoc_upgrade_mk1")
    .addRecipe("FSJoc_upgrade_mk2")
    .addRecipe("FSJoc_upgrade_mk3"));

// ===================== 并行同步函数 =====================
// 在每个加工配方的 preCheck 里调用，把 ActiveMachineRecipe.maxParallelism 顶上去。
// 注意：tryRestartRecipe() 每次重启都会把 maxParallelism 重置为
// factory.getAvailableParallelism()，所以必须靠 preCheck 每 tick 重新写一遍
// （onRestartCheck -> checkPreStartResult 会重跑 preCheck）。
function syncParallel_fsj(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    val FSJ_PER_UPGRADE  = 512;      // 函数作用域内必须重新声明，见上方说明
    val FSJ_MAX_PARALLEL = 4097;

    val data = ctrl.customData;
    val map = data.asMap();
    var upgrades = (isNull(map["FSJparallelUpgrades"]) ? 0 : map["FSJparallelUpgrades"]) as int;
    // 超频等级 0..3：0=未安装，1=Mk.I，2=Mk.II，3=Mk.III（参考血魔法祭坛存储等级：只能按顺序各升一次）
    var ocLevel = 0;
    if (!isNull(map["FSJocLevel"])) {
        ocLevel = map["FSJocLevel"] as int;
    } else {
        // 旧存档迁移：按旧的累计超频点数反推等级
        var legacy = (isNull(map["FSJoverclockParallel"]) ? 0 : map["FSJoverclockParallel"]) as int;
        if (legacy >= 3584) { ocLevel = 3; }
        else if (legacy >= 1536) { ocLevel = 2; }
        else if (legacy >= 512) { ocLevel = 1; }
    }
    var ocPoints = 0;
    if (ocLevel >= 1) { ocPoints += 512; }
    if (ocLevel >= 2) { ocPoints += 1024; }
    if (ocLevel >= 3) { ocPoints += 2048; }
    var newParallel = 1 + upgrades * FSJ_PER_UPGRADE + ocPoints;
    if (newParallel > FSJ_MAX_PARALLEL) {
        newParallel = FSJ_MAX_PARALLEL;
    }
    verxParallel.syncCustom(ctrl, recipe, newParallel);
}

// ===================== 并行升级配方 =====================
RecipeBuilder.newBuilder("FSJparallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val FSJ_MAX_UPGRADES = 1;    // lambda 里本可捕获顶层 val，这里防御性重声明
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["FSJparallelUpgrades"]) ? 0 : map["FSJparallelUpgrades"]) as int;
        if (current >= FSJ_MAX_UPGRADES) {
            event.setFailed("§c已达并行升级上限！无法继续升级。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["FSJparallelUpgrades"]) ? 0 : map["FSJparallelUpgrades"]) as int;
        map["FSJparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗终极并行控制器，为粉碎机增加 512 并行")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .setMaxThreads(1)
    .build();

// ===================== 超频并行升级配方 =====================
// 消耗超频仓换并行，参考血魔法祭坛的存储等级升级：0→Mk.I→Mk.II→Mk.III 顺序状态机，
// 每类超频仓只能安装一次（512 + 1024 + 2048 = 3584），防止拿廉价 Mk.I 无限堆并行。
// 注意：这里消耗的是“物品形态”的超频仓；把超频仓放进机器结构走的是
// mmce_complement 的时长/能耗倍率（结构仓不会被消耗），两条路径互不影响。
RecipeBuilder.newBuilder("FSJoc_upgrade_mk1", MACHINE, 1)
    .setParallelized(false)
    .addItemInput(<mmce_complement:overclock_hatch>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        var level = 0;
        if (!isNull(map["FSJocLevel"])) {
            level = map["FSJocLevel"] as int;
        } else {
            var legacy = (isNull(map["FSJoverclockParallel"]) ? 0 : map["FSJoverclockParallel"]) as int;
            if (legacy >= 3584) { level = 3; }
            else if (legacy >= 1536) { level = 2; }
            else if (legacy >= 512) { level = 1; }
        }
        if (level != 0) {
            event.setFailed("§c超频仓 Mk.I 已经安装过了，每类超频仓只能安装一次！");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["FSJocLevel"] = 1;
        map["FSJoverclockParallel"] = 512;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[超频安装] 消耗 1 个超频仓 Mk.I，为粉碎机增加 512 并行")
    .addRecipeTooltip("[超频安装] 每类超频仓只能用一次：512+1024+2048=3584 并行")
    .addRecipeTooltip("[超频安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("超频安装")
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("FSJoc_upgrade_mk2", MACHINE, 1)
    .setParallelized(false)
    .addItemInput(<mmce_complement:overclock_hatch:1>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        var level = 0;
        if (!isNull(map["FSJocLevel"])) {
            level = map["FSJocLevel"] as int;
        } else {
            var legacy = (isNull(map["FSJoverclockParallel"]) ? 0 : map["FSJoverclockParallel"]) as int;
            if (legacy >= 3584) { level = 3; }
            else if (legacy >= 1536) { level = 2; }
            else if (legacy >= 512) { level = 1; }
        }
        if (level != 1) {
            event.setFailed("§c超频仓 Mk.II 需要先安装 Mk.I，且每类超频仓只能安装一次（当前超频等级 " + level + "）。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["FSJocLevel"] = 2;
        map["FSJoverclockParallel"] = 1536;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[超频安装] 消耗 1 个超频仓 Mk.II，为粉碎机增加 1024 并行")
    .addRecipeTooltip("[超频安装] 每类超频仓只能用一次：512+1024+2048=3584 并行")
    .addRecipeTooltip("[超频安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("超频安装")
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("FSJoc_upgrade_mk3", MACHINE, 1)
    .setParallelized(false)
    .addItemInput(<mmce_complement:overclock_hatch:2>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val map = event.controller.customData.asMap();
        var level = 0;
        if (!isNull(map["FSJocLevel"])) {
            level = map["FSJocLevel"] as int;
        } else {
            var legacy = (isNull(map["FSJoverclockParallel"]) ? 0 : map["FSJoverclockParallel"]) as int;
            if (legacy >= 3584) { level = 3; }
            else if (legacy >= 1536) { level = 2; }
            else if (legacy >= 512) { level = 1; }
        }
        if (level != 2) {
            event.setFailed("§c超频仓 Mk.III 需要先安装 Mk.II，且每类超频仓只能安装一次（当前超频等级 " + level + "）。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["FSJocLevel"] = 3;
        map["FSJoverclockParallel"] = 3584;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[超频安装] 消耗 1 个超频仓 Mk.III，为粉碎机增加 2048 并行")
    .addRecipeTooltip("[超频安装] 每类超频仓只能用一次：512+1024+2048=3584 并行")
    .addRecipeTooltip("[超频安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("超频安装")
    .setMaxThreads(1)
    .build();

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9╔══════ §b粉 碎 机 §9══════╗";
    info += "§9═══════════════════════";
    val FSJ_PER_UPGRADE  = 512;      // lambda 里本可捕获顶层 val，这里防御性重声明
    val FSJ_OC_MAX       = 3584;
    val FSJ_MAX_PARALLEL = 4097;
    var upgrades = (isNull(map["FSJparallelUpgrades"]) ? 0 : map["FSJparallelUpgrades"]) as int;
    var ocLevel = 0;
    if (!isNull(map["FSJocLevel"])) {
        ocLevel = map["FSJocLevel"] as int;
    } else {
        var legacy = (isNull(map["FSJoverclockParallel"]) ? 0 : map["FSJoverclockParallel"]) as int;
        if (legacy >= 3584) { ocLevel = 3; }
        else if (legacy >= 1536) { ocLevel = 2; }
        else if (legacy >= 512) { ocLevel = 1; }
    }
    var ocPoints = 0;
    if (ocLevel >= 1) { ocPoints += 512; }
    if (ocLevel >= 2) { ocPoints += 1024; }
    if (ocLevel >= 3) { ocPoints += 2048; }
    var maxParallel = 1 + upgrades * FSJ_PER_UPGRADE + ocPoints;
    if (maxParallel > FSJ_MAX_PARALLEL) {
        maxParallel = FSJ_MAX_PARALLEL;
    }
    info += "§e并行升级数量: §a" + upgrades + "§r / 1";
    info += "§e超频仓等级: §b" + ocLevel + "§r / 3 （每类限 1 次）";
    info += "§e超频并行点数: §b" + ocPoints + "§r / " + FSJ_OC_MAX;
    info += "§e当前最大并行数: §b" + maxParallel + "§r / " + FSJ_MAX_PARALLEL;
    info += "§9═══════════════════════";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9═══════════════════════";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

RecipeAdapter.create(MACHINE, "immersiveengineering:crusher")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration","input", 0.6, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 10, 1, false).build())
//	.addInput(<plustic:centrifuge:1>).setChance(0).setParallelizeUnaffected(true)
	.addRecipeTooltip("§b➡️粉碎")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_fsj(event.controller, event.activeRecipe);
    })
    .setMaxThreads(1)
    .build();
	//碱
RecipeBuilder.newBuilder("lx_fsj" + counter, MACHINE, 20)
.addEnergyPerTickInput(1000)
.addInputs([<minecraft:stonebrick>])
.addOutput(<sakura:materials:35>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallel_fsj(event.controller, event.activeRecipe);
})
.setMaxThreads(1)
.build();
counter += 1;
//氟石
RecipeBuilder.newBuilder("lx_fsj" + counter, MACHINE, 20)
.addEnergyPerTickInput(1000)
.addInput(<minecraft:stone:3>)
.addOutput(<mekanism:otherdust:7>).setChance(0.9)
.addOutput(<nuclearcraft:gem_dust:9>).setChance(0.7)
.addOutput(<nuclearcraft:dust:10>).setChance(0.4)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    syncParallel_fsj(event.controller, event.activeRecipe);
})
.setMaxThreads(1)
.build();
counter += 1;
