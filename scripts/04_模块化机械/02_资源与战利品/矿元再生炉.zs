#loader crafttweaker reloadable

import crafttweaker.data.IData;
import crafttweaker.item.IItemStack;

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;

import crafttweaker.oredict.IOreDict;

RecipeBuilder.newBuilder("fzj_Fe", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<minecraft:iron_ore>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*11)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<minecraft:iron_ore>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Au", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<minecraft:gold_ore>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*110)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<minecraft:gold_ore>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Cu", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreCopper>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*11)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreCopper>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Sn", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreTin>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*14)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreTin>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Ag", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreSilver>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*240)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreSilver>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Ni", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreNickel>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*150)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreNickel>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Al", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreAluminum>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*11)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreAluminum>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Dragon", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<draconicevolution:draconium_ore>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*100)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<draconicevolution:draconium_ore>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Os", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreOsmium>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*50)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreOsmium>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Ti", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreTitanium>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*30)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreTitanium>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_Bi", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreMithril>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*160)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreMithril>*10)
    .build();      

RecipeBuilder.newBuilder("fzj_U", "fzj", 10)
    .addEnergyPerTickInput(5000000)
    .addItemInput(<ore:oreUranium>).setChance(0)
    .addFluidInput(<liquid:ic2uu_matter>*160)
    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
    .addItemOutput(<ore:oreUranium>*10)
    .build();      

//RecipeBuilder.newBuilder("fzj_Ardite", "fzj", 10)
//    .addEnergyPerTickInput(5000000)
//    .addItemInput(<ore:oreArdite>).setChance(0)
//    .addFluidInput(<liquid:ic2uu_matter>*100)
//    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
//    .addItemOutput(<ore:oreArdite>*10)
//    .build();      

//RecipeBuilder.newBuilder("fzj_Cobalt", "fzj", 10)
//    .addEnergyPerTickInput(5000000)
//    .addItemInput(<ore:oreCobalt>).setChance(0)
//    .addFluidInput(<liquid:ic2uu_matter>*100)
//    .addCatalystInput(<torcherino:blockcompressedtorcherino>, ["§f使用§e压缩§f加速火把 可使机器工作加速，机器§9工作速度§e提升50%"], [RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.5, 1, false).build()]).setChance(0)
//    .addItemOutput(<ore:oreCobalt>*10)
//    .build();      


