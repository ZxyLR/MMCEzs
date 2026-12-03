#loader crafttweaker reloadable
import mods.emcadapter.RecipeAdapter;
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
import novaeng.hypernet.HyperNetHelper;



val MACHINE = "lx_jnljl";          //机器ID
verxParallel.setupAllTiers(MACHINE, "jnljl", "JNLJLparallelUpgrades", 512, 1, 513, "聚能裂解炉");
var counter = 0;
//接入 HyperNet 网络：注册节点类型 + 加入支持白名单，并自动为控制器挂上
//「HyperNet 代理网络」GUI 面板（网络状态 / 总算力消耗·产出 / 本机算力消耗）
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

//未知星核 --45%--> α星核物质 ；未命中 --55%--> 维度粉尘
//
//物品名必须全小写：ContentTweaker 的注册名会被归一化成小写，
//所以括号里写 stonelimestone_dust（和 注册物品.zs 里 item_list 的写法一致）。
//写成 stoneLimestone_Dust 会报 "Could not resolve"、脚本加载失败。
//HyperNet 研究门槛：研究未解锁 / 机器未接入网络时，本配方不会启动
//算力占用：每 tick 消耗 16.0 × 并行数 TFLoPS（不足则配方暂停，不失败）
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 400)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addItemInput(<contenttweaker:bs5>)
.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<contenttweaker:sp3>).setChance(0.45)
        .addIngredient(<contenttweaker:stonelimestone_dust> * 1).setChance(0.55)   //失败产物数量，想多给就改这里的 * 1
)
 
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

//α星核物质 --> 星核等离子（当前每次 100 mB；
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 800)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(409600)
.addItemInput(<contenttweaker:sp3>)
.addFluidOutput(<liquid:stellar_core_plasma_liquid> * 100)
 
.setMaxThreads(1)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [];
    info += "§9╔══════ §b聚能裂解炉 §9══════╗";
    event.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, ctrl, "lx_jnljl"), ctrl, true);
});


// ============================================================
//  星核裂解 → 按「矿石生成维度」分组
//  输入星核来自「星核汲取平台」（位标 → 星核），见 改动/星核汲取平台.zs
//
//  维度依据（逐个核对包内 JAR 与配置，不是按模组名猜的）：
//   · 匠魂本体    cobalt / ardite             → 下界（TC 源码硬编码 netherrack）
//   · TAIGA      WorldGen.nether()  4 种      → 下界
//                WorldGen.end()     4 种      → 末地（末地石）
//                WorldGen.world()   7 种      → 主世界（石头）
//   · MoreTCon   目标方块 = 下界岩 5 种       → 下界
//                目标方块 = 末地石 6 种       → 末地
//                目标方块 = 石头/基岩 9 种    → 主世界
//                自定义维度 3 种（其他石 y198~202 / 边缘石 y128~150 / 以太）→ 暂归虚域
//   · 巫术学     ebwizardry.cfg oreDimensions = 0        → 原为主世界
//   · 古代咒法   Astral Diamond Ore Dimensions = 0       → 原为主世界（不是末地）
//                ⚠ 按玩家指定，巫术学 + 古代咒法 11 种整体改归「口袋维度」
//   · 斩无不断   OreGen 里 dimension != 0 直接 return     → 主世界
//   · Sakura     无独立维度                                → 主世界
//   · 神话植物学 三矿只在亚尔夫海姆生成                     → 亚尔夫海姆
//
//  ⚠ 暮色森林：本包这 58 种矿石没有一个在该维度自然生成，
//    因此「暮光星核」目前只到「汲取」为止，暂无裂解配方。
//
//  耗材：每条裂解额外消耗 聚合黏土 × 1 + 星核稳定剂 <contenttweaker:xhwdj> × 2
//        + 星核等离子 50 mB（都随并行数放大）。每条 500 tick / 153600 RF/t / 16.0 TFLoPS。
// ============================================================

