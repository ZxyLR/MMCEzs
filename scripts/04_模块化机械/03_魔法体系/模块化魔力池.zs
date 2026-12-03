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
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.SmartInterfaceType;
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
import mods.botania.ManaInfusion;

//集成控制器
recipes.remove(<modularmachinery:lx_mlc_factory_controller>);
recipes.addShaped("verx_r_903_1", <modularmachinery:lx_mlc_factory_controller> * 1, [[<modularmachinery:lx_mlc_controller>, <contenttweaker:meng_kp1>, null], [null, null, null],[null, null, null]]);

// ===================== 模块化魔力池控制器 =====================

RecipeBuilder.newBuilder("zwfwjt_mlc_controller", "zwfwjt", 200)
    .addFluidInput(<liquid:fluidedmana> * 50000)
    .addItemInput(<contenttweaker:seven_sin_crystal>*4)            
    .addItemInput(<botania:rune:9>*16)           
    .addItemInput(<contenttweaker:dlb4>*4)            // 傲慢符文
    .addItemInput(<extrabotany:blockorichalcos>)     // 奥利哈刚锭
    .addItemInput(<contenttweaker:meng_ny1>)    // 模块化核心
    .addItemOutput(<modularmachinery:lx_mlc_controller>)
    .setMaxThreads(1)
    .build();

static MACHINE as string = "lx_mlc";          //机器ID
static counter as int = 0;




function manaToMb(costmana as int) as int {
    return max(1, costmana / 100);
}

function modeName(mode as int) as string {
    if (mode == 2) {
        return "§9炼金";
    }
    if (mode == 3) {
        return "§9炼造";
    }
    if (mode == 4) {
        return "§9次元";
    }
    return "§9普通";
}

MachineModifier.setMaxThreads(MACHINE, 1);

// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_mlc", "vxp_lx_mlc", "MLCparallelUpgrades", 512, 1, 2048, "模块化魔力池");

// ===================== 模式接口 =====================
MachineModifier.addSmartInterfaceType(MACHINE, SmartInterfaceType.create("mode", 1)
    .setHeaderInfo("§9调整魔力池工作模式")
    .setValueInfo("当前: §a%.0f")
    .setFooterInfo("§91 普通   2 炼金   3 炼造   4 次元")
);

MMEvents.onMachinePostTick(MACHINE, function (event as MachineTickEvent) {
    val ctrl = event.controller;
    // [性能补丁 2026-11] 原来每 tick 无条件走一遍 NBT->IData 深转 + 无条件写回（=每 tick 两次
    //   整棵深拷贝 + 一个 markDirty 任务），空转机器也照跑。mode 只是智能接口上的一个旋钮，
    //   1 秒同步一次、且只在值真的变化时才写回，玩家完全无感。
    if (ctrl.world.remote) { return; }
    if (ctrl.ticksExisted % 20 != 0) { return; }
    val data = ctrl.customData;
    val map = data.asMap();

    val nullable = ctrl.getSmartInterfaceData("mode");
    var mode = isNull(nullable) ? 1 : nullable.value;
    if (mode < 1 || mode > 4) {
        mode = 1;
        if (!isNull(nullable)) {
            nullable.value = 1;
        }
    }
    // 值没变就不写回：写回 = 一次整棵 IData->NBT 深拷贝 + markNoUpdateSync
    val lastMode = isNull(map["mode"]) ? 0 : map["mode"].asInt();
    if (lastMode != (mode as int)) {
        map["mode"] = mode;
        ctrl.customData = data;
    }
});

// ===================== GUI =====================
MMEvents.onControllerGUIRender(MACHINE, function(e as ControllerGUIRenderEvent) {
    val map = e.controller.customData.asMap();
    val mode = (isNull(map["mode"]) ? 1 : map["mode"]) as int;
    var info as string[] = [
        "§8╔══════ §9✦ 大 型 魔 力 池 ✦§8 ══════╗",
        "§4 ⋙ 当前模式⇛ §a" + mode + " " + modeName(mode) + " §c✬"
    ];
    e.extraInfo = verxLib.appendDiagAndTorchHud(verxParallel.appendHud(info, e.controller, "lx_mlc"), e.controller, true);
});

