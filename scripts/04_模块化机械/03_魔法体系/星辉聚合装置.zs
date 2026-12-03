//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

#loader crafttweaker reloadable

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;



//共振宝石
RecipeBuilder.newBuilder("xhjhjt1", "xhjhjt", 60)
	.addInputs([<astralsorcery:itemcraftingcomponent>,<liquid:astralsorcery.liquidstarlight> * 1000])
    .addItemOutput(<astralsorcery:itemcraftingcomponent:4>)
    .build();

//水晶石
RecipeBuilder.newBuilder("xhjhjt2", "xhjhjt", 12000)
    .addInputs([<astralsorcery:itemrockcrystalsimple>,<liquid:astralsorcery.liquidstarlight> * 10000])
    .addItemOutput(<astralsorcery:itemrockcrystalsimple>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 100, size: 400, fract: 0, purity: 100, sizeOverride: -1}}}))
    .addItemOutput(<astralsorcery:itemrockcrystalsimple>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 100, size: 400, fract: 0, purity: 100, sizeOverride: -1}}})).setChance(0.01)
    .build();


//天体水晶石
RecipeBuilder.newBuilder("xhjhjt3", "xhjhjt", 12000)
    .addInputs([<astralsorcery:itemcelestialcrystal>,<liquid:astralsorcery.liquidstarlight> * 10000])
    .addItemOutput(<astralsorcery:itemcelestialcrystal>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}}}))
    .addItemOutput(<astralsorcery:itemcelestialcrystal>.withTag({astralsorcery: {crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100, sizeOverride: -1}}})).setChance(0.01)
    .build();

//星辉矿石
RecipeBuilder.newBuilder("xhjhjt5", "xhjhjt", 200)
    .addInputs([<minecraft:iron_ore> * 16,<liquid:astralsorcery.liquidstarlight> * 1000])
    .addItemOutput(<astralsorcery:blockcustomore:1> * 16)
    .build();