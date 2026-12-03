#loader crafttweaker reloadable
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.Sync;
import crafttweaker.world.IBlockPos;
import crafttweaker.world.IWorld;
import crafttweaker.item.IItemStack;
import crafttweaker.data.IData;
import crafttweaker.item.IIngredient;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.item.WeightedItemStack;
import mod.mekanism.gas.IGasStack;
import mods.astralsorcery.Altar;
import crafttweaker.item.IWeightedIngredient;
// ==================== 轨道升级机制（本次新增） ====================
// 加速器允许加装最多 22 节元始轨道（contenttweaker:ysgd）。
// 每装 1 节 → 控制器自身计数器 YSJSQ_TRACKS +1（上限 22，装不下时配方被拒绝）。
// 撞击产出粒数 = 2 + floor(节数 * 10 / 22)，封顶 12：
//   0 节  → 2 粒        1 节  → 2 粒        3 节  → 3 粒
//   5 节  → 4 粒        7 节  → 5 粒        9 节  → 6 粒
//   12 节 → 7 粒        14 节 → 8 粒        16 节 → 9 粒
//   18 节 → 10 粒       20 节 → 11 粒       22 节 → 12 粒（满轨）

// ==================== 轨道并行（2026-10-30 新增） ====================
// 并行数随元始轨道节数提升，三档：
//   0 ~ 8 节   → 并行 1（基础）
//   9 ~ 21 节  → 并行 2
//   22 节满轨  → 并行 5
// 实现方式：主配方 preCheck 每次开跑前写 event.activeRecipe.maxParallelism。
// 必须写在 preCheck 里 —— tryRestartRecipe() 每次重启都会把 maxParallelism
// 重置成 factory.getAvailableParallelism()，只在注册时设一次会被冲掉。
// 注意：并行是整条配方等比放大，输入（元始珍珠/源质）与产出（晶粒/RF）都会 ×并行数。

val MACHINE_ACCEL = "lx_ysjsq";              //元始加速器

val TRACK_ITEM    = <contenttweaker:ysgd>;   //元始轨道（自制物品）
val TRACK_MAX     = 22;                      //轨道节数上限
val TRACK_KEY     = "YSJSQ_TRACKS";          //持久化计数键

//==================元始加速器==================

MachineModifier.setMaxThreads(MACHINE_ACCEL, 0);
MachineModifier.setInternalParallelism(MACHINE_ACCEL, 16);
MachineModifier.addCoreThread(MACHINE_ACCEL, FactoryRecipeThread.createCoreThread("§5珍珠加速"));
MachineModifier.addCoreThread(MACHINE_ACCEL, FactoryRecipeThread.createCoreThread("§5轨道安装").addRecipe("ysjsq_track_install"));

//==================元始轨道安装==================
// 消耗 1 个元始轨道 → 计数器 +1，上限 22 节。
RecipeBuilder.newBuilder("ysjsq_track_install", MACHINE_ACCEL, 100)
    .setParallelized(false)
    .addEnergyPerTickInput(2048)
    .addItemInput(TRACK_ITEM)
    .setIgnoreOutputCheck(true)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val map = event.controller.customData.asMap();
        var current = (isNull(map["YSJSQ_TRACKS"]) ? 0 : map["YSJSQ_TRACKS"]) as int;
        if (current >= 22) {
            event.setFailed("§c已加装 22 节元始轨道，无法继续安装！");
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
        val data = event.controller.customData;
        val map = data.asMap();
        var current = (isNull(map["YSJSQ_TRACKS"]) ? 0 : map["YSJSQ_TRACKS"]) as int;
        map["YSJSQ_TRACKS"] = current + 1;
        event.controller.customData = data;
    })
    .addRecipeTooltip("§7每节轨道提升撞击产能，最多 §e22 §7节")
    .setThreadName("§5轨道安装")
    .build();

//==================加速器控制器 GUI 显示==================
// 控制器界面叠加显示当前轨道节数与对应产能（event.extraInfo 整体赋值，非累加）。
MMEvents.onControllerGUIRender(MACHINE_ACCEL, function(event as ControllerGUIRenderEvent) {
    val map = event.controller.customData.asMap();
    var tracks = (isNull(map["YSJSQ_TRACKS"]) ? 0 : map["YSJSQ_TRACKS"]) as int;
    var grains = 2 + (tracks * 10) / 22;
    if (grains > 12) {
        grains = 12;
    }
    var info as string[] = [];
    info += "§9========== §5元始加速器 §9==========";
    info += "§e元始轨道: §b" + tracks + "§r / 22";
    info += "§e撞击产出: §b" + grains + " §r粒元始晶粒";
    var par = 1;
    if (tracks >= 22) {
        par = 5;
    } else if (tracks >= 9) {
        par = 2;
    }
    info += "§e当前并行: §b" + par;
    if (event.controller.isWorking) {
        info += "§e工作状态: §b工作中";
    } else {
        info += "§e工作状态: §c空闲中";
    }
    info += "§9==============================";
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

// ---- 主配方：元始珍珠本体(meta 0) → 元始晶粒 ----
RecipeBuilder.newBuilder("ysjsq_core", MACHINE_ACCEL, 12000)
    .addEnergyPerTickInput(10240)
	 .addAspcetInput(250, "perditio")
 .addAspcetInput(250, "ordo")
 .addAspcetInput(250, "aqua")
 .addAspcetInput(250, "ignis")
 .addAspcetInput(250, "terra")
 .addAspcetInput(250, "aer")
    .addItemInput(<contenttweaker:item159>)
    .addItemOutput(<thaumicwonders:primordial_grain>)
    .addItemModifier(function(ctrl as IMachineController, original as IItemStack) as IItemStack {
        val map = ctrl.customData.asMap();
        var tracks = (isNull(map["YSJSQ_TRACKS"]) ? 0 : map["YSJSQ_TRACKS"]) as int;
        if (tracks > 22) {
            tracks = 22;
        }
        var grains = 2 + (tracks * 10) / 22;
        if (grains > 12) {
            grains = 12;
        }
        // 注意：必须用 withAmount 而不是 amount。
        // amount(int) 在 IIngredient 和 IItemStack 里各有一份（返回类型协变），
        // ZenScript 无法消歧 -> "2 methods available but none matches"。
        // MCItemStack.amount(int) 内部就是 return withAmount(arg)，二者等价。
        return original.withAmount(grains);
    })
    // 每次开始撞击前，按当前轨道节数重设并行
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val map = event.controller.customData.asMap();
        var tracks = (isNull(map["YSJSQ_TRACKS"]) ? 0 : map["YSJSQ_TRACKS"]) as int;
        if (tracks > 22) {
            tracks = 22;
        }
        if (tracks < 0) {
            tracks = 0;
        }
        // 并行随轨道节数提升：0~8 节 = 1，9~21 节 = 2，满轨 22 节 = 5
        var par = 1;
        if (tracks >= 22) {
            par = 5;
        } else if (tracks >= 9) {
            par = 2;
        }
        verxParallel.syncRecipeLimit(event.activeRecipe, par);
    })
    .addRecipeTooltip("§7将元始珍珠加速至极限速度后撞击终端")
    .addRecipeTooltip("§7产出粒数随§e元始轨道§7节数逐级提升")
    .setThreadName("§5珍珠加速")
    .build();
