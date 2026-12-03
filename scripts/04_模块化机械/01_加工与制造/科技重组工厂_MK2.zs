#priority -100

import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeBuilder;

val MACHINE = "kjczgc_mk2";

MachineModifier.setInternalParallelism(MACHINE, 2048);
MachineModifier.setMaxParallelism(MACHINE, 16384);
MachineModifier.setMaxThreads(MACHINE, 24);

// [已迁移] 科技重组工厂 MKII 集成控制器配方已迁至 高新科研场.zs（Research_GXKY + 40.0 算力）

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [];
    info += "§b§l科技重组工厂 MKII";
    info += ctrl.isWorking ? "§7工作状态: §a工作中" : "§7工作状态: §c空闲中";
    info += "§7并行: §b2048–16384";
    info += verxLib.overclockHudLine(ctrl);
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, ctrl, true);
});

// 木炭 → 煤炭
RecipeBuilder.newBuilder("kjczgc2_1", MACHINE, 40)
    .addEnergyPerTickInput(1600)
    .addItemInput(<minecraft:coal:1>)
    .addItemOutput(<minecraft:coal>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 锡锭 → 银锭（ic2:ingot:4）
RecipeBuilder.newBuilder("kjczgc2_3", MACHINE, 40)
    .addEnergyPerTickInput(1400)
    .addItemInput(<ore:ingotTin>)
    .addItemOutput(<ic2:ingot:4>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 煤炭 → 工业钻石（ic2:crafting:19）
RecipeBuilder.newBuilder("kjczgc2_4", MACHINE, 40)
    .addEnergyPerTickInput(2800)
    .addItemInput(<minecraft:coal>)
    .addItemOutput(<ic2:crafting:19>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 工业钻石 → 钻石
RecipeBuilder.newBuilder("kjczgc2_6", MACHINE, 40)
    .addEnergyPerTickInput(3200)
    .addItemInput(<ic2:crafting:19>)
    .addItemOutput(<minecraft:diamond>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 萤石 → 大阳光化合物（super_solar_panels:crafting:1）
RecipeBuilder.newBuilder("kjczgc2_9", MACHINE, 40)
    .addEnergyPerTickInput(18000)
    .addItemInput(<minecraft:glowstone>)
    .addItemOutput(<super_solar_panels:crafting:1>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 萤石粉 → 小阳光化合物（super_solar_panels:crafting:2）
RecipeBuilder.newBuilder("kjczgc2_10", MACHINE, 40)
    .addEnergyPerTickInput(3200)
    .addItemInput(<minecraft:glowstone_dust>)
    .addItemOutput(<super_solar_panels:crafting:2>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 铁锭 → 铱碎片（ic2:misc_resource:1）
RecipeBuilder.newBuilder("kjczgc2_12", MACHINE, 40)
    .addEnergyPerTickInput(7200)
    .addItemInput(<minecraft:iron_ingot>)
    .addItemOutput(<ic2:misc_resource:1>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 铱碎片 → 光子（super_solar_panels:crafting:52）
RecipeBuilder.newBuilder("kjczgc2_13", MACHINE, 40)
    .addEnergyPerTickInput(30000)
    .addItemInput(<ic2:misc_resource:1>)
    .addItemOutput(<super_solar_panels:crafting:52>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 金锭 → 铂粉（thermalfoundation:material:134）
RecipeBuilder.newBuilder("kjczgc2_5", MACHINE, 40)
    .addEnergyPerTickInput(16000)
    .addItemInput(<minecraft:gold_ingot>)
    .addItemOutput(<thermalfoundation:material:134>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 铜锭 → 镍粉（thermalfoundation:material:133）
RecipeBuilder.newBuilder("kjczgc2_15", MACHINE, 40)
    .addEnergyPerTickInput(1200)
    .addItemInput(<ore:ingotCopper>)
    .addItemOutput(<thermalfoundation:material:133>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 下界石英 → 氟石簇（mekanism:fluoriteclump）
RecipeBuilder.newBuilder("kjczgc2_16", MACHINE, 40)
    .addEnergyPerTickInput(1200)
    .addItemInput(<minecraft:quartz>)
    .addItemOutput(<mekanism:fluoriteclump>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 沙子 → 沙砾
RecipeBuilder.newBuilder("kjczgc2_8", MACHINE, 40)
    .addEnergyPerTickInput(1200)
    .addItemInput(<minecraft:sand>)
    .addItemOutput(<minecraft:gravel>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 下界岩 → 火药 ×2
RecipeBuilder.newBuilder("kjczgc2_11", MACHINE, 40)
    .addEnergyPerTickInput(3200)
    .addItemInput(<minecraft:netherrack>)
    .addItemOutput(<minecraft:gunpowder> * 2)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 泥土 → 黏土
RecipeBuilder.newBuilder("kjczgc2_14", MACHINE, 40)
    .addEnergyPerTickInput(1200)
    .addItemInput(<minecraft:dirt>)
    .addItemOutput(<minecraft:clay>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
// 凋灵骷髅头颅 → 下界之星
RecipeBuilder.newBuilder("kjczgc2_2", MACHINE, 40)
    .addEnergyPerTickInput(1120000)
    .addItemInput(<minecraft:skull:1>)
    .addItemOutput(<minecraft:nether_star>)
    .setMaxThreads(1)
    .addRecipeTooltip("§7⇛ §b自由并发线程（单配方限 1 线程）")
    .build();
