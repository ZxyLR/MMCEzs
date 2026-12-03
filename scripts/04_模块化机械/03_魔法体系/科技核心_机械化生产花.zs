#loader crafttweaker reloadable
// 科技核心多模块
// 结构 JSON: config/modularmachinery/machinery/科技核心/

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;

// ============================================================
// [植魔]机械化生产花 (shengchanhua) —— 功能花催化产液态魔力
// ============================================================
<ore:techcore_gourmaryllis_food>.add(<minecraft:cooked_beef>);
<ore:techcore_gourmaryllis_food>.add(<minecraft:cooked_porkchop>);
<ore:techcore_gourmaryllis_food>.add(<minecraft:cooked_mutton>);
<ore:techcore_gourmaryllis_food>.add(<minecraft:pumpkin_pie>);


RecipeBuilder.newBuilder("techcore_shengchanhua_1", "shengchanhua", 200)
.addFluidInput(<liquid:water> * 2000)
.addFluidOutput(<liquid:fluidedmana> * 30)
.addItemInput(<botania:specialflower>.withTag({type: "hydroangeas"})*32).setChance(0)
.build();

//炽玫控制器
RecipeBuilder.newBuilder("techcore_shengchanhua_2", "shengchanhua", 200)
.addFluidInput(<liquid:lava> * 2000)
.addFluidOutput(<liquid:fluidedmana> * 50)
.addItemInput(<botania:specialflower>.withTag({type: "thermalily"})*32).setChance(0)
.build();

//咀叶花
RecipeBuilder.newBuilder("techcore_shengchanhua_4", "shengchanhua", 200)
.addItemInput(<ore:treeLeaves> * 64)
.addItemInput(<ore:treeLeaves> * 64)
.addFluidOutput(<liquid:fluidedmana> * 50)
.addItemInput(<botania:specialflower>.withTag({type: "munchdew"})*10).setChance(0)
.build();

//星能控制器
RecipeBuilder.newBuilder("techcore_shengchanhua_5", "shengchanhua", 400)
.addFluidInput(<liquid:astralsorcery.liquidstarlight>* 1000)
.addFluidOutput(<liquid:fluidedmana> * 50)
.build();

//火红控制器
RecipeBuilder.newBuilder("techcore_shengchanhua_6", "shengchanhua", 200)
.addItemInput(<minecraft:coal_block> * 64)
.addFluidOutput(<liquid:fluidedmana> * 75)
.addItemInput(<botania:specialflower>.withTag({type: "endoflame"})*32).setChance(0)
.build();

//永恒魔力池催化配方
RecipeBuilder.newBuilder("techcore_shengchanhua_8", "shengchanhua", 20)
.addItemInput(<botania:pool:1>).setChance(0)
.addFluidOutput(<liquid:fluidedmana> * 100)
.build();

//阿卡纳蔷薇：5000 mB 液态经验 = 250 点经验
RecipeBuilder.newBuilder("techcore_shengchanhua_9", "shengchanhua", 200)
.addItemInput(<botania:specialflower>.withTag({type: "arcanerose"}) * 10).setChance(0)
.addFluidInput(<liquid:xpjuice> * 5000)
.addFluidOutput(<liquid:fluidedmana> * 50)
.build();

//叮当舞花与矿车催化配方
RecipeBuilder.newBuilder("techcore_shengchanhua_10", "shengchanhua", 400)
.addItemInput(<botania:specialflower>.withTag({type: "tinkle"}) * 32).setChance(0)
.addItemInput(<minecraft:minecart>).setChance(0)
.addFluidOutput(<liquid:fluidedmana> * 10)
.build();

//贪食花与需要元始珍珠制作的奥术蛋糕催化配方
RecipeBuilder.newBuilder("techcore_shengchanhua_11", "shengchanhua", 200)
.addItemInput(<botania:specialflower>.withTag({type: "kekimurus"}) * 10).setChance(0)
.addItemInput(<thaumadditions:cake>).setChance(0)
.addFluidOutput(<liquid:fluidedmana> * 50)
.build();

//雪绒花配方
RecipeBuilder.newBuilder("techcore_shengchanhua_12", "shengchanhua", 200)
.addItemInput(<botania:specialflower>.withTag({type: "edelweiss"}) * 10).setChance(0)
.addItemInput(<minecraft:snow> * 64)
.addItemInput(<minecraft:pumpkin> * 32)
.addFluidOutput(<liquid:fluidedmana> * 45)
.build();

//彼方兰配方：牛排、熟猪排、熟羊肉、南瓜派任选一种，共消耗10个
RecipeBuilder.newBuilder("techcore_shengchanhua_13", "shengchanhua", 200)
.addItemInput(<botania:specialflower>.withTag({type: "gourmaryllis"}) * 10).setChance(0)
.addItemInput(<ore:techcore_gourmaryllis_food> * 10)
.addFluidOutput(<liquid:fluidedmana> * 45)
.build();

// 控制器本体（星辉合成台 - 发现祭坛）
mods.astralsorcery.Altar.addDiscoveryAltarRecipe("techcore_shaped/internal/altar/shengchanhua_controller", <modularmachinery:shengchanhua_controller>, 200, 200, [
    <botania:petalblock:0>, <botania:petalblock:1>, <botania:petalblock:2>,
    <botania:petalblock:3>, <botania:altar>, <botania:petalblock:4>,
    <botania:petalblock:5>, <botania:petalblock:6>, <botania:petalblock:7>
]);
