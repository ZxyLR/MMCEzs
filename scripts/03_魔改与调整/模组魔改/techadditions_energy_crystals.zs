#loader crafttweaker

import crafttweaker.item.IIngredient;
import moretweaker.draconicevolution.FusionCrafting;

// 混沌级：神龙水晶作聚合核心。八个混沌注入器，每个 12,800,000 RF。
val chaosIngredients as IIngredient[] = [
    <draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>,
    <draconicevolution:chaos_shard>, <draconicevolution:chaos_shard>,
    <draconicevolution:draconic_ingot>, <draconicevolution:draconic_ingot>,
    <draconicevolution:draconic_ingot>, <draconicevolution:draconic_ingot>
];
FusionCrafting.add(<techadditions:energy_crystal_pro:0>, <draconicevolution:energy_crystal:2>, FusionCrafting.CHAOTIC, 102400000, chaosIngredients);
FusionCrafting.add(<techadditions:energy_crystal_pro:3>, <draconicevolution:energy_crystal:5>, FusionCrafting.CHAOTIC, 102400000, chaosIngredients);
FusionCrafting.add(<techadditions:energy_crystal_pro:6>, <draconicevolution:energy_crystal:8>, FusionCrafting.CHAOTIC, 102400000, chaosIngredients);

// 星核级：混沌级水晶作聚合核心。八个混沌注入器，每个 64,000,000 RF。
val stellarIngredients as IIngredient[] = [
    <contenttweaker:bs9>,
    <contenttweaker:star_limpid_ingot>, <contenttweaker:star_limpid_ingot>,
    <contenttweaker:star_limpid_shard>, <contenttweaker:star_limpid_shard>, <contenttweaker:star_limpid_shard>,
    <draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>
];
FusionCrafting.add(<techadditions:energy_crystal_pro:1>, <techadditions:energy_crystal_pro:0>, FusionCrafting.CHAOTIC, 512000000, stellarIngredients);
FusionCrafting.add(<techadditions:energy_crystal_pro:4>, <techadditions:energy_crystal_pro:3>, FusionCrafting.CHAOTIC, 512000000, stellarIngredients);
FusionCrafting.add(<techadditions:energy_crystal_pro:7>, <techadditions:energy_crystal_pro:6>, FusionCrafting.CHAOTIC, 512000000, stellarIngredients);

// 寰宇级：星核级水晶作聚合核心。八个混沌注入器，每个 256,000,000 RF。
val cosmicIngredients as IIngredient[] = [
    <contenttweaker:hx1>,
    <avaritia:resource:5>, <avaritia:resource:5>,
    <avaritia:resource:6>, <avaritia:resource:6>,
    <contenttweaker:star_limpid_ingot>, <contenttweaker:star_limpid_ingot>, <contenttweaker:star_limpid_ingot>
];
FusionCrafting.add(<techadditions:energy_crystal_pro:2>, <techadditions:energy_crystal_pro:1>, FusionCrafting.CHAOTIC, 2048000000, cosmicIngredients);
FusionCrafting.add(<techadditions:energy_crystal_pro:5>, <techadditions:energy_crystal_pro:4>, FusionCrafting.CHAOTIC, 2048000000, cosmicIngredients);
FusionCrafting.add(<techadditions:energy_crystal_pro:8>, <techadditions:energy_crystal_pro:7>, FusionCrafting.CHAOTIC, 2048000000, cosmicIngredients);