// ---------- 主世界（20 种）← 蓝星核 ----------
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 500)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(153600)
.addFluidPerTickInput(<liquid:stellar_core_plasma_liquid> * 50)
.addItemInput(<contenttweaker:item72>)

.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<taiga:dilithium_ore> * 2).setChance(0.05)
        .addIngredient(<taiga:duranite_ore> * 2).setChance(0.05)
        .addIngredient(<taiga:eezo_ore> * 2).setChance(0.05)
        .addIngredient(<taiga:jauxum_ore> * 2).setChance(0.05)
        .addIngredient(<taiga:karmesine_ore> * 2).setChance(0.05)
        .addIngredient(<taiga:ovium_ore> * 2).setChance(0.05)
        .addIngredient(<taiga:vibranium_ore> * 2).setChance(0.05)
        .addIngredient(<moretcon:oreirradium> * 2).setChance(0.05)
        .addIngredient(<moretcon:orefusionite> * 2).setChance(0.05)
        .addIngredient(<moretcon:oregallium> * 2).setChance(0.05)
        .addIngredient(<moretcon:orevoidspar> * 2).setChance(0.05)
        .addIngredient(<moretcon:oreelectarite> * 2).setChance(0.05)
        .addIngredient(<moretcon:oregarstone> * 2).setChance(0.05)
        .addIngredient(<moretcon:orenaturalvoidspar> * 2).setChance(0.05)
        .addIngredient(<moretcon:orebedrockfusionite> * 2).setChance(0.05)
        .addIngredient(<moretcon:oreebonite> * 2).setChance(0.05)
        // 巫术学 + 古代咒法 11 种已移出本组 → 见下方「口袋维度 → 须弥星核」
        .addIngredient(<kablade:chromium_ore> * 2).setChance(0.05)
        .addIngredient(<kablade:molybdenite> * 2).setChance(0.05)
        .addIngredient(<kablade:aurora_ore> * 2).setChance(0.05)
        .addIngredient(<sakura:sakura_diamond_ore> * 2).setChance(0.05)
)
 
.setMaxThreads(1)
.addRecipeTooltip("§7星核：§9蓝星核 §7→ §f主世界矿石")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

// ---------- 下界（11 种）← 熔狱星核 ----------
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 500)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(153600)
.addFluidPerTickInput(<liquid:stellar_core_plasma_liquid> * 50)
.addItemInput(<contenttweaker:bs2>)

.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<tconstruct:ore:0> * 2).setChance(0.0909)
        .addIngredient(<tconstruct:ore:1> * 2).setChance(0.0909)
        .addIngredient(<taiga:osram_ore> * 2).setChance(0.0909)
        .addIngredient(<taiga:prometheum_ore> * 2).setChance(0.0909)
        .addIngredient(<taiga:tiberium_ore> * 2).setChance(0.0909)
        .addIngredient(<taiga:valyrium_ore> * 2).setChance(0.0909)
        .addIngredient(<moretcon:orehallowsite> * 2).setChance(0.0909)
        .addIngredient(<moretcon:oreerythynite> * 2).setChance(0.0909)
        .addIngredient(<moretcon:orebloodstone> * 2).setChance(0.0909)
        .addIngredient(<moretcon:oreigniglomerate> * 2).setChance(0.0909)
        .addIngredient(<moretcon:oreperimidum> * 2).setChance(0.091)
)
 
.setMaxThreads(1)
.addRecipeTooltip("§7星核：§c熔狱星核 §7→ §f下界矿石")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

// ---------- 末地（10 种）← 穹末星核 ----------
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 500)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(153600)
.addFluidPerTickInput(<liquid:stellar_core_plasma_liquid> * 50)
.addItemInput(<contenttweaker:bs6>)

