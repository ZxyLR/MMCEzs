#loader crafttweaker reloadable

import crafttweaker.item.IIngredient;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeTickEvent;

//================== 温度系统配置（行星级） ==================
zenClass PlanetaryForgeConfig {
    static machineName as string = "dxhjl";
    static meltingThreadName as string = "§c§l合金冶炼";    // 冶炼线程：只读取炉温调速
    static heatingThreadName as string = "§6§l炉温升温";    // 升温线程：唯一能改变炉温的线程
    static heatingRecipeName as string = "dxhjl_heating";
    static temperatureKey as string = "temperature";
    static baseTickKey as string = "baseTotalTick";
    static minWorkTemp as int = 1000000;         // 最低工作温度：100万°C
    static maximumTemp as int = 100000000;       // 温度上限：1亿°C（达到后升温线程锁定）
    static maxSpeedMultiplier as double = 8.0;   // 满温速度倍率
    static coldFactor as int = 100;              // 低温时总时长倍数（速度仅 1%，极慢）
    static recipeTickTime as int = 20;           // 冶炼配方基础时长
    static energyPerTick as int = 20480;         // 冶炼配方每 tick 能量
    static heatPerMb as int = 1;                 // 每 mB 烈焰之炽焱提升的温度
    static pyrotheumPerCycle as int = 100000;   // 每个升温周期消耗的烈焰之炽焱（mB）= 100 桶
    static heatingTickTime as int = 20;          // 升温配方周期（tick）
}

//================== 炉温读写辅助函数（只升不减，永久保存在 customData） ==================
function getForgeTemperature(controller as IMachineController) as int {
    val map = controller.customData.asMap();
    return isNull(map[PlanetaryForgeConfig.temperatureKey])
        ? 0
        : map[PlanetaryForgeConfig.temperatureKey].asInt();
}

function setForgeTemperature(controller as IMachineController, temperature as int) as void {
    var newTemperature = temperature;
    if (newTemperature < 0) {
        newTemperature = 0;
    } else if (newTemperature > PlanetaryForgeConfig.maximumTemp) {
        newTemperature = PlanetaryForgeConfig.maximumTemp;
    }
    val data = controller.customData;
    val map = data.asMap();
    map[PlanetaryForgeConfig.temperatureKey] = newTemperature;
    controller.customData = data;
}

// 升温线程专用：每个升温周期注入一次炉温（消耗量 × 每 mB 温升）
function addForgeHeat(controller as IMachineController) as void {
    if (controller.world.remote) {
        return;
    }
    val gained = PlanetaryForgeConfig.pyrotheumPerCycle * PlanetaryForgeConfig.heatPerMb;
    val data = controller.customData;
    val map = data.asMap();
    val temperatureData = map[PlanetaryForgeConfig.temperatureKey];
    val temperature = isNull(temperatureData) ? 0 : temperatureData.asInt();
    var t = temperature + gained;
    if (t < 0) {
        t = 0;
    } else if (t > PlanetaryForgeConfig.maximumTemp) {
        t = PlanetaryForgeConfig.maximumTemp;
    }
    if (isNull(temperatureData) || t != temperature) {
        map[PlanetaryForgeConfig.temperatureKey] = t;
        controller.customData = data;
    }
}

// 升温线程锁定判定：达到 1 亿度后不再消耗烈焰之炽焱
function checkForgeHeating(event as RecipeCheckEvent) as void {
    if (getForgeTemperature(event.controller) >= PlanetaryForgeConfig.maximumTemp) {
        event.setFailed("§c炉温已达 " + PlanetaryForgeConfig.maximumTemp + "°C 上限，升温线程已锁定");
    }
}

