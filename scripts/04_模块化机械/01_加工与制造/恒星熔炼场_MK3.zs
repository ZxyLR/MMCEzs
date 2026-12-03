#loader crafttweaker reloadable

import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.RecipeStartEvent;

import crafttweaker.item.IIngredient;
import crafttweaker.item.IItemStack;

val MACHINE as string = "hengxMK3";

// ==================== 数值 ====================
// 固定 64 倍输入输出；并行内置 512，安装 1 次 +512，最高 5120（最多 9 次）
// 注意：ZenScript 具名 function 不捕获脚本级 val，函数体里只用字面量

// 当前并行 = 512 + 安装次数 * 512，封顶 5120
function mk3Parallel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();
    var n = (isNull(map["MK3_INSTALL"]) ? 0 : map["MK3_INSTALL"]) as int;
    var p = 512 + n * 512;
    if (p > 5120) {
        p = 5120;
    }
    return p;
}

// 把当前并行同步到控制器里所有正在跑的配方（每 tick 一次，重进世界后也能恢复）
function mk3SyncParallel(ctrl as IMachineController) as void {
    val p = mk3Parallel(ctrl);
    for thread in ctrl.recipeThreadList {
        val recipe = thread.activeRecipe;
        if (!isNull(recipe)) {
            verxParallel.syncRecipeLimit(recipe, p);
        }
    }
}

// 安装成功一次：安装次数 +1（封顶 9）
function mk3Install(ctrl as IMachineController) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    var n = (isNull(map["MK3_INSTALL"]) ? 0 : map["MK3_INSTALL"]) as int;
    if (n < 9) {
        map["MK3_INSTALL"] = n + 1;
        ctrl.customData = data;
        // 安装当 tick 立刻把新并行同步给正在跑的配方（不必等 postTick 的 1 秒节流）
        mk3SyncParallel(ctrl);
    }
}

// ==================== 工厂线程 / 并行 ====================
MachineModifier.setMaxThreads(MACHINE, 4);
MachineModifier.setInternalParallelism(MACHINE, 512);
MachineModifier.setMaxParallelism(MACHINE, 5120);

MachineModifier.addCoreThread(MACHINE,
    FactoryRecipeThread.createCoreThread("§d并行安装").addRecipe("hxrlcmk3_parallel_upgrade"));

// ==================== 并行安装 ====================
RecipeBuilder.newBuilder("hxrlcmk3_parallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val map = event.controller.customData.asMap();
        var n = (isNull(map["MK3_INSTALL"]) ? 0 : map["MK3_INSTALL"]) as int;
        if (n >= 9) {
            event.setFailed("§c并行安装已达上限（5120）！");
        }
    })
    .addFinishHandler(function(event as RecipeFinishEvent) {
        mk3Install(event.controller);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        mk3Install(event.controller);
    })
    .setThreadName("§d并行安装")
    .addRecipeTooltip("§b➡️并行安装")
    .addRecipeTooltip("§7消耗 1 个 512 并行控制器，永久 +512 并行")
    .addRecipeTooltip("§7初始并行 512，最高 5120（最多安装 9 次）")
    .addRecipeTooltip("§7只有集成控制器才可以使用")
    .build();

// ==================== 加工配方（固定 64×） ====================
function mk3Recipe(id as string, input as IIngredient, output as IIngredient, thread as string) {
    RecipeBuilder.newBuilder(id, "hengxMK3", 100)
        .addEnergyPerTickInput(16384)
        .addItemInput(input * 64)
        .addItemOutput(output * 64)
        .setThreadName(thread)
        .addRecipeTooltip("§b➡️恒星熔炼厂 MK3")
        .addRecipeTooltip("§7⇛ 所属线程：" + thread)
        .addRecipeTooltip("§7⇛ 输入/输出：§a64×")
        .addRecipeTooltip("§7⇛ 并行：基础 512，最高 5120")
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncRecipeLimit(event.activeRecipe, mk3Parallel(event.controller));
    })
    .build();
}

// ==================== 熔炉适配（约 700 条，固定 64×） ====================
RecipeAdapterBuilder.create(MACHINE, "minecraft:furnace")
    .addModifier(RecipeModifierBuilder.create("modularmachinery:item", "output", 64, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:item", "input", 64, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.02, 1, false).build())
    .addModifier(RecipeModifierBuilder.create("modularmachinery:energy", "input", 12000, 1, false).build())
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncRecipeLimit(event.activeRecipe, mk3Parallel(event.controller));
    })
    .build();

// 每 tick 把当前并行同步给正在跑的所有配方（安装后立刻生效，重进世界也会恢复）
MMEvents.onMachinePostTick(MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote) {
        return;
    }
    // [性能补丁 2026-11] 并行值只在玩家装并行控制器时变化，原来每 tick 都读一次 customData
    //   深转 + 遍历全部线程重写 maxParallelism（空转机器也在跑）。改成 1 秒同步一次：
    //   重进世界后 1 秒内恢复；安装成功时由 mk3Install 立即同步，玩家无感。
    if (ctrl.ticksExisted % 20 != 0) {
        return;
    }
    mk3SyncParallel(ctrl);
});

// ==================== GUI ====================
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var n = (isNull(map["MK3_INSTALL"]) ? 0 : map["MK3_INSTALL"]) as int;
    var p = 512 + n * 512;
    if (p > 5120) {
        p = 5120;
    }
    var GuiInfo as string[] = [
        "§l§b恒星熔炼厂 MK3",
        "§7⇛ 并行安装：§a" + n + "§7/9",
        "§7⇛ 当前并行：§a" + p + " §7/ 5120"
    ];
    if (ctrl.isWorking) {
        GuiInfo += "§7工作状态: §b工作中";
    } else {
        GuiInfo += "§7工作状态: §c空闲中";
    }
    event.extraInfo = verxLib.appendDiagAndTorchHud(GuiInfo, event.controller, true);
});

