#loader crafttweaker reloadable

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;



RecipeBuilder.newBuilder("zwwzzh1", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:rotten_flesh>)
	.addItemOutput(<minecraft:leather>)
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("zwwzzh2", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:flint>)
	.addItemOutput(<minecraft:gunpowder>)
    .setMaxThreads(1)
    .build();
	
RecipeBuilder.newBuilder("zwwzzh3", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 500)
    .addItemInput(<minecraft:ghast_tear>)
	.addItemOutput(<minecraft:ender_pearl>)
    .setMaxThreads(1)
    .build();
	
RecipeBuilder.newBuilder("zwwzzh4", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:redstone>)
	.addItemOutput(<minecraft:glowstone_dust>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh5", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:glowstone_dust>)
	.addItemOutput(<minecraft:redstone>)
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("zwwzzh6", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 10)
    .addItemInput(<minecraft:iron_ingot>)
	.addItemOutput(<botania:manaresource>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh7", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 90)
    .addItemInput(<minecraft:iron_block>)
	.addItemOutput(<botania:storage>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh8", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 5)
    .addItemInput(<minecraft:ender_pearl>)
	.addItemOutput(<botania:manaresource:1>)
    .setMaxThreads(1)
    .build();
	
RecipeBuilder.newBuilder("zwwzzh9", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 20)
    .addItemInput(<minecraft:diamond>)
	.addItemOutput(<botania:manaresource:2>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh10", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 180)
    .addItemInput(<minecraft:diamond_block>)
	.addItemOutput(<botania:storage:3>)
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("zwwzzh11", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:gunpowder>)
	.addItemOutput(<botania:manaresource:23>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh12", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:sugar>)
	.addItemOutput(<botania:manaresource:23>)
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("zwwzzh14", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:quartz>)
	.addItemOutput(<botania:quartz:1>)
    .setMaxThreads(1)
    .build();

RecipeBuilder.newBuilder("zwwzzh15", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 2)
    .addItemInput(<minecraft:glass>)
	.addItemOutput(<botania:managlass>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh16", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 5)
    .addItemInput(<minecraft:string>)
	.addItemOutput(<botania:manaresource:16>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh17", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 20)
    .addItemInput(<minecraft:coal>)
	.addItemOutput(<extrabotany:nightmarefuel>)
    .setMaxThreads(1)
    .build();
RecipeBuilder.newBuilder("zwwzzh18", "zwwzzh", 1)
    .addFluidInput(<liquid:fluidedmana> * 100)
    .addItemInput(<extrabotany:nightmarefuel>)
	.addItemOutput(<extrabotany:material>)
    .setMaxThreads(1)
    .build();
