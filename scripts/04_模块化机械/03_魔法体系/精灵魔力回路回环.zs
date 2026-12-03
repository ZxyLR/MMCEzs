#loader crafttweaker reloadable
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MMEvents;
import novaeng.hypernet.HyperNetHelper;
import mods.emcadapter.RecipeAdapter;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.MultiblockModifierBuilder;
import mods.modularmachinery.BlockArrayBuilder;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.RecipeStartEvent;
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

val MACHINE = "mlhlhh";          // 机器ID
var counter = 0;

MachineModifier.setMaxThreads("mlhlhh", 25);

// ============================================================================


// 接入 HyperNet 网络：注册节点类型 + 加入支持白名单 + 自动挂载 GUI 面板
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

// 并行安装线程：只挂载下面那一条升级配方



// 并行升级配方
// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiersWithResearch("mlhlhh", "vxp_mlhlhh", "MLHLHHparallelUpgrades", 512, 1, 513, "精灵魔力回路回环", "Research_MLHLHH");

// 控制器 GUI：显示并行升级进度
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var info as string[] = [];
    info += "§7╔══════ §3精 灵 魔 力 回 路 回 环 §7══════╗";
    info += "§7═══════════════════════";
    info += "§7═══════════════════════";
    if (ctrl.isWorking) {
        info += "§7工作状态:§b工作中";
    } else {
        info += "§7工作状态:§c空闲中";
    }
    info += "§7═══════════════════════";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, event.controller, "mlhlhh"), event.controller, true);
});


// ===================== 配方定义 =====================
// 所有配方耗时 20 秒 = 400 ticks，能耗 1,000,000 FE/t
// 液态魔力换算：100mana = 1mB

// ---------- 配方1：advanced_botany:itemabresource ----------
RecipeBuilder.newBuilder("ab_recipe_1", MACHINE, 400)
    .addEnergyPerTickInput(80000)
    .addItemInput(<botania:manaresource:18>)
    .addItemInput(<botania:manaresource:5>)
    .addItemInput(<botania:storage>)
    .addFluidInput(<liquid:fluidedmana> * 25000)
    .addItemOutput(<advanced_botany:itemabresource>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "mlhlhh");
    })
    .build();

// ---------- 配方2：advanced_botany:itemabresource:2 ----------
RecipeBuilder.newBuilder("ab_recipe_2", MACHINE, 400)
    .addEnergyPerTickInput(80000)
    .addItemInput(<botania:manaresource:23>)
    .addItemInput(<minecraft:nether_star>)
    .addItemInput(<botania:manaresource:5>)
    .addFluidInput(<liquid:fluidedmana> * 5000)
    .addItemOutput(<advanced_botany:itemabresource:2>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "mlhlhh");
    })
    .build();

// ---------- 配方3：advanced_botany:itemabresource:5 ----------
RecipeBuilder.newBuilder("ab_recipe_3", MACHINE, 400)
    .addEnergyPerTickInput(80000)
    .addItemInput(<botania:manaresource:8>)
    .addItemInput(<botania:storage:4>)
    .addItemInput(<advanced_botany:itemabresource:1>)
    .addFluidInput(<liquid:fluidedmana> * 250000)
    .addItemOutput(<advanced_botany:itemabresource:5>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "mlhlhh");
    })
    .build();



// 精灵魔力回路回环控制器
recipes.remove(<modularmachinery:mlhlhh_controller>);
mods.avaritia.ExtremeCrafting.addShaped("mlhlhh_factory_controller_recipe", <modularmachinery:mlhlhh_controller> * 1, [
    // 第1行：高级魔力资源 ×9
    [<advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>],

    // 第2行：阿尔菲林钢锭 ×8 + 阿尔菲林钢块（中心）
    [<mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>,
     <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_block>, <mythicbotany:alfsteel_ingot>,
     <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>],

    // 第3行：阿尔菲林钢锭 ×4 + 命运板:1 + 阿尔菲林钢锭 ×4
    [<mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>,
     <mythicbotany:alfsteel_ingot>, <advanced_botany:blockboardfate:1>, <mythicbotany:alfsteel_ingot>,
     <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>, <mythicbotany:alfsteel_ingot>],

    // 第4行：高级魔力资源 ×9
    [<advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>],

    // 第5行：组件 ×2 + 合金4 + 合金1 + 能源1 + 合金1 + 合金4 + 组件 ×2
    [<contenttweaker:meng_zujian>, <contenttweaker:meng_zujian>, <contenttweaker:meng_jh4>,
     <contenttweaker:meng_jh1>, <contenttweaker:meng_ny1>, <contenttweaker:meng_jh1>,
     <contenttweaker:meng_jh4>, <contenttweaker:meng_zujian>, <contenttweaker:meng_zujian>],

    // 第6行：高级魔力资源 ×9
    [<advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>],

    // 第7行：齿轮 ×9
    [<contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>,
     <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>,
     <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>],

    // 第8行：齿轮 ×9
    [<contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>,
     <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>,
     <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>, <contenttweaker:meng_chilun>],

    // 第9行：高级魔力资源 ×9
    [<advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>,
     <advanced_botany:itemabresource>, <advanced_botany:itemabresource>, <advanced_botany:itemabresource>]
]);