.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<taiga:abyssum_ore> * 2).setChance(0.1)
        .addIngredient(<taiga:aurorium_ore> * 2).setChance(0.1)
        .addIngredient(<taiga:palladium_ore> * 2).setChance(0.1)
        .addIngredient(<taiga:uru_ore> * 2).setChance(0.1)
        .addIngredient(<moretcon:orezracohlium> * 2).setChance(0.1)
        .addIngredient(<moretcon:oreenderal> * 2).setChance(0.1)
        .addIngredient(<moretcon:oreechostone> * 2).setChance(0.1)
        .addIngredient(<moretcon:oremonolite> * 2).setChance(0.1)
        .addIngredient(<moretcon:oregravitonium> * 2).setChance(0.1)
        .addIngredient(<moretcon:oregravitoniumdense> * 2).setChance(0.1)
)
 
.setMaxThreads(1)
.addRecipeTooltip("§7星核：§5穹末星核 §7→ §f末地矿石")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

// ---------- 亚尔夫海姆（3 种）← 精灵星核 ----------
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 500)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(153600)
.addFluidPerTickInput(<liquid:stellar_core_plasma_liquid> * 50)
.addItemInput(<contenttweaker:item73>)

.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
	.addIngredient(<contenttweaker:item122> * 20).setChance(0.25)
        .addIngredient(<mythicbotany:dragonstone_ore> * 2).setChance(0.3333)
        .addIngredient(<mythicbotany:elementium_ore> * 2).setChance(0.3333)
        .addIngredient(<mythicbotany:gold_ore> * 2).setChance(0.3334)
)
 
.setMaxThreads(1)
.addRecipeTooltip("§7星核：§a精灵星核 §7→ §f亚尔夫海姆矿石")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

// ---------- 虚域（2 种）← 堙墟星核 ----------
// 这 2 种在本包里都不生成于主世界/下界/末地：
//   以太石   其他石 y198~202（自定义维度）
//   地铱     边缘石 y128~150（自定义维度）
// 注：阿肯钢矿 <moretcon:orearkenium> 是 Aether 兼容方块，本包未装以太，
//     该方块未注册（items.csv 里查不到），写了会报 Could not resolve，已剔除。
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 500)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(153600)
.addFluidPerTickInput(<liquid:stellar_core_plasma_liquid> * 50)
.addItemInput(<contenttweaker:bs3>)

.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<moretcon:oreetherstone> * 2).setChance(0.5)
        .addIngredient(<moretcon:oregeodesium> * 2).setChance(0.5)
)
 
.setMaxThreads(1)
.addRecipeTooltip("§7星核：§8堙墟星核 §7→ §f虚域 / 自定义维度矿石")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;

// ---------- 口袋维度（11 种）← 须弥星核 ----------
// 巫术学 + 古代咒法 全部矿石。
// 原始世界生成：ebwizardry oreDimensions = 0、古代咒法 Astral Diamond Ore Dimensions = 0，
// 即它们本来只在主世界；此处按玩家指定整体改归口袋维度（古代咒法的个人维度）。
RecipeBuilder.newBuilder("lx_jnljl" + counter, MACHINE, 500)
.requireResearch("Research_JNLJL")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(153600)
.addFluidPerTickInput(<liquid:stellar_core_plasma_liquid> * 50)
.addItemInput(<contenttweaker:item70>)

.addRandomItemOutput(
    IngredientArrayBuilder.newBuilder()
        .addIngredient(<ebwizardry:crystal_ore> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:astral_diamond_ore> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_earth> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_fire> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_healing> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_ice> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_lightning> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_necromancy> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_ore_sorcery> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:crystal_silver_ore> * 2).setChance(0.0909)
        .addIngredient(<ancientspellcraft:devoritium_ore> * 2).setChance(0.091)
)
 
.setMaxThreads(1)
.addRecipeTooltip("§7星核：§6须弥星核 §7→ §f口袋维度矿石（巫术学 / 古代咒法）")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_jnljl");
})
.build();
counter += 1;
