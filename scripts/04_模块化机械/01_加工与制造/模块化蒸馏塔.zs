//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.MachineModifier;
import crafttweaker.item.IItemStack;
import crafttweaker.item.IIngredient;
import crafttweaker.liquid.ILiquidStack;
import crafttweaker.oredict.IOreDictEntry;
import crafttweaker.data.IData;
import mods.botania.RuneAltar;
import mods.astralsorcery.Altar;

RecipeBuilder.newBuilder("zlt1", "mzlt", 60)//盐水
.addEnergyPerTickInput(100000)
.addFluidInput(<liquid:heavywater> *1000)
.addFluidOutput(<liquid:brine> *3000)
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("zlt2", "mzlt", 60)//锂
.addEnergyPerTickInput(100000)
.addFluidInput(<liquid:brine> *1000)
.addFluidOutput(<liquid:liquidlithium> *2000)
.setMaxThreads(1)
.build();

RecipeBuilder.newBuilder("zlt3", "mzlt", 120)//重水
.addEnergyPerTickInput(10000)
.addFluidInput(<liquid:water> *2000)
.addFluidOutput(<liquid:heavywater> *500)
.setMaxThreads(1)
.build();