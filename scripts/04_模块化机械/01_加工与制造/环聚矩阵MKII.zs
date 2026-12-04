#loader crafttweaker reloadable

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import crafttweaker.item.IIngredient;
import crafttweaker.item.IItemStack;


// §l§5环聚矩阵MKII集成控制器
recipes.remove(<modularmachinery:jhjz_factory_controller>);
mods.avaritia.ExtremeCrafting.addShaped("hjjzmkii", <modularmachinery:jhjz_factory_controller> * 1, [[<draconicevolution:chaos_shard:1>, <draconicevolution:chaos_shard:1>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <draconicevolution:chaos_shard:1>], [<draconicevolution:chaos_shard:1>, <moreplates:crystalline_pink_slime_gear>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <moreplates:crystalline_pink_slime_gear>, <mekanismecoenergistics:ecotransmitter:0>],[<mekanismecoenergistics:ecotransmitter:0>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <contenttweaker:meng_hx1>, <gravisuite:crafting:2>, <contenttweaker:meng_hx1>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanismecoenergistics:ecotransmitter:0>],[<mekanismecoenergistics:ecotransmitter:0>, <mekanism:basicblock:10>, <contenttweaker:meng_zujian>, <tconevo:metal:13>, <draconicevolution:crafting_injector:3>, <tconevo:metal:13>, <contenttweaker:meng_zujian>, <mekanism:basicblock:10>, <mekanismecoenergistics:ecotransmitter:0>],[<mekanismecoenergistics:ecotransmitter:0>, <mekanism:basicblock:10>, <contenttweaker:meng_zujian>, <draconicevolution:crafting_injector:3>, <packageddraconic:fusion_crafter>, <draconicevolution:crafting_injector:3>, <contenttweaker:meng_zujian>, <mekanism:basicblock:10>, <mekanismecoenergistics:ecotransmitter:0>],[<mekanismecoenergistics:ecotransmitter:0>, <mekanism:basicblock:10>, <contenttweaker:meng_zujian>, <tconevo:metal:13>, <draconicevolution:crafting_injector:3>, <tconevo:metal:13>, <contenttweaker:meng_zujian>, <mekanism:basicblock:10>, <mekanismecoenergistics:ecotransmitter:0>],[<mekanismecoenergistics:ecotransmitter:0>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <contenttweaker:meng_hx1>, <gravisuite:crafting:2>, <contenttweaker:meng_hx1>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanismecoenergistics:ecotransmitter:0>],[<draconicevolution:chaos_shard:1>, <moreplates:crystalline_pink_slime_gear>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <mekanism:basicblock:10>, <moreplates:crystalline_pink_slime_gear>, <draconicevolution:chaos_shard:1>],[<draconicevolution:chaos_shard:1>, <draconicevolution:chaos_shard:1>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <mekanismecoenergistics:ecotransmitter:0>, <draconicevolution:chaos_shard:1>, <draconicevolution:chaos_shard:1>]]);


 
// ===================== 线程配置 =====================
val MACHINE = "jhjz";                        //机器ID
 
// 设置最大线程数
MachineModifier.setMaxThreads( "jhjz", 13);       
 
// 为每个配方创建独立的核心线程
// ===================== 并行升级配方 =====================
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("jhjz", "vxp_jhjz", "JHJZparallelUpgrades", 512, 128, 4096, "环聚矩阵MKII");
     
// ===================== GUI显示并行升级 =====================
MMEvents.onControllerGUIRender( "jhjz", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    var info as string[] = [];
    info += "§e————— 能量回路导通 ——————";
    info += "§e————— 系统自检完成 ——————";
    info += "§6====环聚矩阵MKII进入工作状态====";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "jhjz"), event.controller, true);
});