// ===================== 精灵魔力回路回环集成控制器（升级配方）=====================
// 放在 mlhlhh 机器自己身上：普通控制器 + 控制芯片 → 集成控制器
RecipeBuilder.newBuilder("mlhlhh_upgrade_factory", "mlhlhh", 20)
    .addItemInput(<modularmachinery:mlhlhh_controller> * 1)
    .addItemInput(<contenttweaker:meng_kp1> * 1)
    .addItemOutput(<modularmachinery:mlhlhh_factory_controller> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "mlhlhh", 1);
    })
    .build();

// ===================== 通往古今的祭坛集成控制器（升级配方）=====================
// 写在精灵魔力回路回环（mlhlhh）机器里
RecipeBuilder.newBuilder("mlhlhh_upgrade_twgjdjt_factory", "mlhlhh", 20)
    .addItemInput(<modularmachinery:twgjdjt_controller> * 1)
    .addItemInput(<contenttweaker:meng_kp1> * 1)
    .addItemOutput(<modularmachinery:twgjdjt_factory_controller> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "mlhlhh", 1);
    })
    .build();


// ===================== 精灵魔力回路回环（mlhlhh）超频舱配方 =====================
// 处理时间统一 5 分钟 = 6000 ticks

// ---------- 配方1：超频舱（等级0） ----------
RecipeBuilder.newBuilder("mlhlhh_overclock_hatch_0", "mlhlhh", 6000)
    .requireResearch("Research_MLHLHH_OC0")
    .addEnergyPerTickInput(1000000)                       // 1M FE/t
    .addItemInput(<modularmachinery:blockparallelcontroller:4> * 4)
    .addItemInput(<appliedenergistics2:material:30> * 64)
    .addItemInput(<contenttweaker:pcb3> * 64)
    .addItemInput(<contenttweaker:meng_ny1> * 2)
    .addItemInput(<mekanismmultiblockmachine:laserlenses> * 1)
    .addItemInput(<environmentaltech:laser_core> * 64)
    .addItemOutput(<mmce_complement:overclock_hatch> * 1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "mlhlhh", 1);
    })
    .build();

// ---------- 配方2：超频舱（等级1） ----------
RecipeBuilder.newBuilder("mlhlhh_overclock_hatch_1", "mlhlhh", 6000)
    .requireResearch("Research_MLHLHH_OC1")
    .addEnergyPerTickInput(100000000)                     // 100M FE/t
    .addItemInput(<modularmachinery:blockparallelcontroller:4> * 6)
    .addItemInput(<contenttweaker:dlb5> * 64)
    .addItemInput(<contenttweaker:pcb4> * 64)
    .addItemInput(<contenttweaker:meng_kp1> * 1)
    .addItemInput(<mekanismmultiblockmachine:laserlenses> * 1)
    .addItemInput(<environmentaltech:laser_core> * 64)
    .addItemOutput(<mmce_complement:overclock_hatch:1> * 1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "mlhlhh", 1);
    })
    .build();

// ---------- 配方3：超频舱（等级2） ----------
RecipeBuilder.newBuilder("mlhlhh_overclock_hatch_2", "mlhlhh", 6000)
    .requireResearch("Research_MLHLHH_OC2")
    .addEnergyPerTickInput(200000000)                     // 200M FE/t
    .addItemInput(<modularmachinery:blockparallelcontroller:4> * 8)
    .addItemInput(<contenttweaker:jdb2> * 64)
    .addItemInput(<mmce_complement:overclock_hatch:1> * 1)
    .addItemInput(<contenttweaker:meng_kp1> * 1)
    .addItemInput(<mekanismmultiblockmachine:laserlenses> * 1)
    .addItemInput(<environmentaltech:laser_core> * 64)
    .addItemOutput(<mmce_complement:overclock_hatch:2> * 1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.syncWithCap(event.controller, event.activeRecipe, "mlhlhh", 1);
    })
    .build();