// 根据炉温计算速度倍率：低温 1%（极慢），达标后 1x 线性提升到满温 8x
function getForgeSpeedMultiplier(temperature as int) as double {
    if (temperature < PlanetaryForgeConfig.minWorkTemp) {
        return 0.01d;
    }
    val progress = ((temperature - PlanetaryForgeConfig.minWorkTemp) as double)
        / ((PlanetaryForgeConfig.maximumTemp - PlanetaryForgeConfig.minWorkTemp) as double);
    return 1.0d + progress * (PlanetaryForgeConfig.maxSpeedMultiplier - 1.0d);
}

//================== 冶炼配方事件核心逻辑（普通/工厂共用，只读取炉温、不改变炉温） ==================
// 配方启动：记录原始总时长作为温度缩放基准
function thermalStart(controller as IMachineController, activeRecipe as ActiveMachineRecipe) as void {
    if (controller.world.remote) {
        return;
    }
    val data = controller.customData;
    val map = data.asMap();
    val bt = max(1, activeRecipe.totalTick);
    val storedBaseTick = map[PlanetaryForgeConfig.baseTickKey];
    if (isNull(storedBaseTick) || (storedBaseTick as int) != bt) {
        map[PlanetaryForgeConfig.baseTickKey] = bt;
        controller.customData = data;
    }
}


// 配方每 tick：仅按当前炉温动态改写 totalTick（温度越高越快，低温极慢）
function thermalPreTick(controller as IMachineController, activeRecipe as ActiveMachineRecipe) as void {
    if (controller.world.remote) {
        return;
    }
    // [性能补丁 2026-11] 原来 getForgeTemperature() 读一次、下面再读一次 = 每 tick 2 次深转；
    //   这里只读一次，炉温与基础时长从同一个 map 取。
    val map = controller.customData.asMap();
    val temperatureData = map[PlanetaryForgeConfig.temperatureKey];
    val temp = isNull(temperatureData) ? 0 : temperatureData.asInt();
    val baseTickData = map[PlanetaryForgeConfig.baseTickKey];
    val currentTotalTick = activeRecipe.totalTick;
    val baseTick = isNull(baseTickData) ? currentTotalTick : baseTickData as int;
    val speed = getForgeSpeedMultiplier(temp);
    val newTotalTick = max(1, (baseTick / speed) as int);
    if (newTotalTick != currentTotalTick) {
        activeRecipe.totalTick = newTotalTick;
    }
}

// 炉温调速工厂：为冶炼 RecipePrimer 挂载速度事件（普通+工厂双挂载）
function applyThermalSystem(primer as RecipePrimer) as RecipePrimer {
    return primer
        .addStartHandler(function(event as RecipeStartEvent) {
            thermalStart(event.controller, event.activeRecipe);
        })
        .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
            thermalStart(event.controller, event.activeRecipe);
        })
        .addPreTickHandler(function(event as RecipeTickEvent) {
            thermalPreTick(event.controller, event.activeRecipe);
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            thermalPreTick(event.controller, event.factoryRecipeThread.activeRecipe);
        });
}

//================== 冶炼配方批量工厂函数 ==================
// 统一封装：基础时长、能量、恒星电容催化剂（提速50%）、炉温调速、绑定冶炼线程、单线程
function forgeRecipe(name as string, inputs as IIngredient[], output as IIngredient) as void {
    var primer = RecipeBuilder.newBuilder(name, PlanetaryForgeConfig.machineName, PlanetaryForgeConfig.recipeTickTime)
        .addEnergyPerTickInput(PlanetaryForgeConfig.energyPerTick)
        .addCatalystInput(
    <enderio:item_capacitor_stellar>,
    ["放置恒星电容使机器工作速度提升50%"],
    [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.50, 1, false).build()]
).setChance(0).setParallelizeUnaffected(true);

    for input in inputs {
        primer = primer.addItemInput(input);
    }

    applyThermalSystem(primer)
        .addItemOutput(output)
        .setThreadName(PlanetaryForgeConfig.meltingThreadName)
        .setMaxThreads(1)
        .build();
}

//================== 双核心线程：升温线程（唯一改变炉温）+ 冶炼线程 ==================
val forgeHeatingThread = FactoryRecipeThread.createCoreThread(PlanetaryForgeConfig.heatingThreadName)
    .addRecipe(PlanetaryForgeConfig.heatingRecipeName);
