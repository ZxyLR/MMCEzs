//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer; 
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;

RecipeBuilder.newBuilder("nj1", "zwnjjt", 60, 0)
 .addFluidInput(<liquid:fluidedmana> * 500)
.addItemInput(<botania:manaresource:2>)
.addItemInput(<botania:manaresource:1>)
.addItemInput(<botania:manaresource>)
.addItemOutput(<botania:manaresource:4>)
.build();

RecipeBuilder.newBuilder("nj2", "zwnjjt", 20, 0)
 .addFluidInput(<liquid:fluidedmana> * 10)
.addItemInput(<minecraft:stone>)
.addItemOutput(<botania:livingrock>)
.build();

RecipeBuilder.newBuilder("nj3", "zwnjjt", 20, 0)
 .addFluidInput(<liquid:fluidedmana> * 10)
.addItemInput(<minecraft:log>)
.addItemOutput(<botania:livingwood>)
.build();