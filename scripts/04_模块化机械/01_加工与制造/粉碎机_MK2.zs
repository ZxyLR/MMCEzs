#priority -100

import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import crafttweaker.item.IItemStack;

val MACHINE = "lx_fsj_mk2";
var counter = 0;

MachineModifier.setInternalParallelism(MACHINE, 1024);
MachineModifier.setMaxParallelism(MACHINE, 8192);
MachineModifier.setMaxThreads(MACHINE, 24);

// 接入全服公共并行升级体系（支持退回开关）
verxParallel.setupAllTiers(MACHINE, "vxp_lx_fsj_mk2", "LXFSJMK2parallelUpgrades", 512, 1024, 8192, "粉碎机MKII");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [
        "§5§l粉碎机 MKII",
        ctrl.isWorking ? "§7工作状态: §a粉碎中" : "§7工作状态: §c空闲中",
        "§7并发线程: §b24 自由线程 §8| §7并行范围: §e1024–8192",
        verxLib.overclockHudLine(ctrl)
    ];
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, ctrl, MACHINE), ctrl, true);
});

RecipeAdapter.create(MACHINE, "immersiveengineering:crusher")
    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.6, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 10, 1, false).build())
    .addRecipeTooltip("§b➡️粉碎")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, MACHINE);
    })
    .setMaxThreads(1)
    .build();

// 碱
RecipeBuilder.newBuilder("lx_fsj_mk2_" + counter, MACHINE, 20)
    .addEnergyPerTickInput(1000)
    .addInputs([<minecraft:stonebrick>])
    .addOutput(<sakura:materials:35>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, MACHINE);
    })
    .setMaxThreads(1)
    .build();
counter += 1;

// 氟石
RecipeBuilder.newBuilder("lx_fsj_mk2_" + counter, MACHINE, 20)
    .addEnergyPerTickInput(1000)
    .addInput(<minecraft:stone:3>)
    .addOutput(<mekanism:otherdust:7>).setChance(0.9)
    .addOutput(<nuclearcraft:gem_dust:9>).setChance(0.7)
    .addOutput(<nuclearcraft:dust:10>).setChance(0.4)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, MACHINE);
    })
    .setMaxThreads(1)
    .build();
counter += 1;

// 稀土（奥术石粉碎 · 方案 B）
RecipeBuilder.newBuilder("lx_fsj_rare_earth_mk2", MACHINE, 20)
    .addEnergyPerTickInput(2000)
    .addInput(<thaumcraft:stone_arcane>)
    .addOutput(<thaumcraft:nugget:10>)
    .addOutput(<thaumcraft:nugget:10>).setChance(0.4)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, MACHINE);
    })
    .setMaxThreads(1)
    .build();

// 七种神秘时代元素结晶 → 对应魔力水晶碎片
function addFsjCrystalCrush(id as string, crystalBlock as IItemStack, shard as IItemStack) as void {
    RecipeBuilder.newBuilder("lx_fsj_crystal__mk2" + id, "lx_fsj_mk2", 20)
        .addEnergyPerTickInput(1500)
        .addInput(crystalBlock)
        .addOutput(shard * 1)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            verxParallel.sync(event.controller, event.activeRecipe, "lx_fsj_mk2");
        })
        .setMaxThreads(1)
        .build();
}
addFsjCrystalCrush("aer",      <thaumcraft:crystal_aer>,      <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "aer"}]}));
addFsjCrystalCrush("ignis",    <thaumcraft:crystal_ignis>,    <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "ignis"}]}));
addFsjCrystalCrush("aqua",     <thaumcraft:crystal_aqua>,     <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "aqua"}]}));
addFsjCrystalCrush("terra",    <thaumcraft:crystal_terra>,    <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "terra"}]}));
addFsjCrystalCrush("ordo",     <thaumcraft:crystal_ordo>,     <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "ordo"}]}));
addFsjCrystalCrush("perditio", <thaumcraft:crystal_perditio>, <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "perditio"}]}));
addFsjCrystalCrush("vitium",   <thaumcraft:crystal_vitium>,   <thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "vitium"}]}));