val forgeMeltingThread = FactoryRecipeThread.createCoreThread(PlanetaryForgeConfig.meltingThreadName);

MachineModifier.setMaxThreads(PlanetaryForgeConfig.machineName, 0);
MachineModifier.addCoreThread(PlanetaryForgeConfig.machineName, forgeHeatingThread);
MachineModifier.addCoreThread(PlanetaryForgeConfig.machineName, forgeMeltingThread);


//================== GUI 显示 ==================
MMEvents.onControllerGUIRender(PlanetaryForgeConfig.machineName, function(event as ControllerGUIRenderEvent) {
    val controller = event.controller;
    val temp = getForgeTemperature(controller);
    val locked = temp >= PlanetaryForgeConfig.maximumTemp;

    var info as string[] = [];
    info += "§6╔═══════ 行 星 合 金 锻 炉 ═══════╗";
    info += "§9════════════════════════";

    var tempColor = "§a";
    if (temp < PlanetaryForgeConfig.minWorkTemp) {
        tempColor = "§c";
    } else if (temp >= PlanetaryForgeConfig.maximumTemp * 0.8) {
        tempColor = "§6";
    }
    info += "§9炉温: " + tempColor + temp + "§f / " + PlanetaryForgeConfig.maximumTemp + " °C";

    val filled = (((temp as double) / (PlanetaryForgeConfig.maximumTemp as double)) * 20) as int;
    var tempBar = "";
    for i in 0 .. 20 {
        if (i < filled) {
            tempBar += "§c█";
        } else {
            tempBar += "§7█";
        }
    }
    info += tempBar;

    if (temp >= PlanetaryForgeConfig.minWorkTemp) {
        info += "§9冶炼速度: §e" + getForgeSpeedMultiplier(temp) + "x";
    } else {
        info += "§9冶炼速度: §c炉温不足（极慢 1%） " + temp + "/" + PlanetaryForgeConfig.minWorkTemp + "°C";
    }

    if (locked) {
        info += "§6升温线程: §c已锁定（炉温已满，停止消耗）";
    }

    info += "§9════════════════════════";

    if (controller.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    info += "§9════════════════════════";
    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
});

//================== 升温配方（绑定升温线程，唯一升温途径，满温自动锁定） ==================
RecipeBuilder.newBuilder(
    PlanetaryForgeConfig.heatingRecipeName,
    PlanetaryForgeConfig.machineName,
    PlanetaryForgeConfig.heatingTickTime,
    100,
    false
)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        checkForgeHeating(event);
    })
    .addFluidInput(<liquid:pyrotheum> * PlanetaryForgeConfig.pyrotheumPerCycle)
    .setParallelized(false)
    .setMaxThreads(1)
    .setThreadName(PlanetaryForgeConfig.heatingThreadName)
    .addFinishHandler(function(event as RecipeFinishEvent) {
        addForgeHeat(event.controller);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        addForgeHeat(event.controller);
    })
    .addRecipeTooltip("§6持续消耗烈焰之炽焱提升炉温")
    .addRecipeTooltip("§6每 " + PlanetaryForgeConfig.pyrotheumPerCycle + "mB 提升 "
        + (PlanetaryForgeConfig.pyrotheumPerCycle * PlanetaryForgeConfig.heatPerMb) + "°C")
    .addRecipeTooltip("§e炉温提升后永久保持，不会降低")
    .addRecipeTooltip("§c炉温达到 " + PlanetaryForgeConfig.maximumTemp + "°C 后线程锁定，停止消耗")
    .build();

//================== 冶炼配方注册（输入输出原样保留，绑定合金冶炼线程） ==================
forgeRecipe("lx_lnk", [
    <contenttweaker:item122> * 4,<draconicevolution:draconium_dust>*32,<super_solar_panels:crafting:24>* 8,<appliedenergistics2:material:47>* 4
], <contenttweaker:item104>);

