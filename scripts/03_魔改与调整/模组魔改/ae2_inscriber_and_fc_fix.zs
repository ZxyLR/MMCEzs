import mods.appliedenergistics2.Inscriber;
import moretweaker.draconicevolution.FusionCrafting;

// --- BAN/adv.zs ---
//reinstall Printed Logic Ciruit

Inscriber.removeRecipe(<appliedenergistics2:material:18>);

Inscriber.addRecipe(<appliedenergistics2:material:18>, <minecraft:gold_ingot>,true, <appliedenergistics2:material:15>);

//reinstall Logic Proccesor

Inscriber.removeRecipe(<appliedenergistics2:material:22>);

Inscriber.addRecipe(<appliedenergistics2:material:22>, <minecraft:redstone>, false, <appliedenergistics2:material:18>, <appliedenergistics2:material:20>);

//reinstall Calculation Proccesor

Inscriber.removeRecipe(<appliedenergistics2:material:23>);

Inscriber.addRecipe(<appliedenergistics2:material:23>, <minecraft:redstone>, false, <appliedenergistics2:material:16>, <appliedenergistics2:material:20>);

//reinstall Printed Engineering Ciruit

Inscriber.removeRecipe(<appliedenergistics2:material:17>);

Inscriber.addRecipe(<appliedenergistics2:material:17>, <minecraft:diamond>, true, <appliedenergistics2:material:14>);

//reinstall Engineering Proccesor

Inscriber.removeRecipe(<appliedenergistics2:material:24>);

Inscriber.addRecipe(<appliedenergistics2:material:24>, <minecraft:redstone>, false, <appliedenergistics2:material:17>, <appliedenergistics2:material:20>);

// --- BAN/aefix.zs ---
FusionCrafting.add(<draconicevolution:draconium_block:1>, <draconicevolution:draconium_block>, FusionCrafting.BASIC, 100000000, [<minecraft:coal>,<minecraft:coal>]);

//This file was created via CT-GUI! Editing it is not advised!
//Don't touch me!
//#Remove
recipes.remove(<ae2fc:fluid_discretizer>);
recipes.remove(<ae2fc:fluid_packet_decoder>);
recipes.remove(<avaritiaddons:avaritiaddons_chest:1>);
//Don't touch me!
//#Add
recipes.addShaped("verx_r_8_1", <ae2fc:trio_interface>, [[<ae2fc:dual_interface>, <ae2fc:dual_interface>, <minecraft:emerald>],[<minecraft:emerald>, <minecraft:emerald>, <minecraft:emerald>], [<minecraft:emerald>, <minecraft:emerald>, <minecraft:emerald>]]);
recipes.addShaped("verx_r_8_2", <ae2fc:fluid_discretizer>, [[<minecraft:iron_ingot>, <appliedenergistics2:material:24>, <minecraft:iron_ingot>],[<appliedenergistics2:material:16>, <appliedenergistics2:condenser>, <appliedenergistics2:material:16>], [<minecraft:iron_ingot>, <appliedenergistics2:material:24>, <minecraft:iron_ingot>]]);
recipes.addShaped("verx_r_8_3", <ae2fc:fluid_packet_decoder>, [[<minecraft:iron_ingot>, <minecraft:hopper>, <minecraft:iron_ingot>],[<appliedenergistics2:part:16>, <ae2fc:fluid_discretizer>, <appliedenergistics2:part:16>], [<minecraft:iron_ingot>, <appliedenergistics2:material:16>, <minecraft:iron_ingot>]]);

recipes.addShaped("verx_r_8_4", <ae2fc:dual_interface>, [[<appliedenergistics2:interface>, <appliedenergistics2:interface>, <minecraft:gold_ingot>],[<minecraft:gold_ingot>, <minecraft:gold_ingot>, <minecraft:gold_ingot>], [<minecraft:gold_ingot>, <minecraft:gold_ingot>, <minecraft:gold_ingot>]]);
recipes.addShaped("verx_r_8_5", <minecraft:sticky_piston>, [[<minecraft:gold_ingot>, <minecraft:slime_ball>, <minecraft:gold_ingot>],[<minecraft:gold_ingot>, <minecraft:piston>, <minecraft:gold_ingot>], [<minecraft:gold_ingot>, <minecraft:gold_ingot>, <minecraft:gold_ingot>]]);
recipes.addShaped("verx_r_8_6", <modularmachinery:alloy_furnace_controller>, [[<ic2:te:44>, <mekanism:controlcircuit:3>, <ic2:te:44>],[<modularmachinery:blockcasing>, <mekanism:machineblock3:7>, <modularmachinery:blockcasing>], [<ic2:te:44>, <mekanism:controlcircuit:3>, <ic2:te:44>]]);
//File End
