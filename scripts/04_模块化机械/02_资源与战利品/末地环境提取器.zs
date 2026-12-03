#loader crafttweaker reloadable

import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineStructureUpdateEvent;
import crafttweaker.data.IData;
import mods.emcadapter.RecipeAdapter;
import mods.astralsorcery.Altar;

// ===================== 机器 MDTC 配方 =====================
// 机器注册名：MDTC
// 基础处理时间：5秒（100 ticks），受催化剂影响后变为1秒
// 基础能耗：50,000 FE/t，受催化剂影响后变为500,000 FE/t
// 通用催化剂：12个末地传送门框架（不消耗）

<modularmachinery:blockfactorycontroller>.addTooltip("§b===无法作用实体催化剂===");
<modularmachinery:blockfactorycontroller>.addTooltip("§b===进行并行时可能出现bug===");
<modularmachinery:blockfactorycontroller>.addTooltip("§b===综合建议:§c不建议使用§b===");
//避免有人使用而逃课

// ===================== 并行系统（参考超级灌注机） =====================
// 并行来源：初始 20 + 结构并行控制器（按 并行数/64 折算：512→+8、256→+4、64→+1，4/16 档不提供）
//           + 并行安装（每次消耗 1 个 512 控制器，+8）
// 配方执行并行上限：140
global MDTC_MAX_PARALLEL as int = 140;
global MDTC_BASE_PARALLEL as int = 20;   // 初始自带并行
global MDTC_PARALLEL_STEP as int = 8;    // 每次并行安装 +8

MachineModifier.setMaxParallelism("MDTC", 140);
MachineModifier.setMaxThreads("MDTC", 8);

// ---------- 核心线程 ----------
MachineModifier.addCoreThread("MDTC", FactoryRecipeThread.createCoreThread("§1§l驯龙线程"));
MachineModifier.addCoreThread("MDTC", FactoryRecipeThread.createCoreThread("§6§l能量汲取线程"));
MachineModifier.addCoreThread("MDTC", FactoryRecipeThread.createCoreThread("§0§l环境提取线程"));
MachineModifier.addCoreThread("MDTC", FactoryRecipeThread.createCoreThread("§d并行安装线程"));

// ---------- 结构扫描：统计各类并行控制器数量 ----------
MMEvents.onStructureUpdate("MDTC", function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();

    map["pc0"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller>);       // 4
    map["pc1"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:1>);     // 16
    map["pc2"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:2>);     // 64
    map["pc3"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:3>);     // 256
    map["pc4"] = c.getBlocksInPattern(<modularmachinery:blockparallelcontroller:4>);     // 512

    // 初始化并行安装次数
    if (isNull(map["mdtcBonusParallel"])) {
        map["mdtcBonusParallel"] = 0;
    }

    c.customData = dat;
});

// ---------- 并行计算：控制器（按 并行数/64 折算）+ 安装并行，封顶 140 ----------
function calcMdtcParallel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();

    val pc2 = (isNull(map["pc2"]) ? 0 : map["pc2"]) as int;
    val pc3 = (isNull(map["pc3"]) ? 0 : map["pc3"]) as int;
    val pc4 = (isNull(map["pc4"]) ? 0 : map["pc4"]) as int;
    val bonus = (isNull(map["mdtcBonusParallel"]) ? 0 : map["mdtcBonusParallel"]) as int;

    // 4 档(4)、16 档(16) 小于 64，不提供并行加成
    var parallel = MDTC_BASE_PARALLEL + pc2 * 1 + pc3 * 4 + pc4 * 8 + bonus * MDTC_PARALLEL_STEP;
    if (parallel > MDTC_MAX_PARALLEL) {
        parallel = MDTC_MAX_PARALLEL;
    }
    return parallel;
}

// 供每条加工配方的 preCheck 调用
function syncMdtcParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    verxParallel.syncCustom(ctrl, recipe, calcMdtcParallel(ctrl));
}

// ---------- 控制器 GUI ----------
MMEvents.onControllerGUIRender("MDTC", function(e as ControllerGUIRenderEvent) {
    val d = D(e.controller.customData);

    val pc0 = d.getInt("pc0", 0);
    val pc1 = d.getInt("pc1", 0);
    val pc2 = d.getInt("pc2", 0);
    val pc3 = d.getInt("pc3", 0);
    val pc4 = d.getInt("pc4", 0);
    val bonus = d.getInt("mdtcBonusParallel", 0);

    var parallel = MDTC_BASE_PARALLEL + pc2 * 1 + pc3 * 4 + pc4 * 8 + bonus * MDTC_PARALLEL_STEP;
    if (parallel > MDTC_MAX_PARALLEL) {
        parallel = MDTC_MAX_PARALLEL;
    }

    var info as string[] = [
        "§8╔══════ §e末 地 环 境 提 取 器 §8══════╗",
        "§7═══════════════════════",
        "§e ⋙ 并行控制器（4）⇛ §f" + pc0 + "§7（无加成）",
        "§e ⋙ 并行控制器（16）⇛ §f" + pc1 + "§7（无加成）",
        "§e ⋙ 并行控制器（64）⇛ §f" + pc2 + "§7（每个 +1）",
        "§e ⋙ 并行控制器（256）⇛ §f" + pc3 + "§7（每个 +4）",
        "§e ⋙ 并行控制器（512）⇛ §f" + pc4 + "§7（每个 +8）",
        "§e ⋙ 结构并行加成⇛ §f+" + (pc2 * 1 + pc3 * 4 + pc4 * 8),
        "§e ⋙ 并行安装次数⇛ §f" + bonus + "§7（每次 +8）",
        "§7═══════════════════════",
        "§b ⋙ 当前最大并行⇛ §a" + parallel + "§7/§a" + MDTC_MAX_PARALLEL + "§7（初始 " + MDTC_BASE_PARALLEL + "）",
        "§2 ⋙ 核心线程⇛ §1§l驯龙 §7/ §6§l能量汲取 §7/ §0§l环境提取 §7/ §d并行安装",
        "§7 ⋙ 工厂最大线程⇛ §a8"
    ];
    e.extraInfo = verxLib.appendDiagAndTorchHud(info, e.controller, true);
});

