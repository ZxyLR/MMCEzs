import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;

// ===================== 移除堆叠升级默认合成 =====================
recipes.remove(<mekanismmultiblockmachine:threadupgrade>);

val MACHINE = "MKMEK";

MachineModifier.setMaxParallelism(MACHINE, 513);

// ===================== 并行同步函数 =====================
function syncMkmekParallel(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    val MKMEK_BASE         = 1;
    val MKMEK_PER_UPGRADE  = 512;
    val MKMEK_MAX_UPGRADES = 1;
    val MKMEK_MAX_PARALLEL = MKMEK_BASE + MKMEK_PER_UPGRADE * MKMEK_MAX_UPGRADES;

    val data = ctrl.customData;
    val map = data.asMap();
    var upgrades = (isNull(map["MKMEKparallelUpgrades"]) ? 0 : map["MKMEKparallelUpgrades"]) as int;
    var newParallel = MKMEK_BASE + upgrades * MKMEK_PER_UPGRADE;
    if (newParallel > MKMEK_MAX_PARALLEL) {
        newParallel = MKMEK_MAX_PARALLEL;
    }
    verxParallel.syncCustom(ctrl, recipe, newParallel);
}

// ===================== 并行升级配方 =====================
RecipeBuilder.newBuilder("mkmek_parallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val MKMEK_MAX_UPGRADES = 1;
        val ctrl = event.controller;
        val map = ctrl.customData.asMap();
        var current = (isNull(map["MKMEKparallelUpgrades"]) ? 0 : map["MKMEKparallelUpgrades"]) as int;
        if (current >= MKMEK_MAX_UPGRADES) {
            event.setFailed("§c已达并行升级上限！无法继续升级。");
        }
    })
    .addFinishHandler(function(event as RecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["MKMEKparallelUpgrades"]) ? 0 : map["MKMEKparallelUpgrades"]) as int;
        map["MKMEKparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["MKMEKparallelUpgrades"]) ? 0 : map["MKMEKparallelUpgrades"]) as int;
        map["MKMEKparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗终极并行控制器，为模块化数字组装机增加 512 并行（上限 513）")
    .build();

// ===================== 控制器 HUD =====================
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var upgrades = (isNull(map["MKMEKparallelUpgrades"]) ? 0 : map["MKMEKparallelUpgrades"]) as int;
    var maxPar = 1 + upgrades * 512;
    if (maxPar > 513) {
        maxPar = 513;
    }
    var info as string[] = [];
    info += "§8========== 模块化数字组装机 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态: §b工作中";
    } else {
        info += "§9工作状态: §c空闲中";
    }
    info += "§e并行升级数量: §a" + upgrades + "§r / 1";
    info += "§e当前最大并行数: §b" + maxPar + "§r / 513";
    info += "§8======================================";
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, ctrl, false);
});

// ===================== 配方 1：轨道精炼增产模块 =====================
RecipeBuilder.newBuilder("mkmek_gdkc_yield_module", MACHINE, 80)
    .addEnergyPerTickInput(2560000)
    .addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
    .addInputs([
        <contenttweaker:casing4> * 4,
        <contenttweaker:dlb4> * 12,
        <contenttweaker:energy_core> * 6,
        <contenttweaker:pcb3> * 4,
        <mekanism:cosmicalloy> * 8,
        <contenttweaker:meng_hexin> * 4
    ])
    .addOutput(<contenttweaker:gdkc_yield_module>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMkmekParallel(event.controller, event.activeRecipe);
    })
    .addRecipeTooltip("§b轨道精炼增产模块：§f放入环形轨道矿处站升级总线，产出 +50%（6倍→9倍）、能耗 +50%")
    .build();

// ===================== 配方 2：轨道气相循环模块 =====================
RecipeBuilder.newBuilder("mkmek_gdkc_gas_module", MACHINE, 80)
    .addEnergyPerTickInput(2560000)
    .addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
    .addInputs([
        <contenttweaker:casing4> * 4,
        <contenttweaker:dlb4> * 12,
        <contenttweaker:pcb3> * 4,
        <mekanism:cosmicalloy> * 8,
        <modularmachinery:blockmegasinputbus> * 3,
        <mekanism:fluoriteclump> * 64
    ])
    .addOutput(<contenttweaker:gdkc_gas_module>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMkmekParallel(event.controller, event.activeRecipe);
    })
    .addRecipeTooltip("§a轨道气相循环模块：§f放入环形轨道矿处站升级总线，氢氟酸消耗减少 90%（100→10 mB）")
    .build();

// ===================== 配方 3：堆叠升级 =====================
RecipeBuilder.newBuilder("mkmek_thread_upgrade", MACHINE, 200)
    .addEnergyPerTickInput(2560000)
    .addInputs([
        <mekanism:cosmicmatter> * 4,
        <ic2:misc_resource:3> * 4,
        <mekanism:machineblock4:10>,
        <contenttweaker:wxdlb3>
    ])
    .addOutput(<mekanismmultiblockmachine:threadupgrade>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        syncMkmekParallel(event.controller, event.activeRecipe);
    })
    .addRecipeTooltip("§b堆叠升级：§f用于提升通用机械多方块机器加工堆叠上限")
    .build();