forgeRecipe("lx_jlthj", [
    <enderio:item_alloy_ingot:9>,<actuallyadditions:item_crystal:5>,<enderio:item_alloy_ingot:5>,
    <nuclearcraft:alloy:6>,<extendedcrafting:material>
], <contenttweaker:hj1>);

forgeRecipe("lx_xxhjdl1", [
    <extendedcrafting:material:36>,<thermalfoundation:material:167>,<enderio:item_material:39>,<enderio:item_alloy_ingot:8>,
    <immersiveengineering:material:8>,<enderutilities:enderpart>,<enderutilities:enderpart:1>,<enderutilities:enderpart:2>,<minecraft:nether_star>
], <extendedcrafting:material:48>);

forgeRecipe("tungsten_dust", [
    <super_solar_panels:crafting:46> * 9,
    <nuclearcraft:compound:1> * 4,
    <sakura:materials:35>,
    <nuclearcraft:compound>,
    <nuclearcraft:compound:8>
], <contenttweaker:tungsten_dust>);

forgeRecipe("dxhjl_ygbl", [
    <minecraft:glowstone_dust> * 4,
    <minecraft:quartz> * 4
], <enderio:block_enlightened_fused_quartz>);

forgeRecipe("dxhjl_ahbl", [
    <minecraft:quartz> * 4,
    <ore:dyeBlack>
], <enderio:block_dark_fused_quartz>);

forgeRecipe("dxhjl_tynb", [
    <enderio:item_material:38> * 3
], <ore:itemPlatePhotovoltaic>);

forgeRecipe("dxhjl_qhjqkj", [
    <enderio:item_material:67>,
    <enderio:item_material:66>
], <enderio:item_material:54>);

forgeRecipe("dxhjl_gyjqkj", [
    <enderio:item_material>,
    <enderio:item_material:52>
], <enderio:item_material:53>);

forgeRecipe("dxhjl_1", [
    <ore:itemSilicon>,
    <ore:ingotSteel>
], <enderio:item_alloy_ingot>);

forgeRecipe("dxhjl_2", [
    <ore:itemSilicon>,
    <minecraft:iron_ingot>,
    <ore:dustCoal>
], <enderio:item_alloy_ingot>);

forgeRecipe("dxhjl_4", [
    <ore:ingotSteel>,
    <minecraft:obsidian>
], <enderio:item_alloy_ingot:6>);

forgeRecipe("dxhjl_5", [
    <minecraft:obsidian>,
    <minecraft:iron_ingot>,
    <ore:dustCoal>
], <enderio:item_alloy_ingot:6>);

forgeRecipe("dxhjl_6", [
    <minecraft:end_stone>,
    <enderio:item_alloy_ingot:6>,
    <minecraft:obsidian>
], <enderio:item_alloy_ingot:8>);

forgeRecipe("dxhjl_7", [
    <tconstruct:ingots>,
    <tconstruct:ingots:1>
], <tconstruct:ingots:2>);

forgeRecipe("dxhjl_8", [
    <ore:ingotLead>,
    <minecraft:iron_ingot>,
    <ore:ingotTin>
], <enderio:item_alloy_ingot:9> * 3);

forgeRecipe("dxhjl_9", [
    <minecraft:gold_ingot>,
    <ore:ingotSilver>
], <thermalfoundation:material:161> * 2);

forgeRecipe("dxhjl_10", [
    <ore:ingotTin>,
    <ore:ingotCopper> * 3
], <thermalfoundation:material:163> * 4);

forgeRecipe("dxhjl_11", [
    <ore:ingotCopper>,
    <thermalfoundation:material:133>
], <thermalfoundation:material:164> * 2);

forgeRecipe("dxhjl_12", [
    <ore:ingotCopper> * 3,
    <ore:ingotSilver>,
    <minecraft:redstone> * 10
], <thermalfoundation:material:165> * 4);

