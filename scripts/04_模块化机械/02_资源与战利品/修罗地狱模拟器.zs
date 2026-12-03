import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;

// ===================== 机器设置 =====================


MachineModifier.setMaxParallelism("XLDY", 18);
MachineModifier.setMaxThreads("XLDY", 4);

// ===================== 配方定义 =====================
// 机器注册名：XLDY
// 能耗：100,000 FE/t
// 并行限制：18

// ---------- 配方1：基础灵魂与材料（30秒） ----------
RecipeBuilder.newBuilder("xldy_soul_and_materials_1", "XLDY", 600)
    .addEnergyPerTickInput(100000)
    // 寰宇支配之剑（不消耗，不受并行影响）
    .addItemInput(<avaritia:infinity_sword>).setChance(0).setParallelizeUnaffected(true)
    // 消耗物品
    .addItemInput(<minecraft:stone>*66).setChance(1.0)
    .addItemInput(<thermalfoundation:material:893>*44).setChance(1.0)
    .addItemInput(<minecraft:rotten_flesh>*64).setChance(1.0)
    // 产出
    .addItemOutput(<flammpfeil.slashblade:proudsoul>*8).setChance(0.8)
    .addItemOutput(<lastsmith:materials:3>*16).setChance(0.7)
    .addItemOutput(<lastsmith:materials:4>*4).setChance(0.15)
    .build();
//   认知滤网已开启!

// ---------- 配方2：无寰宇支配之剑（60秒） ----------
RecipeBuilder.newBuilder("xldy_soul_and_materials_2", "XLDY", 1200)
    .addEnergyPerTickInput(100000)
    // 消耗物品（无需寰宇支配之剑）
    .addItemInput(<minecraft:stone>*666).setChance(1.0)
    .addItemInput(<thermalfoundation:material:893>*44).setChance(1.0)
    .addItemInput(<thaumcraft:flesh_block>*64).setChance(1.0)
    // 产出
    .addItemOutput(<flammpfeil.slashblade:proudsoul>*8).setChance(0.6)
    .addItemOutput(<lastsmith:materials:3>*16).setChance(0.5)
    .addItemOutput(<lastsmith:materials:4>*4).setChance(0.05)
    .build();
//   认知滤网已开启!

// 注魔合成：xldy_factory_controller
mods.thaumcraft.Infusion.registerRecipe(
    "xldy",                                                           // 配方ID
    "",                                                                // 无需前置研究
    <modularmachinery:xldy_factory_controller>,                       // 输出物品
    15,                                                               // 不稳定度
    [
        <aspect:ignis>*444,                                           // 火 (Ignis) 444点
        <aspect:alienis>*444,                                         // 异域 (Alienis) 444点
        <aspect:praecantatio>*444,                                    // 魔法 (Praecantatio) 444点
        <aspect:auram>*444,                                           // 灵气 (Auram) 444点
        <aspect:potentia>*444,                                        // 能量 (Potentia) 444点
        <aspect:perditio>*444,                                        // 破坏 (Perditio) 444点
        <aspect:infernum>*444                                         // 地狱 (Infernum) 444点
    ],
    <draconicevolution:draconic_spawner>,                  // 中央祭坛物品：稳定刷怪笼
    [                                                                  // 周围祭坛物品（共个）
        <minecraft:skull:4>,                                          // 苦力怕头
        <avaritia:block_resource:2>,                                          // 矩阵
        <sakura:sakura_diamond_block>,                                          // 粉色钻石
        <contenttweaker:meng_ny1>,                                            //科技能源
        <draconicadditions:chaos_heart>,                                          // 末影龙头
        <lastsmith:materials:6>,                                    // 宝珠
        <twilightforest:giant_cobblestone>,
        <twilightforest:giant_log>,
        <jaopca:item_singularityancientdebris>
    ]
);