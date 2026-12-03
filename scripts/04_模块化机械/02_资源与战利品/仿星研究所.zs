import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MachineModifier;
import mods.astralsorcery.Altar;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.FactoryRecipeThread;

// ===================== 机器设置 =====================
// 最大并行度120，最多8个线程
MachineModifier.setMaxParallelism("FXYJS", 99);
MachineModifier.setMaxThreads("FXYJS", 8);

mods.avaritia.ExtremeCrafting.addShaped("FXYJS_boss_A", <modularmachinery:fxyjs_factory_controller> * 1, [[<appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>], [<appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>],[<appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>],[<appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <astralsorcery:blockwell>, <astralsorcery:blockwell>, <astralsorcery:blockwell>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>],[<contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <astralsorcery:blockinfusedwood:0>, <contenttweaker:meng_chilun>, <astralsorcery:blockinfusedwood:0>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>],[<appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <astralsorcery:blockinfusedwood:0>, <astralsorcery:blockinfusedwood:0>, <astralsorcery:blockinfusedwood:0>, <contenttweaker:meng_hexin>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>],[<appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>],[<appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <contenttweaker:meng_hexin>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>],[<appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>, <appliedenergistics2:quartz_block>]]);


MMEvents.onControllerGUIRender("FXYJS",function(event as ControllerGUIRenderEvent){
    val ctrl = event.controller;
    val data = ctrl.customData;
    var info as string[] = [];
    info += "§b§l========信息与你无限========";
    info += "§b§l========§eRelink§b重塑未来========";
    info += "§b§l========欢迎使用仿星研究所===";
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});

// ===================== 配方定义 =====================

// 配方1：合成陨石 (1分钟)
RecipeBuilder.newBuilder("fxyjs_sky_stone", "FXYJS", 1200)
    .addEnergyPerTickInput(350000)
    .addItemInput(<ore:dustIron>*4).setChance(1.0)
    .addItemInput(<ore:dustNickel>*4).setChance(1.0)
    .addItemInput(<ore:dustTitanium>*1).setChance(1.0)
    .addItemInput(<ore:dustPlatinum>*1).setChance(1.0)
    .addItemInput(<ore:dustMagnesium>*1).setChance(1.0)
    .addItemInput(<ore:itemSilicon>*12).setChance(1.0)
    .addItemInput(<ore:stoneBasalt>*4).setChance(1.0)
    .addItemInput(<ore:dustAluminium>*1).setChance(1.0)
    .addItemInput(<ore:dustSulfur>*1).setChance(1.0)
    // 催化剂：不消耗
    .addItemInput(<mekanismmultiblockmachine:advanced_electrolysis_core>*16)
        .setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:water>*1000)
    .addItemOutput(<appliedenergistics2:sky_stone_block>*8)
    .setMaxThreads(1)
    .build();

// 配方2：陨石块复原 (30秒)
RecipeBuilder.newBuilder("fxyjs_restore_sky_stone", "FXYJS", 600)
    .addEnergyPerTickInput(350000)
    .addItemInput(<appliedenergistics2:smooth_sky_stone_block>*16).setChance(1.0)
    .addItemOutput(<appliedenergistics2:sky_stone_block>*16)
    .setMaxThreads(1)
    .build();

// 配方3：合成玄武岩 (40秒)
RecipeBuilder.newBuilder("fxyjs_basalt", "FXYJS", 800)
    .addRecipeTooltip("§b温馨提醒:合成不消耗机械")
    .addEnergyPerTickInput(350000)
    // 催化剂物品（不消耗）
    .addItemInput(<appliedenergistics2:material:30>*12).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<ic2:resource:13>*3).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<thermalexpansion:augment:496>*3).setChance(0).setParallelizeUnaffected(true)
    // 消耗液体
    .addFluidInput(<liquid:lava>*750)
    .addFluidInput(<liquid:water>*1000)
    .addItemOutput(<chisel:basalt2:7>*3)
    .setMaxThreads(1)
    .build();

// 配方4：合成岩浆 (1分钟)
RecipeBuilder.newBuilder("fxyjs_lava", "FXYJS", 1200)
    .addRecipeTooltip("§b温馨提醒:合成不消耗机械")
    .addEnergyPerTickInput(200000)
    // 催化剂物品（不消耗）
    .addItemInput(<appliedenergistics2:material:30>*16).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<ic2:resource:13>*4).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<thermalexpansion:augment:352>*4).setChance(0).setParallelizeUnaffected(true)
    // 消耗物品
    .addItemInput(<minecraft:stone>*40).setChance(1.0)
    .addFluidOutput(<liquid:lava>*4000)
    .setMaxThreads(1)
    .build();

// 配方5：合成沙子 (8秒)
RecipeBuilder.newBuilder("fxyjs_sand", "FXYJS", 160)
    .addRecipeTooltip("§b温馨提醒:合成不消耗液体")
    .addEnergyPerTickInput(100000)
    // 催化剂液体（不消耗）
    .addFluidInput(<liquid:lava>*30000).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight>*30000).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:sand>*64)
    .setMaxThreads(1)
    .build();

// 配方6：合成冰 (18秒)
RecipeBuilder.newBuilder("fxyjs_ice", "FXYJS", 360)
    .addRecipeTooltip("§b温馨提醒:合成不消耗液体")
    .addEnergyPerTickInput(100000)
    // 催化剂液体（不消耗）
    .addFluidInput(<liquid:water>*30000).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight>*30000).setChance(0).setParallelizeUnaffected(true)
    .addItemOutput(<minecraft:ice>*18)
    .setMaxThreads(1)
    .build();