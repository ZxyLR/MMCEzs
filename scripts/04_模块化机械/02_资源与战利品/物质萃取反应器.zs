#loader crafttweaker reloadable
import crafttweaker.item.IItemStack; // 物品堆
import crafttweaker.item.IIngredient; // 配方原料
import crafttweaker.liquid.ILiquidStack; // 流体
import crafttweaker.data.IData; // 数据存储
import crafttweaker.world.IWorld; // 游戏世界
import crafttweaker.item.IWeightedIngredient; // 概率物品
// ====================== ModularMachinery 核心类 ======================
import mods.modularmachinery.RecipeBuilder; // 配方构建
import mods.modularmachinery.RecipeCheckEvent; // 配方检查
import mods.modularmachinery.RecipeStartEvent; // 配方启动
import mods.modularmachinery.RecipeFinishEvent; // 配方结束
import mods.modularmachinery.RecipeModifierBuilder; // 配方修改
import mods.modularmachinery.IngredientArrayBuilder; // 原料数组
import mods.modularmachinery.MMEvents; // 事件总类
import mods.modularmachinery.ControllerGUIRenderEvent; // GUI渲染
import mods.modularmachinery.FactoryRecipeThread; // 配方线程
import mods.modularmachinery.FactoryRecipeTickEvent; // 配方每刻
import mods.modularmachinery.FactoryRecipeStartEvent; // 工厂启动
import mods.modularmachinery.FactoryRecipeFinishEvent; // 工厂结束
import mods.modularmachinery.IMachineController; // 机器控制器
import mods.modularmachinery.MachineModifier; // 机器修改
import mods.modularmachinery.SmartInterfaceType; // 智能接口
import mods.modularmachinery.MachineTickEvent;//全局tick事件导入
import native.java.math.BigInteger;
import crafttweaker.util.Math;

// 战利品制造器
recipes.remove(<deepmoblearning:extraction_chamber>);
mods.avaritia.ExtremeCrafting.addShaped("extraction", <deepmoblearning:extraction_chamber> * 1, [[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>], [<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:endercore_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <draconicevolution:wyvern_energy_core>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <draconicevolution:wyvern_energy_core>, <contenttweaker:realm_conviction>, <draconicevolution:wyvern_energy_core>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <draconicevolution:wyvern_energy_core>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <circulation_networks:endercore_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:endercore_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>]]);




//==================物质萃取反应器==================

val machine as string = "lx_loot";
// 工厂总线程数（每条线程同一时刻只跑 1 个配方）
val MAX_THREADS = 20;
MachineModifier.setMachinePrefix(machine, "§9等级: §57.9");
MachineModifier.setMaxThreads(machine, MAX_THREADS);
// [多线程同配方] 每条配方不再写 .setMaxThreads(1)：
// MMCE 的 RecipePrimer.maxThreads 默认 -1 表示“不限”，
// 这样 20 条线程可以同时执行同一条配方（仿星研究所 FXYJS 就是这么做的）。

// GUI渲染
MMEvents.onControllerGUIRender(machine, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val mode = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    var GuiInfo as string[] = [
        "§l§7当前模式: §b" + mode
    ];
    event.extraInfo = verxLib.appendDiagAndTorchHud(GuiInfo, event.controller, true);
});

MachineModifier.addSmartInterfaceType(machine,
SmartInterfaceType.create("mode", 1)
    .setHeaderInfo("§b模式设置")
    .setValueInfo("当前模式 §b%.0f")
    .setFooterInfo(" ")
    .setJeiTooltip("工作模式 §b%.0f", 1)
    .setNotEqualMessage("模式不匹配或未初始化！")
);

MMEvents.onMachinePostTick(machine, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    // [性能补丁 2026-12] 客户端同样会收到 MachinePostTick：下面的接口夹取与 customData 写回都是
    //   服务端状态，客户端跳过可省掉每 tick 的 NBT<->IData 深转。
    if (ctrl.world.remote) {
        return;
    }
    // [性能补丁] 模式夹取只是"纠正玩家设置的非法值"，本质幂等，不需要每 tick 做。
    //   旧版每 tick 都 customData.asMap() 深转一次 —— 空转机器也照跑，摆多了直接吃 CPU。
    //   改为 20t（1 秒）检查一次：夹取延迟最多 1 秒，功能/手感无感，空转机器 95% 的 tick 完全不碰 NBT。
    if (ctrl.ticksExisted % 20 != 0) {
        return;
    }
    val data = ctrl.customData;
    val map = data.asMap();
    val nullable = ctrl.getSmartInterfaceData("mode");
    var mode = isNull(nullable) ? 1 : nullable.value;
    if (mode < 1) {
        nullable.value = 1;
    } else if (mode > 7){
        nullable.value = 7;
    }
    val last_mode = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    if (last_mode != mode) {
        map["mode"] = mode;
        ctrl.customData = data;
    }
});

