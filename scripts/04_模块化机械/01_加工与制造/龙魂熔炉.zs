
import crafttweaker.item.IItemStack;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;

val MACHINE = "lx_dragonsoul_furnace";

// 10 条自由生产线程 + 公共并行升级库（1 -> 2048）
MachineModifier.setMaxThreads(MACHINE, 10);
verxParallel.setupAllTiers(
    MACHINE,
    "vxp_lx_dragonsoul_furnace",
    "",
    0,
    1,
    2048,
    "龙魂熔炉"
);

// ============================================================================
// 部件元数据表（6 种盔甲部件 + 1 种抛光套件，共 7 组 = 14 条配方）
//   顺序：头盔基底 / 胸甲基底 / 护腿基底 / 靴子基底 / 护甲板 / 护甲夹板 / 抛光套件
// ============================================================================
val PART_ITEMS as IItemStack[] = [
    <conarm:helmet_core>,
    <conarm:chest_core>,
    <conarm:leggings_core>,
    <conarm:boots_core>,
    <conarm:armor_plate>,
    <conarm:armor_trim>,
    <conarm:polishing_kit>
];

val PART_IDS as string[] = [
    "helmet_core",
    "chest_core",
    "leggings_core",
    "boots_core",
    "armor_plate",
    "armor_trim",
    "polishing_kit"
];

val PART_NAMES as string[] = [
    "头盔基底",
    "胸甲基底",
    "护腿基底",
    "靴子基底",
    "护甲板",
    "护甲夹板",
    "抛光套件"
];

// 各部件基础系数 U：8 / 8 / 8 / 8 / 3 / 1 / 2
//   → 四件盔甲基底（头盔/胸甲/护腿/靴子）统一 U=8：锭 16、混沌 40s/2000mB、无尽 80s/800mB
//   → 锭数 = 2*U，混沌耗时 = 100*U，混沌流体 = 250*U，无尽耗时 = 200*U，无尽流体 = 100*U
//   → 整套锭数 = 16*4 + 6 + 2 + 4 = 76 锭
val PART_UNITS as int[] = [8, 8, 8, 8, 3, 1, 2];

val CHAOTIC_INGOT  = <tconevo:metal:10>;
val INFINITY_INGOT = <avaritia:resource:6>;
// 优化 2：四相龙脉枢纽毕业锚点——三阶龙辉晶体（不消耗且不受并行倍增）
val DRAGON_CATALYST = <contenttweaker:xhsj9>;

var i = 0;
while (i < 7) {
    val partItem = PART_ITEMS[i];
    val partId   = PART_IDS[i];
    val partName = PART_NAMES[i];
    val u        = PART_UNITS[i];

    val draconicPart = partItem.withTag({Material: "draconic_metal"});
    val chaoticPart  = partItem.withTag({Material: "chaotic_metal"});
    val infinityPart = partItem.withTag({Material: "infinity_metal"});

    // --- 一、混沌锻造（配方 1–6 + 抛光套件）---
    val ingotCount    = u * 2;        // 16 / 16 / 16 / 16 / 6 / 2 / 4 锭（整套 76 锭）
    val chaoticTicks  = u * 100;      // 40s / 40s / 40s / 40s / 15s / 5s / 10s
    val chaoticGeneMb = u * 250;      // 2000 / 2000 / 2000 / 2000 / 750 / 250 / 500 mB

    RecipeBuilder.newBuilder("dsf_chaotic_" + partId, MACHINE, chaoticTicks)
        .setLoadJEI(true)
        .setParallelized(true)
        .addEnergyPerTickInput(50000000L)
        .addItemInput(draconicPart * 1)
        .addItemInput(CHAOTIC_INGOT * ingotCount)
        .addFluidInput(<liquid:chaotic_dragon_gene> * chaoticGeneMb)
        .addItemOutput(chaoticPart * 1)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            verxParallel.sync(event.controller, event.activeRecipe, MACHINE);
        })
        .addRecipeTooltip("§5§l✦ 混沌锻造 · §d混沌" + partName)
        .build();

    // --- 二、无尽升阶锻造（配方 7–12 + 抛光套件，需三阶龙辉晶体催化）---
    val infTicks   = u * 200;         // 80s / 80s / 80s / 80s / 30s / 10s / 20s
    val infFluidMb = u * 100;         // 800 / 800 / 800 / 800 / 300 / 100 / 200 mB

    RecipeBuilder.newBuilder("dsf_infinity_" + partId, MACHINE, infTicks)
        .setLoadJEI(true)
        .setParallelized(true)
        .addEnergyPerTickInput(200000000L)
        .addInput(DRAGON_CATALYST * 1).setChance(0.0).setParallelizeUnaffected(true)
        .addItemInput(chaoticPart * 1)
        .addItemInput(INFINITY_INGOT * ingotCount)
        .addFluidInput(<liquid:molten_supercritical_infinity_liquid> * infFluidMb)
        .addItemOutput(infinityPart * 1)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            verxParallel.sync(event.controller, event.activeRecipe, MACHINE);
        })
        .addRecipeTooltip("§6§l✦ 无尽升阶 · §f无尽" + partName)
        .addRecipeTooltip("§7能耗 §c200,000,000 FE/t §8| §7耗时 §f" + (infTicks / 20) + " 秒")
        .build();

    i += 1;
}

// ============================================================================
// 三、龙魂熔炉专属中文 HUD（并行进度条 + 加速火把 + 活跃线程状态）
// ============================================================================
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val status = ctrl.isWorking
        ? "§a● 龙炎锻造中 §8(§e" + verxLib.countActiveRecipes(ctrl) + "§7/10 线程§8)"
        : "§7○ 炉膛待机";
    var info as string[] = [
        "§8╔════ §c§l龙魂工程 · 龙魂熔炉 §8════╗",
        "§7 ▸ 状态: " + status,
    ];
    info = verxParallel.appendHud(info, ctrl, MACHINE);
    event.extraInfo = verxLib.appendTorchHud(info, ctrl);
});
