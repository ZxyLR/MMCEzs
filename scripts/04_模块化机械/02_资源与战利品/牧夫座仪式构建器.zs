

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;


import mods.astralsorcery.Altar;


val ulteriaDesc as string[] = [
    "§3避役座(Ulteria)可以显著提高仪式构建的效率", "§e将生产的产物数量翻倍"
];
val ulteriaModifier as RecipeModifier[] = [
    RecipeModifierBuilder.create("modularmachinery:item", "output", 2.0F, 1, false).build(),
];

val horologiumDesc as string[] = [
    "§5时钟座(Horologium)可以显著加速仪式构建", "§5缩短仪式构建的耗时至原先的2/3"
];
val horologiumModifier as RecipeModifier[] = [
    RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.66F, 1, false).build(),
];
val charmBlackHoleModifier as RecipeModifier[] = [
    RecipeModifierBuilder.create("modularmachinery:item", "output", 3.0F, 1, true).build(),
    RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.2F, 1, false).build(),
];



//==============================牧夫座仪式构建器==============================
//控制器

//牧夫座造产物
RecipeBuilder.newBuilder("bootes_overworld", "bootes_ritual", 400)
    .addInput(<minecraft:diamond_sword>).setChance(0)
    .addInput(<liquid:astralsorcery.liquidstarlight> * 300)
    .addInput(<ore:cropCarrot> * 64)
    .addInput(<ore:cropPotato> * 64)
    .addInput(<ore:cropApple> * 64)
    .addOutput(<minecraft:pumpkin> * 4).setChance(0.95)
    .addOutput(<minecraft:melon> * 4).setChance(0.83)
    .addOutput(<minecraft:wheat> * 8).setChance(0.79)
    .addOutput(<minecraft:carrot> * 8).setChance(0.74)
    .addOutput(<minecraft:potato> * 8).setChance(0.82)
    .addOutput(<minecraft:red_mushroom> * 6).setChance(0.69)
    .addOutput(<minecraft:brown_mushroom> * 6).setChance(0.69)
    .addOutput(<minecraft:cactus> * 4).setChance(0.57)
    .addOutput(<minecraft:apple> * 16).setChance(0.86)
    .addOutput(<minecraft:beetroot> * 12).setChance(0.77)
    .addOutput(<futuremc:sweet_berries> * 24).setChance(0.49)
    .addOutput(<futuremc:bamboo> * 16).setChance(0.97)
    .build();

RecipeBuilder.newBuilder("bootes_weide", "bootes_ritual", 1000)
    .addInput(<liquid:astralsorcery.liquidstarlight> * 600).setChance(0.8)
    .addInput(<ore:cropCarrot> * 64)
    .addInput(<ore:cropPotato> * 64)
    .addInput(<ore:cropApple> * 64)
    .addOutput(<minecraft:rabbit> * 16).setChance(0.45)
    .addOutput(<minecraft:mutton> * 16).setChance(0.5)
    .addOutput(<twilightforest:raw_venison> * 16).setChance(0.37)
    .addOutput(<harvestcraft:turkeyrawitem> * 16).setChance(0.65)
    .addOutput(<minecraft:fish> * 32).setChance(0.57)
    .addOutput(<harvestcraft:duckrawitem> * 16).setChance(0.42)
    .addOutput(<minecraft:chicken> * 16).setChance(0.82)
    .addOutput(<avaritia:cosmic_meatballs> * 2).setChance(0.001)
    .build();
    
RecipeBuilder.newBuilder("bootes_nether", "bootes_ritual", 600)
    .addInput(<liquid:astralsorcery.liquidstarlight> * 350)
    .addInput(<ore:cropCarrot> * 64)
    .addInput(<ore:cropPotato> * 64)
    .addInput(<ore:cropApple> * 64)
    .addOutput(<minecraft:red_mushroom> * 16).setChance(0.79)
    .addOutput(<minecraft:brown_mushroom> * 16).setChance(0.79)
    .addOutput(<minecraft:nether_wart> * 24).setChance(0.63)
    .addOutput(<tconstruct:edible:3> * 16).setChance(0.8)
    .addOutput(<futuremc:wither_rose> * 8).setChance(0.45)
    .build();

RecipeBuilder.newBuilder("bootes_end", "bootes_ritual", 800)
    .addInput(<liquid:astralsorcery.liquidstarlight> * 400)
    .addInput(<ore:cropCarrot> * 64)
    .addInput(<ore:cropPotato> * 64)
    .addInput(<ore:cropApple> * 64)
    .addOutput(<minecraft:chorus_fruit> * 32).setChance(0.61)
    .addOutput(<minecraft:chorus_flower> * 8).setChance(0.42)
    .build();

RecipeBuilder.newBuilder("bootes_avaritia", "bootes_ritual", 1200)
    .addInput(<botania:specialflower>.withTag({type: "asgardandelion"}) * 4).setChance(0)
    .addInput(<avaritia:resource:4> * 8).setChance(0.8)
    .addInput(<liquid:astralsorcery.liquidstarlight> * 32000)
    .addInput(<ore:cropCarrot> * 16)
    .addInput(<ore:cropPotato> * 16)
    .addInput(<ore:cropApple> * 16)
    .addOutput(<avaritia:cosmic_meatballs> * 32).setChance(0.15)
    .addOutput(<avaritia:ultimate_stew> * 6).setChance(0.001)
    .build();

RecipeBuilder.newBuilder("bootes_pietime", "bootes_ritual", 12000)
    .addInput(<liquid:milk> * 8000)
    .addInput(<ore:cropCarrot> * 64)
    .addInput(<ore:cropPotato> * 64)
    .addInput(<ore:cropApple> * 64)
    .addOutput(<minecraft:pumpkin_pie> * 64)
    .addOutput(<harvestcraft:patreonpieitem> * 64)
    .addOutput(<harvestcraft:meatfeastpizzaitem> * 4).setChance(0.1)
    .build();