// ============================================================
// 模式 1：普通
// ============================================================
function mp_recipe(reqMode as int, input as IIngredient, output as IIngredient, costmana as int) {
    val mb = manaToMb(costmana);
    RecipeBuilder.newBuilder("manapool_recipe_" + counter, MACHINE, 20)
        .addItemInputs(input)
        .addFluidInput(<liquid:fluidedmana> * mb)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val curMode = D(event.controller.customData).getInt("mode", 1);
            if (curMode != reqMode) {
                event.setFailed("模式不匹配：需 §a" + reqMode + "§f，当前 §c" + curMode);
                return;
            }
            verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
        })
        .addOutput(output)
        .addRecipeTooltip("§6配方消耗液态魔力：§b" + mb + "§6 mB")
        .addRecipeTooltip("§9仅在模式 §a1§9（普通）下生效")
        .setMaxThreads(1)
        .build();
    counter += 1;
}

mp_recipe(1, <minecraft:iron_ingot>, <botania:manaresource>, 30000);
mp_recipe(1, <minecraft:diamond>, <botania:manaresource:2>, 100000);
mp_recipe(1, <minecraft:redstone>, <botania:manaresource:23>, 5000);
mp_recipe(1, <minecraft:glowstone_dust>, <botania:manaresource:23>, 5000);
mp_recipe(1, <minecraft:quartz>, <botania:quartz:1>, 2500);
mp_recipe(1, <minecraft:ender_pearl>, <botania:manaresource:1>, 60000);
mp_recipe(1, <minecraft:iron_block>, <botania:storage>, 270000);
mp_recipe(1, <minecraft:diamond_block>, <botania:storage:3>, 900000);
mp_recipe(1, <minecraft:gunpowder>, <botania:manaresource:23>, 5000);
mp_recipe(1, <minecraft:tallgrass:1>, <botania:grassseeds>, 25000);
mp_recipe(1, <minecraft:deadbush>, <botania:grassseeds:1>, 25000);
mp_recipe(1, <ore:listAllmushroom>, <botania:grassseeds:2>, 25000);
mp_recipe(1, <minecraft:potato>, <botania:tinypotato>, 10);
mp_recipe(1, <minecraft:glass>, <botania:managlass>, 1500);
mp_recipe(1, <minecraft:string>, <botania:manaresource:16>, 12500);
mp_recipe(1, <minecraft:coal>, <extrabotany:nightmarefuel>, 20000);
mp_recipe(1, <minecraft:cooked_chicken>, <extrabotany:friedchicken>, 6000);
mp_recipe(1, <minecraft:cookie>, <botania:manacookie>, 200000);

// ============================================================
// 模式 2：炼金
// ============================================================
function lj_mp_recipe(reqMode as int, input as IIngredient, output as IIngredient, costmana as int) {
    val mb = manaToMb(costmana);
    RecipeBuilder.newBuilder("lj_manapool_recipe_" + counter, MACHINE, 20)
        .addItemInputs(input.items)
        .addFluidInput(<liquid:fluidedmana> * mb)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val curMode = D(event.controller.customData).getInt("mode", 1);
            if (curMode != reqMode) {
                event.setFailed("模式不匹配：需 §a" + reqMode + "§f，当前 §c" + curMode);
                return;
            }
            verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
        })
        .addOutput(output)
        .addRecipeTooltip("§6配方消耗液态魔力：§b" + mb + "§6 mB")
        .addRecipeTooltip("§9仅在模式 §a2§9（炼金）下生效")
        .setMaxThreads(1)
        .build();
    counter += 1;
}

lj_mp_recipe(2, <minecraft:rotten_flesh>, <minecraft:leather>, 6000);
lj_mp_recipe(2, <minecraft:glowstone>, <minecraft:glowstone_dust> * 4, 250);
lj_mp_recipe(2, <minecraft:snow>, <minecraft:ice>, 22500);
lj_mp_recipe(2, <minecraft:blaze_rod>, <minecraft:nether_wart>, 40000);
lj_mp_recipe(2, <minecraft:gunpowder>, <minecraft:flint>, 2000);
lj_mp_recipe(2, <minecraft:writable_book>, <minecraft:name_tag>, 160000);
lj_mp_recipe(2, <minecraft:cactus>, <minecraft:slime_ball>, 12000);
lj_mp_recipe(2, <minecraft:slime_ball>, <minecraft:cactus>, 12000);
lj_mp_recipe(2, <minecraft:ghast_tear>, <minecraft:ender_pearl>, 280000);
lj_mp_recipe(2, <minecraft:redstone>, <minecraft:glowstone_dust>, 3000);
lj_mp_recipe(2, <minecraft:glowstone_dust>, <minecraft:redstone>, 3000);
lj_mp_recipe(2, <minecraft:chorus_fruit_popped>, <minecraft:chorus_flower>, 100000);
lj_mp_recipe(2, <minecraft:wool:*>, <minecraft:string>, 1000);
lj_mp_recipe(2, <minecraft:clay>, <minecraft:clay_ball> * 4, 1000);
lj_mp_recipe(2, <minecraft:cobblestone>, <minecraft:sand>, 1000);