forgeRecipe("dxhjl_13", [
    <ore:ingotTin> * 3,
    <ore:ingotSilver>,
    <minecraft:glowstone_dust> * 4
], <thermalfoundation:material:166> * 4);

forgeRecipe("dxhjl_14", [
    <enderio:item_material:51>,
    <enderio:item_material>
], <enderio:item_material:1>);

forgeRecipe("dxhjl_15", [
    <ore:ingotTin> * 3,
    <ore:ingotSilver>,
    <minecraft:glowstone>
], <thermalfoundation:material:166> * 4);

forgeRecipe("dxhjl_16", [
    <ore:ingotLead> * 3,
    <thermalfoundation:material:134>,
    <minecraft:ender_pearl> * 3
], <enderio:item_material:39> * 4);

forgeRecipe("dxhjl_17", [
    <minecraft:glowstone_dust>,
    <ore:ingotSilver>,
    <minecraft:redstone>
], <enderio:item_alloy_endergy_ingot:5>);

forgeRecipe("dxhjl_18", [
    <minecraft:iron_ingot>,
    <minecraft:coal> * 2,
    <ore:dustCoal> * 2
], <ore:ingotSteel>);

forgeRecipe("dxhjl_19", [
    <minecraft:iron_ingot>,
    <ore:fuelCoke>
], <ore:ingotSteel>);

forgeRecipe("dxhjl_20", [
    <thermalfoundation:material:133>,
    <minecraft:iron_ingot> * 2
], <thermalfoundation:material:162> * 3);

forgeRecipe("dxhjl_21", [
    <ore:dustLapis>,
    <minecraft:wool>,
    <ore:dustTin>
], <enderio:block_industrial_insulation>);

forgeRecipe("dxhjl_22", [
    <minecraft:quartz_block>
], <enderio:block_fused_quartz>);

forgeRecipe("dxhjl_23", [
    <minecraft:quartz> * 4
], <enderio:block_fused_quartz>);

forgeRecipe("dxhjl_24", [
    <minecraft:iron_ingot>,
    <minecraft:redstone>
], <enderio:item_alloy_ingot:4>);

forgeRecipe("dxhjl_25", [
    <minecraft:iron_ingot>,
    <minecraft:ender_pearl>
], <enderio:item_alloy_ingot:5>);

forgeRecipe("dxhjl_26", [
    <enderio:item_alloy_ingot:1>,
    <minecraft:ender_pearl>
], <enderio:item_alloy_ingot:2>);

forgeRecipe("dxhjl_27", [
    <minecraft:chorus_fruit_popped>,
    <enderio:item_alloy_ingot:8>
], <enderio:item_alloy_endergy_ingot:2>);

forgeRecipe("dxhjl_29", [
    <minecraft:dye:2>,
    <minecraft:egg>,
    <ore:dustCoal>
], <enderio:item_material:48>);

forgeRecipe("dxhjl_30", [
    <minecraft:dye:3>,
    <minecraft:egg>,
    <ore:dustCoal>
], <enderio:item_material:49>);

forgeRecipe("dxhjl_31", [
    <minecraft:egg>,
    <ore:dustCoal>,
    <botania:dye:15>
], <enderio:item_material:50>);

forgeRecipe("dxhjl_32", [
    <minecraft:redstone>,
    <appliedenergistics2:material:5>
], <enderio:item_alloy_ingot:3>);

forgeRecipe("dxhjl_33", [
    <minecraft:nether_star>,
    <enderio:item_alloy_endergy_ingot:2>,
    <minecraft:clay_ball> * 4
], <enderio:item_alloy_endergy_ingot:3> * 2);

forgeRecipe("dxhjl_34", [
    <minecraft:ender_pearl>,
    <enderio:item_alloy_endergy_ingot:5>
], <enderio:item_alloy_endergy_ingot:6>);

forgeRecipe("dxhjl_35", [
    <minecraft:gravel>,
    <minecraft:clay_ball>,
    <minecraft:cobblestone>
], <enderio:item_alloy_endergy_ingot>);

