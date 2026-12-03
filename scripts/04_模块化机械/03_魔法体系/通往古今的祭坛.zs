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

// ===================== 通往古今的祭坛（twgjdjt）配方 =====================
// 通用：耗时 240 ticks（12秒），输入液态魔力 1000mB（10万mana），无能量消耗
// 选择性催化剂：诗之蜜酒（不消耗、不受并行影响）
//   效果：时间 ×0.5、液态魔力 ×0.75

MachineModifier.setMaxThreads("twgjdjt", 20);

// ---------- 配方1：梦之木 → 勒贝斯隆木 ----------
RecipeBuilder.newBuilder("twgjdjt_1", "twgjdjt", 240)
    .addItemInput(<botania:dreamwood> * 7)
    .addFluidInput(<liquid:fluidedmana> * 1000)
    .addItemOutput(<advanced_botany:blocklebethron> * 1)
    .addCatalystInput(<mythicbotany:kvasir_mead>,
        ["时间减少50%", "魔力消耗减少25%"],
        [
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:fluid", "input", 0.75, 1, false).build()
        ])
        .setChance(0).setParallelizeUnaffected(true)
    .build();

// ---------- 配方2：火花 → 超导火花 ----------
RecipeBuilder.newBuilder("twgjdjt_2", "twgjdjt", 240)
    .addItemInput(<botania:spark> * 9)
    .addFluidInput(<liquid:fluidedmana> * 1000)
    .addItemOutput(<advanced_botany:itemadvancedspark> * 1)
    .addCatalystInput(<mythicbotany:kvasir_mead>,
        ["时间减少50%", "魔力消耗减少25%"],
        [
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:fluid", "input", 0.75, 1, false).build()
        ])
        .setChance(0).setParallelizeUnaffected(true)
    .build();

// ---------- 配方3：空气 → 空气23333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333 ----------
RecipeBuilder.newBuilder("twgjdjt_3", "twgjdjt", 240)
    .addItemInput(<botania:manaresource:15> * 4)
    .addFluidInput(<liquid:fluidedmana> * 1000)
    .addItemOutput(<advanced_botany:itemabresource:3> * 3)
    .addCatalystInput(<mythicbotany:kvasir_mead>,
        ["时间减少50%", "魔力消耗减少25%"],
        [
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:fluid", "input", 0.75, 1, false).build()
        ])
        .setChance(0).setParallelizeUnaffected(true)
    .build();

// ---------- 配方4：漏斗 → 工程漏斗 ----------
RecipeBuilder.newBuilder("twgjdjt_4", "twgjdjt", 240)
    .addItemInput(<minecraft:hopper> * 4)
    .addFluidInput(<liquid:fluidedmana> * 1000)
    .addItemOutput(<advanced_botany:blockengineerhopper> * 1)
    .addCatalystInput(<mythicbotany:kvasir_mead>,
        ["时间减少50%", "魔力消耗减少25%"],
        [
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:fluid", "input", 0.75, 1, false).build()
        ])
        .setChance(0).setParallelizeUnaffected(true)
    .build();

// ---------- 配方5：命运板 → 命运板:1 ----------
RecipeBuilder.newBuilder("twgjdjt_5", "twgjdjt", 240)
    .addItemInput(<advanced_botany:blockboardfate> * 2)
    .addFluidInput(<liquid:fluidedmana> * 1000)
    .addItemOutput(<advanced_botany:blockboardfate:1> * 1)
    .addCatalystInput(<mythicbotany:kvasir_mead>,
        ["时间减少50%", "魔力消耗减少25%"],
        [
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:fluid", "input", 0.75, 1, false).build()
        ])
        .setChance(0).setParallelizeUnaffected(true)
    .build();

// ---------- 配方6：淡蓝色神秘花 → 高级资源:4 ----------
RecipeBuilder.newBuilder("twgjdjt_6", "twgjdjt", 240)
    .addItemInput(<botania:flower> * 3)
    .addFluidInput(<liquid:fluidedmana> * 1000)
    .addItemOutput(<advanced_botany:itemabresource:4> * 1)
    .addCatalystInput(<mythicbotany:kvasir_mead>,
        ["时间减少50%", "魔力消耗减少25%"],
        [
            RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build(),
            RecipeModifierBuilder.create("modularmachinery:fluid", "input", 0.75, 1, false).build()
        ])
        .setChance(0).setParallelizeUnaffected(true)
    .build();


// ---------- 工作台：命运板:1（中）+ 灵宝块（四边）+ 七罪源晶（四角） → 阿赖耶识立方体 ----------
recipes.addShaped("verx_r_4_1", <contenttweaker:lf1>, [
    [<contenttweaker:seven_sin_crystal>, <contenttweaker:lbk>, <contenttweaker:seven_sin_crystal>],
    [<contenttweaker:lbk>, <advanced_botany:blockboardfate:1>, <contenttweaker:lbk>],
    [<contenttweaker:seven_sin_crystal>, <contenttweaker:lbk>, <contenttweaker:seven_sin_crystal>]
]);

recipes.addShaped("verx_r_4_2", <modularmachinery:twgjdjt_controller>, [
    [<botania:elfglass>, <botania:floatingspecialflower>.withTag({type: "ancientAlphirine"}), <botania:elfglass>],
    [<botania:elfglass>, <contenttweaker:meng_hexin>, <botania:elfglass>],
    [<botania:elfglass>, <botania:storage:1>, <botania:elfglass>]
]);