// ============================================================
// 模式 3：炼造（输入不消耗，产出 x2）
// ============================================================
function lz_mp_recipe(reqMode as int, input as IIngredient, output as IIngredient, costmana as int) {
    val mb = manaToMb(costmana);
    RecipeBuilder.newBuilder("lz_manapool_recipe_" + counter, MACHINE, 20)
        .addItemInputs(input).setChance(0)
        .addFluidInput(<liquid:fluidedmana> * mb)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val curMode = D(event.controller.customData).getInt("mode", 1);
            if (curMode != reqMode) {
                event.setFailed("模式不匹配：需 §a" + reqMode + "§f，当前 §c" + curMode);
                return;
            }
            verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
        })
        .addOutput(output * 2)
        .addRecipeTooltip("§9并行数取决于输入数量")
        .addRecipeTooltip("§6配方消耗液态魔力：§b" + mb + "§6 mB")
        .addRecipeTooltip("§9仅在模式 §a3§9（炼造）下生效")
        .setMaxThreads(1)
        .build();
    counter += 1;
}

lz_mp_recipe(3, <minecraft:redstone>, <minecraft:redstone>, 25000);
lz_mp_recipe(3, <minecraft:glowstone_dust>, <minecraft:glowstone_dust>, 25000);
lz_mp_recipe(3, <minecraft:quartz>, <minecraft:quartz>, 12500);
lz_mp_recipe(3, <minecraft:coal>, <minecraft:coal>, 10500);
lz_mp_recipe(3, <minecraft:snowball>, <minecraft:snowball>, 1000);
lz_mp_recipe(3, <minecraft:netherrack>, <minecraft:netherrack>, 1000);
lz_mp_recipe(3, <minecraft:soul_sand>, <minecraft:soul_sand>, 7500);
lz_mp_recipe(3, <minecraft:gravel>, <minecraft:gravel>, 3600);
lz_mp_recipe(3, <minecraft:leaves>, <minecraft:leaves>, 10000);
lz_mp_recipe(3, <minecraft:tallgrass:1>, <minecraft:tallgrass:1>, 4000);

// ============================================================
// 模式 4：次元
// ============================================================
function cy_mp_recipe(reqMode as int, input as IIngredient, output as IIngredient, costmana as int) {
    val mb = manaToMb(costmana);
    RecipeBuilder.newBuilder("cy_manapool_recipe_" + counter, MACHINE, 20)
        .addItemInputs(input)
        .addFluidInput(<liquid:fluidedmana> * mb)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val curMode = D(event.controller.customData).getInt("mode", 1);
            if (curMode != reqMode) {
                event.setFailed("模式不匹配：需 §a" + reqMode + "§f，当前 §c" + curMode);
                return;
            }
            verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
        })
        .addOutput(output)
        .addRecipeTooltip("§6配方消耗液态魔力：§b" + mb + "§6 mB")
        .addRecipeTooltip("§9仅在模式 §a4§9（次元）下生效")
        .setMaxThreads(1)
        .build();
    counter += 1;
}