// ---------- 并行安装配方（每次 +8 并行，上限 140） ----------
RecipeBuilder.newBuilder("mdtc_parallel_upgrade", "MDTC", 1)
    .setParallelized(false)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        if (calcMdtcParallel(event.controller) >= MDTC_MAX_PARALLEL) {
            event.setFailed("§c已达并行上限（140），无法继续安装！");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map  = data.asMap();
        var bonus = (isNull(map["mdtcBonusParallel"]) ? 0 : map["mdtcBonusParallel"]) as int;
        map["mdtcBonusParallel"] = bonus + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .setThreadName("§d并行安装线程")
    .addRecipeTooltip("[并行安装] 消耗 1 个终极并行控制器（512）")
    .addRecipeTooltip("[并行安装] 每次安装增加 8 并行")
    .addRecipeTooltip("§c§l受§e末影之力§c§l影响，并行效果将大打折扣")
    .addRecipeTooltip("[并行安装] 配方并行上限 140，达到后无法继续安装")
    .addRecipeTooltip("§7⇛ 所属线程：§d并行安装线程")
    .build();

// ---------- 1. 石头 → 末地石 ----------
RecipeBuilder.newBuilder("mdtc_stone_to_endstone", "MDTC", 160)
    .addEnergyPerTickInput(500000)
    .addItemInput(<minecraft:stone>*640).setChance(1.0)
    .addFluidInput(<liquid:ender>*8000)
    .addItemOutput(<minecraft:end_stone>*40).setChance(0.5)
    .addCatalystInput(<minecraft:end_portal_frame>*12,
        ["能量消耗×10", "时间×0.2"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 10.0, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .setThreadName("§0§l环境提取线程")
    .addRecipeTooltip("§7⇛ 所属线程：§0§l环境提取线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMdtcParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 2. 原木 + 谐振末影珍珠 → 末地产物 ----------
RecipeBuilder.newBuilder("mdtc_log_to_ender_items", "MDTC", 120)
    .addEnergyPerTickInput(500000)
    .addItemInput(<minecraft:log>*200).setChance(1.0)
    .addFluidInput(<liquid:ender>*9000)
    .addItemOutput(<minecraft:ender_pearl>*2).setChance(0.01)
    .addItemOutput(<minecraft:chorus_flower>).setChance(0.1)
    .addItemOutput(<minecraft:chorus_fruit>*16).setChance(0.3)
    .addItemOutput(<minecraft:chorus_fruit_popped>*16).setChance(0.25)
    .addCatalystInput(<minecraft:end_portal_frame>*12,
        ["能量消耗×10", "时间×0.2"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 10.0, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()
        ])
        .setChance(0)
    .setThreadName("§0§l环境提取线程")
    .addRecipeTooltip("§7⇛ 所属线程：§0§l环境提取线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMdtcParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 3. 玻璃瓶 + 谐振末影珍珠 → 末地空气 ----------
RecipeBuilder.newBuilder("mdtc_bottle_to_end_air", "MDTC", 100)
    .addEnergyPerTickInput(500000)
    .addItemInput(<minecraft:glass_bottle>*64).setChance(1.0)
    .addFluidInput(<liquid:ender>*1000)
    .addItemOutput(<botania:manaresource:15>*16)
    .addCatalystInput(<minecraft:end_portal_frame>*12,
        ["能量消耗×10", "时间×0.2"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 10.0, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.2, 1, false).build()
        ])
        .setChance(0)
    .setThreadName("§0§l环境提取线程")
    .addRecipeTooltip("§7⇛ 所属线程：§0§l环境提取线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMdtcParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 4. 流体单元(水) + 谐振末影珍珠 → 龙息 (1分钟) ----------
RecipeBuilder.newBuilder("mdtc_water_cell_to_dragon_breath", "MDTC", 1200)
    .addEnergyPerTickInput(500000)
    .addItemInput(<botania:manaresource:15>*64).setChance(1.0)
    .addFluidInput(<liquid:ender>*10000)
    .addItemOutput(<minecraft:dragon_breath>*1).setChance(0.8)
    .addCatalystInput(<minecraft:end_portal_frame>*12,
        ["能量消耗×10", "时间×0.2"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 10.0, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.2, 1, false).build()
        ])
        .setChance(0)
    .setThreadName("§1§l驯龙线程")
    .addRecipeTooltip("§7⇛ 所属线程：§1§l驯龙线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMdtcParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 5. 流体单元 + 金胡萝卜 + 木棍 + 寰宇剑 → 龙息 (2分钟，特殊加速) ----------
RecipeBuilder.newBuilder("mdtc_ultimate_dragon_breath", "MDTC", 240)
    .addEnergyPerTickInput(50000)
    // 通用催化剂（能量×10，时间×0.2）
    .addCatalystInput(<minecraft:end_portal_frame>*12,
        ["能量消耗×10", "时间×0.2"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 10.0, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.2, 1, false).build()
        ])
        .setChance(0)
    //寰宇支配之剑（不消耗）
    .addItemInput(<avaritia:infinity_sword>).setChance(0)
    // 消耗物品
    .addItemInput(<ic2:fluid_cell>*16).setChance(1.0)
    .addItemInput(<minecraft:golden_carrot>).setChance(1.0)
    .addItemInput(<minecraft:stick>).setChance(1.0)
    .addFluidInput(<liquid:ender>*1000)
    .addItemOutput(<minecraft:dragon_breath>*16)
    .setThreadName("§1§l驯龙线程")
    .addRecipeTooltip("§7⇛ 所属线程：§1§l驯龙线程")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMdtcParallel(event.controller, event.activeRecipe);
    })
    .build();

// ---------- 6. 虚影块 contenttweaker:item30 ----------
// 原临时写在 狱火座.zs，现已移回本机器；走「能量汲取」核心线程，参与并行计算
RecipeBuilder.newBuilder("mdtc_item30_shadow", "MDTC", 1200)
    .addEnergyPerTickInput(2560000)
    .addInputs([<circulation_networks:endercore_crystal>, <liquid:ender>*10000])
    .addCatalystInput(<minecraft:end_portal_frame>*12,
        ["能量消耗×10", "时间×0.2"],
        [
            RecipeModifierBuilder.create("modularmachinery:energy", "input", 10.0, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.2, 1, false).build()
        ])
        .setChance(0)
    .addItemOutput(<contenttweaker:item30>)
    .setThreadName("§6§l能量汲取线程")
    .addRecipeTooltip("§7⇛ 所属线程：§6§l能量汲取线程")
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMdtcParallel(event.controller, event.activeRecipe);
    })
    .build();

