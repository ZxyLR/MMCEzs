#loader crafttweaker reloadable

import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.astralsorcery.Altar;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;


// ===================== 常量 =====================
val MACHINE = "lx_xnc";                 // 机器注册名
val STARLIGHT = 60000;                  // 每条星链的星能产出

val MAX_PARALLELISM = 10;               // 并行数上限（必须与 getMaxParallelism() 内的 cap 一致）
val MAX_UPGRADES = 5;                   // 升级上限：1 + 5*2 = 11 → 封顶 10，故最多 5 级
//
// !! 注意：顶层 function 内部**读不到**上面的 val（CrT 1.12 的函数不捕获脚本作用域，
//    会报 could not find XXX）。所以「初始并行 1 / 每级 +2 / 上限 10」这条公式写在
//    getMaxParallelism() 里、用局部变量实现，改数值时请连同上面的 MAX_PARALLELISM 一起改。


// ===================== 并行升级（写法对齐包内 星隙钻熔机.zs）=====================
function getParallelUpgrades(ctrl as IMachineController) as int {
    val data = ctrl.customData;
    if (isNull(data)) {
        return 0;
    }
    val map = data.asMap();
    if (isNull(map["xnfsqparallelUpgrades"])) {
        return 0;
    }
    return map["xnfsqparallelUpgrades"] as int;
}

function getMaxParallelism(upgrades as int) as int {
    // 必须与文件顶部 BASE_PARALLELISM / PARALLEL_PER_UPGRADE / MAX_PARALLELISM 保持一致
    val baseParallel = 1;
    val perUpgrade = 2;
    val cap = 10;
    var parallelism = baseParallel + upgrades * perUpgrade;
    if (parallelism > cap) {
        parallelism = cap;
    }
    return parallelism;
}

// 每次配方检查时，把升级等级换算成并行数同步给本次运行
function syncParallel_xnfsq(event as RecipeCheckEvent) as void {
    val parallelism = getMaxParallelism(getParallelUpgrades(event.controller));
    
    verxParallel.syncRecipeLimit(event.activeRecipe, parallelism);
}


// ===================== 星能仓（五彩祭坛 / Trait Altar · 难度对齐群星映射坛）=====================
mods.astralsorcery.Altar.addTraitAltarRecipe("mypackname:shaped/internal/altar/lx_xnc_controller", <modularmachinery:lx_xnc_controller>, 6000, 200, [
	null, <twilightforest:moon_dial>, null,
	<astralsorcery:blockstarlightinfuser>, <contenttweaker:meng_ny1>, <astralsorcery:blockstarlightinfuser>,
	null, <modularmachinery:xhjhjt_controller>, null,
	null, null, null, null,
	<contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>, <contenttweaker:starlight_tome>,
	null, null, null, null,
	//Outer Items, indices 25+
	<minecraft:end_rod>, <astralsorcery:itemcraftingcomponent:4>, <minecraft:end_rod>, <astralsorcery:itemcraftingcomponent:4>, <minecraft:end_rod>, <astralsorcery:itemcraftingcomponent:4>, <minecraft:end_rod>, <astralsorcery:itemcraftingcomponent:4>
],
"astralsorcery.constellation.octans");

//==================星能仓==================


//集成控制器
recipes.remove(<modularmachinery:lx_xnc_factory_controller>);
recipes.addShaped("verx_r_45_1", <modularmachinery:lx_xnc_factory_controller> * 1, [[<modularmachinery:lx_xnc_controller>, <contenttweaker:meng_kp1>, null], [null, null, null], [null, null, null]]);


// ===================== 工厂线程（共 14 个核心线程）=====================

// 机器级并行上限，给配方级并行留出空间（配方实际并行数由升级等级决定）
MachineModifier.setMaxParallelism(MACHINE, MAX_PARALLELISM);

//星能重组：只跑两条水晶配方（xnc12 天体水晶石 / xnc13 水晶石）
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("星能重组").addRecipe("xnc12").addRecipe("xnc13"));
//攻烈座
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("攻烈座星链").addRecipe("xnc0"));
//遁甲
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("遁甲座星链").addRecipe("xnc1"));
//虚御
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("虚御座星链").addRecipe("xnc2"));
//生息
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("生息座星链").addRecipe("xnc3"));
//解离
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("解离座星链").addRecipe("xnc4"));
//圣芒
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("圣芒座星链").addRecipe("xnc5"));
//金晶
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("金晶座星链").addRecipe("xnc6"));
//时钟
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("时钟座星链").addRecipe("xnc7"));
//南极座
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("南极座星链").addRecipe("xnc8"));
//牧夫座
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("牧夫座星链").addRecipe("xnc9"));
//天炉
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("天炉座星链").addRecipe("xnc10"));
//唤生
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("唤生座星链").addRecipe("xnc11"));
//并行安装
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("xnfsqparallel_upgrade"));


