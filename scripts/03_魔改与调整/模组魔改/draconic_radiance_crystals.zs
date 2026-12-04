#loader crafttweaker

import moretweaker.draconicevolution.FusionCrafting;

// 龙辉晶体：天辉晶体作聚合核心，使用飞龙级注入器。
FusionCrafting.add(<contenttweaker:xhsj7>, <contenttweaker:xhsj1>, FusionCrafting.WYVERN, 10240000, [
    <draconicevolution:dragon_heart>, <draconicevolution:wyvern_core>,
    <draconicevolution:draconic_core>, <draconicevolution:draconic_core>,
    <draconicevolution:draconium_ingot>, <draconicevolution:draconium_ingot>,
    <draconicevolution:draconium_ingot>, <draconicevolution:draconium_ingot>
]);

// 觉醒龙辉晶体：龙辉晶体作聚合核心，使用神龙级注入器。
FusionCrafting.add(<contenttweaker:xhsj8>, <contenttweaker:xhsj7>, FusionCrafting.DRACONIC, 102400000, [
    <contenttweaker:xhsj1>, <contenttweaker:xhsj1>,
    <draconicevolution:awakened_core>, <draconicevolution:awakened_core>,
    <contenttweaker:item182>, <contenttweaker:item182>,
    <contenttweaker:item182>, <contenttweaker:item182>
]);

// 混沌龙辉晶体：觉醒龙辉晶体作聚合核心，使用混沌级注入器。
val chaoticPolishingKit = <conarm:polishing_kit>.withTag({Material: "chaotic_metal"});
FusionCrafting.add(<contenttweaker:xhsj9>, <contenttweaker:xhsj8>, FusionCrafting.CHAOTIC, 1024000000, [
    chaoticPolishingKit, chaoticPolishingKit,
    chaoticPolishingKit, chaoticPolishingKit,
    <draconicevolution:chaotic_core>, <draconicevolution:chaotic_core>,
    <draconicevolution:chaos_shard>, <tconevo:metal:10>
]);