# 物品修改器
function checkMode(ctrl as IMachineController, item as IItemStack, targetMode as int) as IItemStack {
    val map = ctrl.customData.asMap();
    val mode = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    if (mode == targetMode) return item;
    return item * 0;
}

// ======================== 僵尸 ========================
RecipeBuilder.newBuilder("zlpzzj0", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_zombie>)
.addOutput(<minecraft:rotten_flesh> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 腐肉 x64"]}})
.addOutput(<minecraft:iron_ingot> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 铁锭 x16"]}})
.addOutput(<minecraft:carrot> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 胡萝卜 x32"]}})
.addOutput(<minecraft:potato> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 马铃薯 x32"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️僵尸物质")
.build();

// ======================== 骷髅 ========================
RecipeBuilder.newBuilder("zlpzzj1", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_skeleton>)
.addOutput(<minecraft:bone> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 骨头 x64"]}})
.addOutput(<minecraft:arrow> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 箭矢 x64"]}})
.addOutput(<minecraft:skull> * 6)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 骷髅头颅 x6"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️骷髅物质")
.build();

// ======================== 苦力怕 ========================
RecipeBuilder.newBuilder("zlpzzj2", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_creeper>)
.addOutput(<minecraft:gunpowder> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 火药 x64"]}})
.addOutput(<minecraft:skull:4> * 6)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 苦力怕头颅 x6"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️苦力怕物质")
.build();

// ======================== 蜘蛛 ========================
RecipeBuilder.newBuilder("zlpzzj3", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_spider>)
.addOutput(<minecraft:spider_eye> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 蜘蛛眼 x16"]}})
.addOutput(<minecraft:string> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 蜘蛛线 x64"]}})
.addOutput(<minecraft:web> * 8)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 蜘蛛网 x8"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️蜘蛛物质")
.build();

// ======================== 史莱姆 ========================
RecipeBuilder.newBuilder("zlpzzj4", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_slime>)
.addOutput(<minecraft:slime_ball> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 粘液球 x32"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️史莱姆物质")
.build();

// ======================== 女巫 ========================
RecipeBuilder.newBuilder("zlpzzj5", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_witch>)
.addOutput(<minecraft:redstone> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 红石 x32"]}})
.addOutput(<minecraft:glowstone_dust> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 荧石粉 x32"]}})
.addOutput(<minecraft:sugar> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 糖 x64"]}})
.addOutput(<minecraft:spider_eye> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 蜘蛛眼 x32"]}})
.addOutput(<minecraft:glass_bottle> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 玻璃瓶 x32"]}})
.addOutput(<minecraft:stick> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 6);
}).setPreViewNBT({display: {Lore: ["§c模式6: 木棍 x16"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️女巫 物质")
.build();

// ======================== 烈焰人 ========================
RecipeBuilder.newBuilder("zlpzzj6", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_blaze>)
.addOutput(<minecraft:blaze_rod> * 22)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 烈焰棒 x22"]}})
.addOutput(<thermalfoundation:material:771> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 硫磺 x32"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️烈焰人物质")
.build();

// ======================== 恶魂 ========================
RecipeBuilder.newBuilder("zlpzzj7", machine, 100, 1)
.addEnergyPerTickInput(20480)
.addInput(<deepmoblearning:pristine_matter_ghast>)
.addOutput(<minecraft:ghast_tear> * 8)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 恶魂之泪 x8"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️恶魂物质")
.build();

// ======================== 凋零骷髅 ========================
RecipeBuilder.newBuilder("zlpzzj8", machine, 100, 1)
.addEnergyPerTickInput(40960)
.addInput(<deepmoblearning:pristine_matter_wither_skeleton>)
.addOutput(<minecraft:skull:1> * 18)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 凋零骷髅头颅 x18"]}})
.addOutput(<minecraft:coal> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 煤炭 x64"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️凋零骷髅 物质")
.build();

// ======================== 末影人 ========================
RecipeBuilder.newBuilder("zlpzzj9", machine, 100, 1)
.addEnergyPerTickInput(20480)
.addInput(<deepmoblearning:pristine_matter_enderman>)
.addOutput(<minecraft:ender_pearl> * 6)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 末影珍珠 x6"]}})
.addOutput(<minecraft:end_crystal>)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 末影水晶 x1"]}})
.addOutput(<enderio:block_enderman_skull> * 2)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 末影人头颅 x2"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️末影人物质")
.build();

// ======================== 凋零 ========================
RecipeBuilder.newBuilder("zlpzzj10", machine, 100, 1)
.addEnergyPerTickInput(409600)
.addInput(<deepmoblearning:pristine_matter_wither>)
.addOutput(<minecraft:nether_star> * 3)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 下界之星 x3"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️凋零物质")
.build();

// ======================== 末影龙 ========================
RecipeBuilder.newBuilder("zlpzzj11", machine, 100, 1)
.addEnergyPerTickInput(409600)
.addInput(<deepmoblearning:pristine_matter_dragon>)
.addOutput(<minecraft:dragon_breath> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 龙息 x32"]}})
.addOutput(<minecraft:dragon_egg> * 1)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 龙蛋 x1"]}})
.addOutput(<draconicevolution:dragon_heart> * 1)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 龙心 x1"]}})
.addOutput(<draconicevolution:draconium_dust> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 龙尘 x1"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️末影龙物质")
.build();

// ======================== 潜影贝 ========================
RecipeBuilder.newBuilder("zlpzzj12", machine, 100, 1)
.addEnergyPerTickInput(20480)
.addInput(<deepmoblearning:pristine_matter_shulker>)
.addOutput(<minecraft:shulker_shell> * 18)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 潜影壳 x18"]}})
.addOutput(<minecraft:diamond> * 2)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 钻石 x2"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️潜影贝物质")
.build();

// ======================== 守卫者 ========================
RecipeBuilder.newBuilder("zlpzzj13", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_guardian>)
.addOutput(<minecraft:prismarine_shard> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 海晶碎片 x32"]}})
.addOutput(<minecraft:prismarine_crystals> * 32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 海晶砂粒 x32"]}})
.addOutput(<minecraft:fish> * 64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 生鱼 x64"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️守卫者物质")
.build();

// ======================== 热力元素 ========================
RecipeBuilder.newBuilder("zlpzzj14", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_thermal_elemental>)
.addOutput(<thermalfoundation:material:772> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 硝石 x16"]}})
.addOutput(<thermalfoundation:material:770> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 黑曜石粉 x16"]}})
.addOutput(<minecraft:snowball> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 雪球 x16"]}})
.addOutput(<thermalfoundation:material:2050> * 8)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 狂风沙尘 x16"]}})
.addOutput(<thermalfoundation:material:2052> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 岩石裂骸 x16"]}})
.addOutput(<thermalfoundation:material:2048> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 6);
}).setPreViewNBT({display: {Lore: ["§c模式6: 暴雪立方 x16"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️风雪地元素物质")
.build();

// ======================== 匠魂史莱姆 ========================
RecipeBuilder.newBuilder("zlpzzj15", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_tinker_slime>)
.addOutput(<tconstruct:edible:1> * 18)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 绿色粘液球 x18"]}})
.addOutput(<tconstruct:edible:2> * 18)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 蓝色粘液球 x18"]}})
.addOutput(<tconstruct:edible:4> * 18)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 紫色粘液球 x18"]}})
.addOutput(<tconstruct:slime_sapling> * 4)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 蓝色史莱姆树苗 x4"]}})
.addOutput(<tconstruct:slime_sapling:1> * 4)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 紫色史莱姆树苗 x4"]}})
.addOutput(<tconstruct:slime_sapling:2> * 4)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 6);
}).setPreViewNBT({display: {Lore: ["§c模式6: 熔岩史莱姆树苗 x4"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️史莱姆物质")
.build();

// ======================== 巫妖 ========================
RecipeBuilder.newBuilder("zlpzzj16", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_twilight_forest>)
.addOutput(<twilightforest:naga_scale> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 娜迦鳞片 x16"]}})
.addOutput(<twilightforest:charm_of_life_1>*2)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 生命符咒 x2"]}})
.addOutput(<twilightforest:charm_of_keeping_1>*2)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 保管符咒 x2"]}})
.addOutput(<minecraft:paper>*64)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 纸 x64"]}})
.addOutput(<minecraft:book>*32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 书 x32"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️巫妖物质")
.build();

// ======================== 米诺陶 ========================
RecipeBuilder.newBuilder("zlpzzj17", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_twilight_swamp>)
.addOutput(<twilightforest:steeleaf_ingot> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 钢叶 x16"]}})
.addOutput(<twilightforest:ironwood_raw>*8)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 生铁树原料 x8"]}})
.addOutput(<twilightforest:fiery_ingot>*5)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 炽铁锭 x5"]}})
.addOutput(<twilightforest:hydra_chop>*16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 九头蛇肉排 x16"]}})
.addOutput(<minecraft:gold_ingot>*22)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 金锭 x22"]}})
.addOutput(<minecraft:red_mushroom>*32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 6);
}).setPreViewNBT({display: {Lore: ["§c模式6: 蘑菇 x32"]}})
.addOutput(<minecraft:slime_ball>*16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 7);
}).setPreViewNBT({display: {Lore: ["§c模式7: 粘液球 x16"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§lb➡️米诺陶物质")
.build();

// ======================== 冰雪女王 ========================
RecipeBuilder.newBuilder("zlpzzj18", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_twilight_glacier>)
.addOutput(<twilightforest:arctic_fur> * 16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 极地毛皮 x16"]}})
.addOutput(<twilightforest:alpha_fur>*8)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 雪怪首领毛皮 x8"]}})
.addOutput(<minecraft:packed_ice>*16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 浮冰 x16"]}})
.addOutput(<minecraft:feather>*32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 羽毛 x32"]}})
.addOutput(<twilightforest:charm_of_life_2>)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 生命符咒II x1"]}})
.addOutput(<twilightforest:charm_of_keeping_2>)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 6);
}).setPreViewNBT({display: {Lore: ["§c模式6: 保管符咒II x1"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§lb➡️冰雪女王物质")
.build();

// ======================== 幻影骑士 ========================
RecipeBuilder.newBuilder("zlpzzj19", machine, 100, 1)
.addEnergyPerTickInput(10240)
.addInput(<deepmoblearning:pristine_matter_twilight_darkwood>)
.addOutput(<twilightforest:armor_shard_cluster>*5)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 装甲碎片堆 x5"]}})
.addOutput(<twilightforest:carminite>*16)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 2);
}).setPreViewNBT({display: {Lore: ["§c模式2: 砷铅铁矿石 x16"]}})
.addOutput(<minecraft:diamond_ore>*3)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 3);
}).setPreViewNBT({display: {Lore: ["§c模式3: 钻石矿 x3"]}})
.addOutput(<minecraft:emerald_ore>*2)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 4);
}).setPreViewNBT({display: {Lore: ["§c模式4: 绿宝石矿 x2"]}})
.addOutput(<minecraft:fish>*32)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 5);
}).setPreViewNBT({display: {Lore: ["§c模式5: 生鱼 x32"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§lb➡️幻影骑士物质")
.build();

// ======================== 系统故障 ========================
RecipeBuilder.newBuilder("zlpzzj20", machine, 100, 1)
.addEnergyPerTickInput(409600)
.addInput(<deepmoblearning:pristine_matter_glitch>)
.addOutput(<deepmoblearning:glitch_heart> * 2)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 损坏的故障心脏 x2"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️系统故障物质")
.build();

// ======================== 混沌守卫 ========================
RecipeBuilder.newBuilder("zlpzzj21", machine, 100, 1)
.addEnergyPerTickInput(409600)
.addInput(<deepmoblearning:pristine_matter_chaosguardian>)
.addOutput(<draconicevolution:chaos_shard:3> * 1)
.addItemModifier(function(ctrl as IMachineController, item as IItemStack) as IItemStack {
    return checkMode(ctrl, item, 1);
}).setPreViewNBT({display: {Lore: ["§c模式1: 极小混沌碎片 x1"]}})
.setMaxThreads(MAX_THREADS)
.addRecipeTooltip("§l§b➡️混沌守卫物质")
.build();
