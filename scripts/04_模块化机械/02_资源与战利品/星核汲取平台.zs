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



val MACHINE = "lx_xhjqpt";          //机器ID
var counter = 0;

//接入 HyperNet 网络：注册节点类型 + 加入支持白名单，并自动为控制器挂上
//「HyperNet 代理网络」GUI 面板（网络状态 / 总算力消耗·产出 / 本机算力消耗）
HyperNetHelper.proxyMachineForHyperNet(MACHINE);

//【星核链路 · 第 2 环】外星坐标 -> 未知星核物质
//HyperNet 研究门槛：研究未解锁 / 机器未接入网络时，本配方不会启动
//算力占用：每 tick 消耗 8.0 × 并行数 TFLoPS（不足则配方暂停，不失败）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 200)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(8.0F)
.addEnergyPerTickInput(40960)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 50)
.addItemInput(<contenttweaker:zw6>)
.addItemOutput(<contenttweaker:bs5>)
.setMaxThreads(1)
.build();
counter += 1;

// 近地信标 → 蓝星核（对应匠魂本体矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item208>)
.addItemOutput(<contenttweaker:item72>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b近地信标 §7→ §9蓝星核")
.build();
counter += 1;

// 熔狱信标 → 熔狱星核（对应 TAIGA 矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item207>)
.addItemOutput(<contenttweaker:bs2>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b熔狱信标 §7→ §c熔狱星核")
.build();
counter += 1;

// 穹末信标 → 穹末星核（对应斩无不断矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item206>)
.addItemOutput(<contenttweaker:bs6>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b穹末信标 §7→ §5穹末星核")
.build();
counter += 1;

// 暮光信标 → 暮光星核（对应巫术学 + 古代咒法矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item205>)
 
.addItemOutput(<contenttweaker:item71>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b暮光信标 §7→ §d暮光星核")
.build();
counter += 1;

// 精灵信标 → 精灵星核（对应神话植物学矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item204>)
 
.addItemOutput(<contenttweaker:item73>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b精灵信标 §7→ §a精灵星核")
.build();
counter += 1;

// 堙虚信标 → 堙墟星核（对应更多匠魂材料矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item203>)
.addItemOutput(<contenttweaker:bs3>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b堙虚信标 §7→ §8堙墟星核")
.build();
counter += 1;

// 须弥信标 → 须弥星核（对应 Sakura 矿石组）
RecipeBuilder.newBuilder("lx_xhjqpt" + counter, MACHINE, 500)
.requireResearch("Research_XHJQPT")
.requireComputationPoint(16.0F)
.addEnergyPerTickInput(102400)
.addFluidPerTickInput(<liquid:dlbsky_liquid> * 100)
.addItemInput(<contenttweaker:item202>)
 
.addItemOutput(<contenttweaker:item70>)
.setMaxThreads(1)
.addRecipeTooltip("§7汲取：§b须弥信标 §7→ §6须弥星核")
.build();
counter += 1;


