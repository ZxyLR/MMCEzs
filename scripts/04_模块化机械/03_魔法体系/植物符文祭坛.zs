//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141


#loader crafttweaker reloadable

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;

//暗影锭
RecipeBuilder.newBuilder("zwfwjt1", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 200)
    .addItemInput(<botania:manaresource:7>)
	.addItemInput(<extrabotany:nightmarefuel>)
	.addItemInput(<extrabotany:nightmarefuel>)
	.addItemInput(<extrabotany:nightmarefuel>)
	.addItemInput(<extrabotany:gildedmashedpotato>)
	.addItemOutput(<extrabotany:material:5>)
	.setMaxThreads(1)
    .build();
//光子锭
RecipeBuilder.newBuilder("zwfwjt2", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 200)
    .addItemInput(<botania:manaresource:7>)
	.addItemInput(<extrabotany:material>)
	.addItemInput(<extrabotany:material>)
	.addItemInput(<extrabotany:material>)
	.addItemInput(<extrabotany:gildedmashedpotato>)
	.addItemOutput(<extrabotany:material:8>)
	.setMaxThreads(1)
    .build();
//镀金土豆泥
RecipeBuilder.newBuilder("zwfwjt3", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:potato>)
	.addItemInput(<minecraft:gold_ingot>)
	.addItemOutput(<extrabotany:gildedmashedpotato>)
	.setMaxThreads(1)
    .build();
//奥利哈刚锭
RecipeBuilder.newBuilder("zwfwjt4", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 10000)
	.addItemInput(<extrabotany:gildedmashedpotato>)
    .addItemInput(<extrabotany:material:3>)
	.addItemInput(<botania:manaresource:5>)
	.addItemInput(<botania:manaresource:5>)
	.addItemInput(<botania:manaresource:5>)
	.addItemInput(<botania:manaresource:5>)
	.addItemInput(<botania:manaresource:14>)
	.addItemInput(<botania:manaresource:14>)
	.addItemOutput(<extrabotany:material:1>)
	.setMaxThreads(1)
    .build();
//水之符文
RecipeBuilder.newBuilder("zwfwjt5", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource:23>)
	.addItemInput(<minecraft:fishing_rod>)
	.addItemInput(<minecraft:dye:15>)
	.addItemInput(<minecraft:reeds>)
	.addItemOutput(<botania:rune> * 2)
	.setMaxThreads(1)
    .build();
//地之符文
RecipeBuilder.newBuilder("zwfwjt6", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource:23>)
	.addItemInput(<minecraft:brown_mushroom>)
	.addItemInput(<minecraft:coal_block>)
	.addItemInput(<minecraft:stone>)
	.addItemOutput(<botania:rune:2> * 2)
	.setMaxThreads(1)
    .build();
//风之符文
RecipeBuilder.newBuilder("zwfwjt7", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource:23>)
	.addItemInput(<minecraft:string>)
	.addItemInput(<minecraft:feather>)
	.addItemInput(<minecraft:carpet>)
	.addItemOutput(<botania:rune:3> * 2)
	.setMaxThreads(1)
    .build();
//火之符文
RecipeBuilder.newBuilder("zwfwjt8", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource:23>)
	.addItemInput(<minecraft:nether_wart>)
	.addItemInput(<minecraft:netherbrick>)
	.addItemInput(<minecraft:gunpowder>)
	.addItemOutput(<botania:rune:1> * 2)
	.setMaxThreads(1)
    .build();

//春之符文
RecipeBuilder.newBuilder("zwfwjt13", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:rune>)
	.addItemInput(<botania:rune:1>)
	.addItemInput(<minecraft:wheat>)
	.addItemInput(<minecraft:sapling>)
	.addItemInput(<minecraft:sapling>)
	.addItemInput(<minecraft:sapling>)
	.addItemOutput(<botania:rune:4>)
	.setMaxThreads(1)
    .build();

//夏之符文
RecipeBuilder.newBuilder("zwfwjt9", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:rune:2>)
	.addItemInput(<botania:rune:3>)
	.addItemInput(<minecraft:melon>)
	.addItemInput(<minecraft:slime_ball>)
	.addItemInput(<minecraft:sand>)
	.addItemInput(<minecraft:sand>)
	.addItemOutput(<botania:rune:5>)
	.setMaxThreads(1)
    .build();

//秋之符文
RecipeBuilder.newBuilder("zwfwjt10", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:rune:1>)
	.addItemInput(<botania:rune:3>)
	.addItemInput(<minecraft:spider_eye>)
	.addItemInput(<minecraft:leaves>)
	.addItemInput(<minecraft:leaves>)
	.addItemInput(<minecraft:leaves>)
	.addItemOutput(<botania:rune:6>)
	.setMaxThreads(1)
    .build();

//冬之符文
RecipeBuilder.newBuilder("zwfwjt11", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 80)
    .addItemInput(<botania:rune>)
	.addItemInput(<botania:rune:2>)
	.addItemInput(<minecraft:cake>)
	.addItemInput(<minecraft:wool>)
	.addItemInput(<minecraft:snow>)
	.addItemInput(<minecraft:snow>)
	.addItemOutput(<botania:rune:7>)
	.setMaxThreads(1)
    .build();

//魔力符文
RecipeBuilder.newBuilder("zwfwjt12", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:manaresource:1>)
	.addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource>)
	.addItemInput(<botania:manaresource>)
	.addItemOutput(<botania:rune:8>)
	.setMaxThreads(1)
    .build();

//欲望符文
RecipeBuilder.newBuilder("zwfwjt14", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune:3>)
	.addItemInput(<botania:rune:5>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:9>)
	.setMaxThreads(1)
    .build();

//暴食符文
RecipeBuilder.newBuilder("zwfwjt15", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune:1>)
	.addItemInput(<botania:rune:7>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:10>)
	.setMaxThreads(1)
    .build();

//贪婪符文
RecipeBuilder.newBuilder("zwfwjt16", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune>)
	.addItemInput(<botania:rune:4>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:11>)
	.setMaxThreads(1)
    .build();

//懒惰符文
RecipeBuilder.newBuilder("zwfwjt17", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune:3>)
	.addItemInput(<botania:rune:6>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:12>)
	.setMaxThreads(1)
    .build();

//暴怒符文
RecipeBuilder.newBuilder("zwfwjt18", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune:2>)
	.addItemInput(<botania:rune:7>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:13>)
	.setMaxThreads(1)
    .build();

//嫉妒符文
RecipeBuilder.newBuilder("zwfwjt19", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune>)
	.addItemInput(<botania:rune:7>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:14>)
	.setMaxThreads(1)
    .build();

//傲慢符文
RecipeBuilder.newBuilder("zwfwjt20", "zwfwjt", 5)
    .addFluidInput(<liquid:fluidedmana> * 50)
    .addItemInput(<botania:rune:1>)
	.addItemInput(<botania:rune:5>)
	.addItemInput(<botania:manaresource:2> * 2)
	.addItemOutput(<botania:rune:15>)
	.setMaxThreads(1)
    .build();


