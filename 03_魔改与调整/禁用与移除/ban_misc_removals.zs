#priority 50
import mods.tconstruct.Melting;
import mods.touhoulittlemaid.Altar;

// --- BAN/blade.zs ---
recipes.remove(<mets:craftrev_extra>);
recipes.remove(<mets:bloodrev_extra>);
recipes.remove(<extrabotany:spearsubspace>);
recipes.remove(<mets:electric_life_support_ring>);
recipes.remove(<mets:tachyon_disruptor>);

// --- delete_avaritia.zs ---
mods.thaumcraft.Infusion.removeRecipe(<avaritia:akashic_record>);
mods.avaritia.ExtremeCrafting.remove(<avaritia:crystal_caster>);
mods.avaritia.ExtremeCrafting.remove(<avaritia:armok_orb>);

// --- removeNoUse.zs ---
recipes.remove(<avaritia:gaia_block>);

// --- removeRemote.zs ---
recipes.remove(<chickenchunks:chunk_loader>);
recipes.remove(<appliedenergistics2:material:59>);

// --- thaumremove.zs ---
mods.thaumcraft.Crucible.removeRecipe(<thaumictinkerer:spellbinding_cloth>);
mods.thaumcraft.Crucible.removeRecipe(<thaumicwonders:disjunction_cloth>);
recipes.remove(<botania:spellcloth>);
mods.thaumcraft.ArcaneWorkbench.removeRecipe(<thaumadditions:disenchant_fabric>);

// --- thermal_dynamic.zs ---
recipes.remove(<thermaldynamics:duct_16>);
recipes.remove(<thermaldynamics:duct_16:1>);
recipes.remove(<thermaldynamics:duct_16:2>);
recipes.remove(<thermaldynamics:duct_16:3>);
recipes.remove(<thermaldynamics:duct_16:4>);
recipes.remove(<thermaldynamics:duct_16:5>);
recipes.remove(<thermaldynamics:duct_16:6>);
recipes.remove(<thermaldynamics:duct_16:7>);
recipes.remove(<thermaldynamics:duct_32>);
recipes.remove(<thermaldynamics:duct_32:1>);
recipes.remove(<thermaldynamics:duct_32:2>);
recipes.remove(<thermaldynamics:duct_32:3>);
recipes.remove(<thermaldynamics:duct_32:4>);
recipes.remove(<thermaldynamics:duct_32:5>);
recipes.remove(<thermaldynamics:duct_32:6>);
recipes.remove(<thermaldynamics:duct_32:7>);

// --- prefabAndiceandfire.zs ---
recipes.remove(<prefab:item_watch_tower>);
recipes.remove(<prefab:item_villager_houses>);
recipes.remove(<prefab:item_tree_farm>);
recipes.remove(<prefab:item_produce_farm>);
recipes.remove(<prefab:item_chicken_coop>);
recipes.remove(<prefab:item_horse_stable>);
recipes.remove(<prefab:item_monster_masher>);
recipes.remove(<prefab:item_advanced_warehouse>);
recipes.remove(<prefab:item_fish_pond>);
recipes.remove(<prefab:item_warehouse>);
recipes.remove(<prefab:item_nether_gate>);
recipes.remove(<prefab:item_saloon>);
recipes.remove(<prefab:item_jail>);
recipes.remove(<prefab:item_welcome_center>);
recipes.remove(<prefab:item_green_house>);
recipes.remove(<prefab:item_magic_temple>);
recipes.remove(<prefab:item_grassy_plain>);
recipes.remove(<prefab:item_aqua_base>);
recipes.remove(<prefab:item_ender_gateway>);
recipes.remove(<prefab:item_mineshaft_entrance>);
recipes.remove(<prefab:item_defense_bunker>);
recipes.remove(<prefab:item_machinery_tower>);
recipes.remove(<prefab:item_barn>);
recipes.remove(<prefab:item_advanced_horse_stable>);
recipes.remove(<prefab:item_advanced_chicken_coop>);
recipes.remove(<prefab:item_structure_part>);
recipes.remove(<prefab:item_creative_bulldozer>);
recipes.remove(<prefab:item_bulldozer>);
recipes.remove(<prefab:item_moderate_house>);
recipes.remove(<prefab:item_instant_bridge>);
recipes.remove(<prefab:item_start_house>);
//recipes.remove(<iceandfire:podium:5>);
//recipes.remove(<iceandfire:podium:4>);
//recipes.remove(<iceandfire:podium:3>);
//recipes.remove(<iceandfire:podium:2>);
//recipes.remove(<iceandfire:podium:1>);
//recipes.remove(<iceandfire:podium>);
//recipes.remove(<iceandfire:dragon_horn>);

// --- botania.zs ---
mods.botania.RuneAltar.removeRecipe(<extrabotany:firstfractal>);
recipes.remove(<extrabotany:judahoath>);

// --- tconstruct.zs ---
mods.tconstruct.Melting.removeRecipe(<liquid:infinity_metal>);
mods.tconstruct.Melting.removeRecipe(<liquid:chaotic_metal>);
mods.tconstruct.Melting.removeRecipe(<liquid:infinity>);

// --- np.zs ---
//女仆
// 破坏指导书  删除合成
Altar.removeRecipe("touhou_little_maid:craft_break_guide");
// 熔炉指导书  删除合成
Altar.removeRecipe("touhou_little_maid:craft_furnace_guide");
// 药水指导书  删除合成
Altar.removeRecipe("touhou_little_maid:craft_potion_guide");
// 文文的相机  删除合成
Altar.removeRecipe("touhou_little_maid:craft_camera");
// 隙间  删除合成
Altar.removeRecipe("touhou_little_maid:craft_wireless_io");
// 女仆背包  删除合成
Altar.removeRecipe("touhou_little_maid:craft_maid_backpack_small");
Altar.removeRecipe("touhou_little_maid:craft_maid_backpack_middle");
Altar.removeRecipe("touhou_little_maid:craft_maid_backpack_big");
// 墓碑饰品  删除合成
Altar.removeRecipe("touhou_little_maid:craft_tombstone_bauble");

// --- recipes.zs ---
//This file was created via CT-GUI! Editing it is not advised!
//Don't touch me!
//#Remove
recipes.remove(<avaritiatweaks:enhancement_crystal>);
recipes.remove(<mekanismecoenergistics:avaritiagenerator:5>);
recipes.remove(<mekanismecoenergistics:avaritiagenerator:4>);
recipes.remove(<mekanismecoenergistics:avaritiagenerator:3>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:9>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:8>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:7>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:6>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:5>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:4>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:3>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:2>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd:1>);
recipes.remove(<mekanismecoenergistics:ecogeneratoradd>);
//Don't touch me!
//#Add
recipes.remove(<botania:forestdrum>);
