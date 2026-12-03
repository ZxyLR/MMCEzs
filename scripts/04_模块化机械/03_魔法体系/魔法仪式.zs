#loader crafttweaker reloadable
import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer; 
import mods.modularmachinery.IngredientArrayBuilder;

//虚空金属
RecipeBuilder.newBuilder("mofayishi1", "mofayishi", 20, 0)
.addItemInput(<thaumcraft:void_seed>)
.addAspcetInput(10, "metallum")
.addAspcetInput(5, "vitium")
.addItemOutput(<thaumcraft:ingot:1>*2)
.build();

//元金
 RecipeBuilder.newBuilder("mofayishi2", "mofayishi", 20, 0)
 .addItemInput(<tconevo:material>)
 .addItemInput(<thaumcraft:salis_mundus>)
.addItemInputs(<contenttweaker:item159>)
 .addAspcetInput(15, "perditio")
 .addAspcetInput(15, "ordo")
 .addAspcetInput(15, "aqua")
 .addAspcetInput(15, "ignis")
 .addAspcetInput(15, "terra")
 .addAspcetInput(15, "aer")
 .addAspcetInput(30, "metallum")
.addItemOutput(<ore:ingotPrimordial>)
 .addItemOutput(<ore:ingotPrimordial>).setChance(0.5)
.build();

//灵宝块
//RecipeBuilder.newBuilder("mofayishi3", "mofayishi", 200, 0)
//.addItemInput(<minecraft:ender_eye>)
//.addItemInput(<thaumictinkerer:kamiresource>)
//.addItemInput(<thaumictinkerer:kamiresource:1>)
//.addItemInput(<minecraft:nether_star>)
//.addAspcetInput(125, "humanus")
//.addAspcetInput(125, "lux")
//.addAspcetInput(250, "spiritus")
//.addItemOutput(<thaumictinkerer:ichor_block>)
//.addItemOutput(<thaumictinkerer:ichor_block>).setChance(0.5)
//.build();

//下界残片
RecipeBuilder.newBuilder("mofayishi4", "mofayishi", 100, 0)
.addItemInput(<thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "ignis"}]})*2)
.addItemInput(<thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "praecantatio"}]})*2)
.addItemInput(<thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "infernum"}]}))
.addAspcetInput(40, "praecantatio")
.addAspcetInput(15, "infernum")
.addItemOutput(<thaumictinkerer:kamiresource:1>)
.build();
//末影裂缝
RecipeBuilder.newBuilder("mofayishi5", "mofayishi", 100, 0)
.addItemInput(<thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "praecantatio"}]})*2)
.addItemInput(<thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "alienis"}]})*2)
.addItemInput(<thaumcraft:crystal_essence>.withTag({Aspects: [{amount: 1, key: "visum"}]}))
.addAspcetInput(40, "praecantatio")
.addAspcetInput(15, "visum")
.addItemOutput(<thaumictinkerer:kamiresource>)
.build();
//元始珍珠
// RecipeBuilder.newBuilder("mofayishi6", "mofayishi", 100, 0)
// .addIngredientArrayInput(
//     IngredientArrayBuilder.newBuilder()
//         .addIngredients([
//             <thaumcraft:primordial_pearl>,
//             <thaumcraft:primordial_pearl:1>,
//             <thaumcraft:primordial_pearl:2>, 
//             <thaumcraft:primordial_pearl:3>,
//             <thaumcraft:primordial_pearl:4>,
//             <thaumcraft:primordial_pearl:5>,
//             <thaumcraft:primordial_pearl:6>,
//             <thaumcraft:primordial_pearl:7>,
//         ])
//     .build()
// )
// .addAspcetInput(60, "perditio")
// .addAspcetInput(60, "ordo")
// .addAspcetInput(60, "aqua")
// .addAspcetInput(60, "ignis")
// .addAspcetInput(60, "terra")
// .addAspcetInput(60, "aer")
// .addAspcetInput(100, "praecantatio")
// .addAspcetInput(100, "auram")
// .addItemOutput(<thaumcraft:primordial_pearl>)
// .build();
//秘银
RecipeBuilder.newBuilder("mofayishi7", "mofayishi", 40, 0)
.addItemInput(<ore:ingotVoid>)
.addItemInput(<ore:quicksilver>*2)
.addItemInput(<thaumcraft:alumentum>*2)
.addItemInput(<ore:gemAmber>*2)
.addItemInput(<thaumcraft:fabric>*2)
.addItemInput(<thaumcraft:salis_mundus>*2)
.addAspcetInput(30, "vitreus")
.addAspcetInput(30, "metallum")
.addAspcetInput(15, "potentia")
.addAspcetInput(10, "alienis")
.addAspcetInput(10, "praecantatio")
.addItemOutput(<ore:ingotMithrillium>)
.addItemOutput(<ore:ingotMithrillium>).setChance(0.5)
.build();
//精金
RecipeBuilder.newBuilder("mofayishi8", "mofayishi", 80, 0)
.addItemInput(<ore:ingotMithrillium>)
.addItemInput(<contenttweaker:item159>)
.addItemInput(<thaumcraft:fabric>)
.addItemInput(<ore:netherStar>*2)
.addAspcetInput(120, "spiritus")
.addAspcetInput(100, "victus")
.addAspcetInput(100, "praecantatio")
.addAspcetInput(100, "infernum")
.addAspcetInput(40, "permutatio")
.addAspcetInput(40, "metallum")
.addAspcetInput(30, "alkimia")
.addAspcetInput(20, "draco")
.addAspcetInput(20, "visum")
.addItemOutput(<ore:ingotAdaminite>)
.addItemOutput(<ore:ingotAdaminite>).setChance(0.5)
.build();
//秘金
RecipeBuilder.newBuilder("mofayishi9", "mofayishi", 160, 0)
.addItemInput(<ore:ingotAdaminite>)
.addItemInput(<ore:quicksilver>*2)
.addItemInput(<ore:ingotMithrillium>*2)
.addAspcetInput(120, "praecantatio")
.addAspcetInput(90, "victus")
.addAspcetInput(60, "metallum")
.addAspcetInput(10, "caeles")
.addItemOutput(<ore:ingotMithminite>)
.addItemOutput(<ore:ingotMithminite>).setChance(0.5)
.build();
//=================魔法仪式===================
RecipeBuilder.newBuilder("mofayishi10" , "mofayishi", 1)
 .addAspcetInput(400, "perditio")
 .addAspcetInput(400, "metallum")  
.addAspcetInput(400, "vacuos")  
.addInputs([<contenttweaker:dlb4>*4,<thaumadditions:adaminite_plate>*4,<thaumcraft:alumentum>*4,
<thaumcraft:metal_alchemical>,<packagedthaumic:infusion_crafter>])
.addInput(<thaumcraft:primordial_pearl>)
.addOutput(<modularmachinery:lx_zmjt_controller>)    
.setMaxThreads(1)  
.build();