// ===================== 并行升级配方 =====================
RecipeBuilder.newBuilder("xnfsqparallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<packagedastral:constellation_focus>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        if (getParallelUpgrades(event.controller) >= MAX_UPGRADES) {
            event.setFailed("已达到并行升级上限（" + MAX_UPGRADES + " 级）！无法继续升级。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val controller = event.controller;
        val data = controller.customData;
        val map = data.asMap();
        val next = getParallelUpgrades(controller) + 1;
        map["xnfsqparallelUpgrades"] = next;
        controller.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗星座核心，为机器增加并行数量")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .build();

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val controller = event.controller;
    val upgrades = getParallelUpgrades(controller);
    val maxParallel = getMaxParallelism(upgrades);
    var info as string[] = [];
    info += "╔══════ §4星 能 发 散 仓§8══════╗";
    info += "§e并行升级数量: §a" + upgrades + "§r / " + MAX_UPGRADES;
    info += "§e当前最大并行数: §b" + maxParallel + "§r / " + MAX_PARALLELISM;
    if (controller.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9==============================";
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});


// ===================== 星链配方 =====================
//天体水晶石
RecipeBuilder.newBuilder("xnc12", MACHINE, 3600)
    .addInputs([<astralsorcery:itemrockcrystalsimple>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}})
,<astraladditions:block_starmetal>, <liquid:astralsorcery.liquidstarlight> * 1000])
    .addItemOutput(<astralsorcery:itemcelestialcrystal>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}}))
    .setThreadName("星能重组")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//水晶石
RecipeBuilder.newBuilder("xnc13", MACHINE, 1200)
    .addInputs([<astralsorcery:blockcustomore>, <liquid:astralsorcery.liquidstarlight> * 1000])
    .addItemOutput(<astralsorcery:itemrockcrystalsimple>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 1, size: 1, fract: 0, purity: 1, sizeOverride: -1}}}))
    .setThreadName("星能重组")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//攻烈座 (Discidia)
RecipeBuilder.newBuilder("xnc0", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.discidia", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("discidia")
    .addStarlightOutput(STARLIGHT)
    .setThreadName("攻烈座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//遁甲 (Armara)
RecipeBuilder.newBuilder("xnc1", MACHINE, 2)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.armara", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("armara")
    .addStarlightOutput(STARLIGHT)
    .setThreadName("遁甲座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//虚御 (Vicio)
RecipeBuilder.newBuilder("xnc2", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.vicio", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("vicio")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("虚御座星链")      
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//生息 (Aevitas)
RecipeBuilder.newBuilder("xnc3", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.aevitas", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("aevitas")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("生息座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//解离 (Evorsio)
RecipeBuilder.newBuilder("xnc4", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.evorsio", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("evorsio")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("解离座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//圣芒 (Lucerna)
RecipeBuilder.newBuilder("xnc5", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.lucerna", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("lucerna")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("圣芒座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//金晶 (Mineralis)
RecipeBuilder.newBuilder("xnc6", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.mineralis", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("mineralis")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("金晶座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//时钟 (Horologium)
RecipeBuilder.newBuilder("xnc7", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.horologium", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("horologium")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("时钟座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//南极座 (Octans)
RecipeBuilder.newBuilder("xnc8", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.octans", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("octans")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("南极座星链")       // 修复：原来写成繁体「南極座星链」，与线程名不匹配 → 配方永远跑不了
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//牧夫座 (Bootes)
RecipeBuilder.newBuilder("xnc9", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.bootes", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("bootes")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("牧夫座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//天炉 (Fornax)
RecipeBuilder.newBuilder("xnc10", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.fornax", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("fornax")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("天炉座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();

//唤生 (Pelotrio)
RecipeBuilder.newBuilder("xnc11", MACHINE, 5)
    .addFluidPerTickInput(<liquid:astralsorcery.liquidstarlight>)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.pelotrio", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}, collectorType: 1}}) * 4)
.setChance(0).setParallelizeUnaffected(true)
    .addConstellationInput("pelotrio")
    .setTime(0, 24000)
    .addStarlightOutput(STARLIGHT)
    .setThreadName("唤生座星链")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncParallel_xnfsq(event);
    })
    .build();