RecipeBuilder.newBuilder("jhjz_szfl", "jhjz", 20)        //双足飞龙核心
    .addEnergyPerTickInput(45000)
    .addItemInput(<draconicevolution:draconic_core> * 5)
    .addItemInput(<draconicevolution:draconium_block> * 2)
    .addItemInput(<minecraft:emerald_block>)
    .addItemInput(<minecraft:nether_star> * 2)
    .addItemOutput(<draconicevolution:wyvern_core>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();


RecipeBuilder.newBuilder("jhjz_jxhx", "jhjz", 20)        //觉醒核心
    .addEnergyPerTickInput(512000)
    .addItemInput(<draconicevolution:crafting_injector:1> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<moreplates:awakened_draconium_gear>)
    .addItemInput(<draconicevolution:wyvern_core> * 4)
    .addItemInput(<super_solar_panels:crafting:13>)
    .addItemInput(<minecraft:nether_star> * 2)
    .addItemOutput(<draconicevolution:awakened_core>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_hdhx", "jhjz", 20)        //混沌核心
    .addEnergyPerTickInput(1024000)
    .addItemInput(<draconicevolution:crafting_injector:2> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:draconic_block> * 6)
    .addItemInput(<draconicevolution:awakened_core> * 4)
    .addItemInput(<draconicevolution:chaos_shard>)
    .addItemOutput(<draconicevolution:chaotic_core>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_1", "jhjz", 20)        //觉醒龙块
    .addEnergyPerTickInput(35000000)
    .addItemInput(<draconicevolution:crafting_injector:2> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:draconium_block> * 4)
    .addItemInput(<draconicevolution:wyvern_core> * 6)
    .addItemInput(<draconicevolution:dragon_heart>)
    .addItemOutput(<draconicevolution:draconic_block> * 4)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_2", "jhjz", 20)        //混沌龙能量核心
    .addEnergyPerTickInput(800000000)
    .addItemInput(<draconicevolution:crafting_injector:2> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:draconic_energy_core> * 4)
    .addItemInput(<draconicevolution:chaos_shard>)
    .addItemInput(<draconicevolution:draconium_block> * 4)
    .addItemOutput(<draconicadditions:chaotic_energy_core>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_3", "jhjz", 20)        //飞龙注入
    .addEnergyPerTickInput(51200)
    .addItemInput(<draconicevolution:wyvern_core> * 2)
    .addItemInput(<draconicevolution:draconic_core> * 2)
    .addItemInput(<draconicevolution:crafting_injector>)
    .addItemInput(<draconicevolution:draconium_block>)
    .addItemInput(<minecraft:nether_star> * 4)
    .addItemOutput(<draconicevolution:crafting_injector:1>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_4", "jhjz", 20)        //神龙注入
    .addEnergyPerTickInput(4500000)
    .addItemInput(<draconicevolution:crafting_injector:1> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:draconic_block>)
    .addItemInput(<draconicevolution:wyvern_core> * 2)
    .addItemInput(<draconicevolution:crafting_injector:1>)
    .addItemInput(<minecraft:nether_star> * 4)
    .addItemInput(<minecraft:dragon_egg>)
    .addItemOutput(<draconicevolution:crafting_injector:2>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_5", "jhjz", 20)        //混沌注入
    .addEnergyPerTickInput(9000000)
    .addItemInput(<draconicevolution:crafting_injector:2> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:crafting_injector:2>)
    .addItemInput(<draconicevolution:chaotic_core> * 2)
    .addItemInput(<minecraft:dragon_egg>)
    .addItemInput(<draconicevolution:chaos_shard>)
    .addItemOutput(<draconicevolution:crafting_injector:3>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_6", "jhjz", 20)        //混沌水晶
    .addEnergyPerTickInput(400000000)
    .addItemInput(<draconicevolution:crafting_injector:3> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:neutron> * 1000)
    .addItemInput(<draconicevolution:chaos_shard> * 5)
    .addItemOutput(<draconicadditions:chaos_crystal_stable>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_7", "jhjz", 20)        //混沌锭
    .addEnergyPerTickInput(50000000)
    .addItemInput(<draconicevolution:crafting_injector:3> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:chaotic_core>)
    .addItemInput(<minecraft:dragon_egg> * 2)
    .addItemInput(<draconicevolution:draconic_energy_core>)
    .addItemInput(<tconevo:material>)
    .addItemOutput(<tconevo:metal:10>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_8", "jhjz", 20)        //神龙锭
    .addEnergyPerTickInput(204800)
    .addItemInput(<draconicevolution:crafting_injector:2> * 8).setChance(0.0).setParallelizeUnaffected(true)
    .addItemInput(<draconicevolution:awakened_core>)
    .addItemInput(<minecraft:nether_star> * 2)
    .addItemInput(<draconicevolution:wyvern_energy_core>)
    .addItemInput(<tconevo:material>)
    .addItemOutput(<tconevo:metal:5>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("jhjz_9", "jhjz", 20)        //充能龙块
    .addEnergyPerTickInput(5000000)
    .addItemInput(<draconicevolution:draconium_block>* 9)
    .addItemInput(<minecraft:coal_block> * 2)
    .addItemOutput(<draconicevolution:draconium_block:1>* 9)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {        //关键：在配方开始前，动态读取最大并行数量
    verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
    })
    .setMaxThreads(1)
    .build();

// 能量水晶升级：每批保留八个对应等级的注入器，聚合核心和材料按并行数消耗。
function registerEnergyCrystalUpgrade(recipeName as string, previous as IItemStack, result as IItemStack,
    energyPerTick as long, materials as IIngredient[],
    injector as IItemStack = <draconicevolution:crafting_injector:3>) as void {
    RecipeBuilder.newBuilder(recipeName, "jhjz", 20)
        .addEnergyPerTickInput(energyPerTick)
        .addItemInput(injector * 8).setChance(0.0).setParallelizeUnaffected(true)
        .addItemInput(previous)
        .addItemInputs(materials)
        .addItemOutput(result)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            verxParallel.sync(event.controller, event.activeRecipe, "jhjz");
        })
        .setMaxThreads(1)
        .build();
}

// 混沌级：102,400,000 RF / 个
val chaosCrystalMaterials as IIngredient[] = [
    <draconicevolution:chaotic_core> * 2,
    <draconicevolution:chaos_shard> * 2,
    <draconicevolution:draconic_ingot> * 4
];
registerEnergyCrystalUpgrade("jhjz_crystal_relay_chaos",
    <draconicevolution:energy_crystal:2>, <techadditions:energy_crystal_pro:0>,
    5120000, chaosCrystalMaterials);
registerEnergyCrystalUpgrade("jhjz_crystal_io_chaos",
    <draconicevolution:energy_crystal:5>, <techadditions:energy_crystal_pro:3>,
    5120000, chaosCrystalMaterials);
registerEnergyCrystalUpgrade("jhjz_crystal_wireless_chaos",
    <draconicevolution:energy_crystal:8>, <techadditions:energy_crystal_pro:6>,
    5120000, chaosCrystalMaterials);

// 星核级：512,000,000 RF / 个
val stellarCrystalMaterials as IIngredient[] = [
    <contenttweaker:bs9>,
    <contenttweaker:star_limpid_ingot> * 2,
    <contenttweaker:star_limpid_shard> * 3,
    <draconicevolution:chaotic_core> * 2
];
registerEnergyCrystalUpgrade("jhjz_crystal_relay_stellar",
    <techadditions:energy_crystal_pro:0>, <techadditions:energy_crystal_pro:1>,
    25600000, stellarCrystalMaterials);
registerEnergyCrystalUpgrade("jhjz_crystal_io_stellar",
    <techadditions:energy_crystal_pro:3>, <techadditions:energy_crystal_pro:4>,
    25600000, stellarCrystalMaterials);
registerEnergyCrystalUpgrade("jhjz_crystal_wireless_stellar",
    <techadditions:energy_crystal_pro:6>, <techadditions:energy_crystal_pro:7>,
    25600000, stellarCrystalMaterials);

// 寰宇级：2,048,000,000 RF / 个
val cosmicCrystalMaterials as IIngredient[] = [
    <contenttweaker:hx1>,
    <avaritia:resource:5> * 2,
    <avaritia:resource:6> * 2,
    <contenttweaker:star_limpid_ingot> * 3
];
registerEnergyCrystalUpgrade("jhjz_crystal_relay_cosmic",
    <techadditions:energy_crystal_pro:1>, <techadditions:energy_crystal_pro:2>,
    102400000, cosmicCrystalMaterials);
registerEnergyCrystalUpgrade("jhjz_crystal_io_cosmic",
    <techadditions:energy_crystal_pro:4>, <techadditions:energy_crystal_pro:5>,
    102400000, cosmicCrystalMaterials);
registerEnergyCrystalUpgrade("jhjz_crystal_wireless_cosmic",
    <techadditions:energy_crystal_pro:7>, <techadditions:energy_crystal_pro:8>,
    102400000, cosmicCrystalMaterials);

// 龙辉晶体：与龙研聚合使用相同的材料和单件基础总耗能。
registerEnergyCrystalUpgrade("jhjz_radiance_draconic",
    <contenttweaker:xhsj1>, <contenttweaker:xhsj7>, 512000, [
        <draconicevolution:dragon_heart>,
        <draconicevolution:wyvern_core>,
        <draconicevolution:draconic_core> * 2,
        <draconicevolution:draconium_ingot> * 4
    ], <draconicevolution:crafting_injector:1>);

registerEnergyCrystalUpgrade("jhjz_radiance_awakened",
    <contenttweaker:xhsj7>, <contenttweaker:xhsj8>, 5120000, [
        <contenttweaker:xhsj1> * 2,
        <draconicevolution:awakened_core> * 2,
        <contenttweaker:item182> * 4
    ], <draconicevolution:crafting_injector:2>);

registerEnergyCrystalUpgrade("jhjz_radiance_chaotic",
    <contenttweaker:xhsj8>, <contenttweaker:xhsj9>, 51200000, [
        <conarm:polishing_kit>.withTag({Material: "chaotic_metal"}) * 4,
        <draconicevolution:chaotic_core> * 2,
        <draconicevolution:chaos_shard>,
        <tconevo:metal:10>
    ], <draconicevolution:crafting_injector:3>);