cy_mp_recipe(4, <minecraft:diamond>, <minecraft:ender_pearl>, 2000000);
cy_mp_recipe(4, <minecraft:diamond_horse_armor>, <minecraft:shulker_shell>, 2000000);
cy_mp_recipe(4, <minecraft:apple>, <minecraft:chorus_fruit>, 2000);
cy_mp_recipe(4, <minecraft:stone>, <minecraft:end_stone>, 2000);
cy_mp_recipe(4, <minecraft:cobblestone>, <minecraft:netherrack>, 2000);
cy_mp_recipe(4, <minecraft:sand>, <minecraft:soul_sand>, 2000);
cy_mp_recipe(4, <minecraft:iron_ore>, <minecraft:quartz_ore>, 2000);
cy_mp_recipe(4, <minecraft:blaze_rod>, <minecraft:blaze_rod>, 200000);
cy_mp_recipe(4, <minecraft:nether_star>, <minecraft:totem_of_undying>, 5000000);
cy_mp_recipe(4, <extrabotany:flyingboat:1>, <minecraft:elytra>, 5000000);

	
//草
RecipeBuilder.newBuilder("mlc" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 1)  
.addInput(<minecraft:deadbush>)
.addInput(<botania:alchemycatalyst>).setChance(0).setParallelizeUnaffected(true)
.addOutput(<minecraft:tallgrass:1>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
})
.build();
counter += 1;
//10,000	
RecipeBuilder.newBuilder("mlc" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 1)  
.addInput(<botanianeedsit:mana_capacitor_manasteel:1>)
.addOutput(<botanianeedsit:mana_capacitor_manasteel>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
})
.build();
counter += 1;
<botanianeedsit:mana_capacitor_manasteel>.addTooltip("§a获取渠道: §b魔力池灌注");
//140,000
RecipeBuilder.newBuilder("mlc" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 1)  
.addInput(<botanianeedsit:mana_capacitor_elementium:1>)
.addOutput(<botanianeedsit:mana_capacitor_elementium>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
})
.build();
counter += 1;
<botanianeedsit:mana_capacitor_elementium>.addTooltip("§a获取渠道: §b魔力池灌注");
//1,560,000
RecipeBuilder.newBuilder("mlc" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 10)  
.addInput(<botanianeedsit:mana_capacitor_terrasteel:1>)
.addOutput(<botanianeedsit:mana_capacitor_terrasteel>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
})
.build();
counter += 1;
<botanianeedsit:mana_capacitor_terrasteel>.addTooltip("§a获取渠道: §b魔力池灌注");
//16,240,000
RecipeBuilder.newBuilder("mlc" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 100)  
.addInput(<contenttweaker:cnbs2>)
.addOutput(<contenttweaker:ycnbs1>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
})
.build();
counter += 1;
<contenttweaker:ycnbs1>.addTooltip("§a获取渠道: §b魔力池灌注");
//164,960,000
RecipeBuilder.newBuilder("mlc" + counter, MACHINE, 100)
.addFluidPerTickInput(<liquid:fluidedmana> * 1000)  
.addInput(<contenttweaker:cnbs3>)
.addOutput(<contenttweaker:ycnbs2>)    
.setMaxThreads(1)  
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    verxParallel.sync(event.controller, event.activeRecipe, "lx_mlc");
})
.build();
counter += 1;
// 褪色宝石
recipes.remove(<contenttweaker:cnbs1>);
recipes.addShaped("verx_r_903_2", <contenttweaker:cnbs1> * 1, [[<biomesoplenty:terrestrial_artifact>, <biomesoplenty:terrestrial_artifact>, <biomesoplenty:terrestrial_artifact>], [<biomesoplenty:terrestrial_artifact>, <contenttweaker:nature_prayer_leaf>, <biomesoplenty:terrestrial_artifact>],[<biomesoplenty:terrestrial_artifact>, <biomesoplenty:terrestrial_artifact>, <biomesoplenty:terrestrial_artifact>]]);

zenClass ManaInfusionR{//新建一个zenClass，方便来写配方。
    zenConstructor(output as IItemStack,input as IItemStack,mana as int){
        // ModTweaker 的纯 ZenScript 接口，参数全是 CrT 类型，不需要任何原生强转。
        ManaInfusion.addInfusion(output,input,mana);//普通注入（无催化剂）
    }
}

// 需要催化剂时改用 ModTweaker 的另两个方法（同样 3 参：输出、输入、魔力）：
//   ManaInfusion.addAlchemy(<输出>,<输入>,魔力);      // 炼金催化剂（魔力池下方垫炼金催化剂）
//   ManaInfusion.addConjuration(<输出>,<输入>,魔力);  // 造物催化剂
// 例：ManaInfusion.addInfusion(<minecraft:diamond_block>, <botania:storage:3>, 1000);
ManaInfusionR(<contenttweaker:ycnbs1>,<contenttweaker:cnbs2>,1000000);