// §e末地环境提取器控制器
mods.avaritia.ExtremeCrafting.addShaped("mdtc_1", <modularmachinery:mdtc_controller> * 1, [[<draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>], [<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:ender_eye>, <contenttweaker:meng_hexin>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:end_stone>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <minecraft:ender_eye>, <draconicevolution:infused_obsidian>],[<draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>, <draconicevolution:infused_obsidian>]]);

// §e末地环境提取器集成控制器
//mods.avaritia.ExtremeCrafting.addShaped("mdtc_2", <modularmachinery:mdtc_factory_controller> * 1, [[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>], [<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <enderio:block_alloy_endergy:3>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <enderio:block_alloy_endergy:3>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <enderio:block_alloy_endergy:3>, <enderio:block_alloy_endergy:3>, <modularmachinery:mdtc_controller>, <enderio:block_alloy_endergy:3>, <enderio:block_alloy_endergy:3>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <enderio:block_alloy_endergy:3>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <enderio:block_alloy_endergy:3>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_glowstone>, <prefab:block_double_compressed_obsidian>],[<prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>, <prefab:block_double_compressed_obsidian>]]);

//mods.astralsorcery.Altar.addTraitAltarRecipe(string recipeLocation, IItemStack output, int starlight, int craftTickTime, IIngredient[] inputs, @optional String iRequiredConstellationFocusName);

mods.astralsorcery.Altar.addTraitAltarRecipe("mypackname:shaped/internal/altar/mdtc_factory_controller", <modularmachinery:mdtc_factory_controller>, 1, 1, [
  <prefab:block_double_compressed_obsidian>, <jaopca:item_singularityastralstarmetal>, <prefab:block_double_compressed_obsidian>,<jaopca:item_singularitycobalt>, <modularmachinery:mdtc_controller>,
  <jaopca:item_singularityardite>, <prefab:block_double_compressed_obsidian>, <jaopca:item_singularityaquamarine>, <prefab:block_double_compressed_obsidian>,<draconicevolution:chaos_shard>,
  <draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>,<draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>,
  <draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>,<draconicevolution:chaos_shard>,
  <draconicevolution:chaos_shard>,<draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>,<draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>,
  //Outer Items, indices 25+
  <draconicadditions:chaos_heart>, <draconicadditions:chaos_heart>, <draconicadditions:chaos_heart>, <draconicadditions:chaos_heart>, <draconicadditions:chaos_heart>
],
"astralsorcery.constellation.discidia");