forgeRecipe("dxhjl_36", [
    <minecraft:redstone>,
    <minecraft:gold_ingot>,
    <minecraft:glowstone_dust>
], <enderio:item_alloy_ingot:1>);

forgeRecipe("dxhjl_37", [
    <minecraft:soul_sand>,
    <minecraft:gold_ingot>
], <enderio:item_alloy_ingot:7>);

forgeRecipe("dxhjl_38", [
    <enderio:item_material:36>,
    <minecraft:gold_ingot>
], <enderio:item_alloy_endergy_ingot:1>);

forgeRecipe("dxhjl_39", [
    <enderio:item_material:39> * 2,
    <minecraft:sand>
], <thermalfoundation:material:167> * 2);

forgeRecipe("dxhjl_41", [
    <thermalfoundation:material>
], <minecraft:iron_ingot>);

forgeRecipe("dxhjl_42", [
    <thermalfoundation:material:1>
], <minecraft:gold_ingot>);

forgeRecipe("dxhjl_43", [
    <thermalfoundation:material:68>
], <thermalfoundation:material:132>);

forgeRecipe("dxhjl_44", [
    <ore:dustLead>
], <ore:ingotLead>);

forgeRecipe("dxhjl_45", [
    <ore:dustSilver>
], <ore:ingotSilver>);

forgeRecipe("dxhjl_46", [
    <thermalfoundation:material:69>
], <thermalfoundation:material:133>);

forgeRecipe("dxhjl_47", [
    <ore:dustUranium>
], <ore:ingotUranium>);

forgeRecipe("dxhjl_48", [
    <ore:dustConstantan>
], <ore:ingotConstantan>);

forgeRecipe("dxhjl_49", [
    <ore:dustElectrum>
], <ore:ingotElectrum>);

forgeRecipe("dxhjl_50", [
    <ore:dustSteel>
], <ore:ingotSteel>);

forgeRecipe("dxhjl_51", [
    <ore:dustTitanium>
], <ore:ingotTitanium>);

forgeRecipe("dxhjl_52", [
    <ore:dustCobalt>
], <ore:ingotCobalt>);

forgeRecipe("dxhjl_53", [
    <ore:dustArdite>
], <ore:ingotArdite>);

forgeRecipe("dxhjl_54", [
    <ore:dustTin>
], <ore:ingotTin>);

forgeRecipe("dxhjl_55", [
    <ore:dustSoularium>
], <ore:ingotSoularium>);

forgeRecipe("dxhjl_56", [
    <ore:dustBronze>
], <ore:ingotBronze>);

forgeRecipe("dxhjl_57", [
    <ore:dustCopper>
], <ore:ingotCopper>);

forgeRecipe("dxhjl_58", [
    <ore:dustNetherQuartz>
], <ore:itemSilicon>);

forgeRecipe("dxhjl_59", [
    <ore:dustInvar>
], <ore:ingotInvar>);

forgeRecipe("dxhjl_60", [
    <ore:dustMithril>
], <ore:ingotMithril>);

forgeRecipe("dxhjl_61", [
    <ore:dustIridium>
], <ore:ingotIridium>);

forgeRecipe("dxhjl_62", [
    <ore:dustPlatinum>
], <ore:ingotPlatinum>);

forgeRecipe("dxhjl_63", [
    <ore:dustOsmium>
], <ore:ingotOsmium>);

forgeRecipe("dxhjl_64", [
    <minecraft:chorus_fruit>
], <minecraft:chorus_fruit_popped>);

forgeRecipe("dxhjl_66", [
    <appliedenergistics2:sky_stone_block>
], <appliedenergistics2:smooth_sky_stone_block>);

forgeRecipe("dxhjl_67", [
    <threng:material:2>
], <threng:material>);

forgeRecipe("dxhjl_68", [
    <minecraft:glass>
], <enderio:block_fused_glass>);
