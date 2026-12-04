// 《科技之境 - VerX》粉碎机（lx_fsj）
// [平衡调整] 并行上限由 4097 下调至 512，统一接入全服公共并行升级库（高阶并行移交 粉碎机 MKII）

import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import crafttweaker.item.IItemStack;

recipes.remove(<modularmachinery:lx_fsj_factory_controller>);
recipes.addShaped("verx_r_33_1", <modularmachinery:lx_fsj_factory_controller> * 1, [
    [<modularmachinery:lx_fsj_controller>, <contenttweaker:meng_kp1>, null],
    [null, null, null],
    [null, null, null]
]);

val MACHINE = "lx_fsj";
var counter = 0;

MachineModifier.setMaxThreads(MACHINE, 10);
MachineModifier.setMaxParallelism(MACHINE, 512);

// 接入全服公共并行升级体系（基础 1，封顶 512，支持 +4/+16/+64/+256/+512 自由混搭）
verxParallel.setupAllTiers(MACHINE, "vxp_lx_fsj", "FSJparallelUpgrades", 512, 1, 512, "粉碎机");

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [
        "§5§l粉碎机",
        ctrl.isWorking ? "§7工作状态: §b工作中" : "§7工作状态: §c空闲中",
        "§7并发线程: §b10 线程 §8| §7并行上限: §e512"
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
RecipeBuilder.newBuilder("lx_fsj" + counter, MACHINE, 20)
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
RecipeBuilder.newBuilder("lx_fsj" + counter, MACHINE, 20)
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
RecipeBuilder.newBuilder("lx_fsj_rare_earth", MACHINE, 20)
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
    RecipeBuilder.newBuilder("lx_fsj_crystal_" + id, "lx_fsj", 20)
        .addEnergyPerTickInput(1500)
        .addInput(crystalBlock)
        .addOutput(shard * 1)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            verxParallel.sync(event.controller, event.activeRecipe, "lx_fsj");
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
