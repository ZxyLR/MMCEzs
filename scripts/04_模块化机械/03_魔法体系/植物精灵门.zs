#loader crafttweaker reloadable

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;



//梦之木
RecipeBuilder.newBuilder("zwjlm1", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:livingwood>)
    .addItemOutput(<botania:dreamwood>)
    .build();
//源质钢锭
RecipeBuilder.newBuilder("zwjlm2", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:manaresource> * 2)
    .addItemOutput(<botania:manaresource:7>)
    .build();
//源质钢块
RecipeBuilder.newBuilder("zwjlm3", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:storage> * 2)
    .addItemOutput(<botania:storage:2>)
    .build();
//精灵尘
RecipeBuilder.newBuilder("zwjlm4", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:manaresource:1>)
    .addItemOutput(<botania:manaresource:8>)
    .build();
//龙石
RecipeBuilder.newBuilder("zwjlm5", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:manaresource:2>)
    .addItemOutput(<botania:manaresource:9>)
    .build();
//龙石块
RecipeBuilder.newBuilder("zwjlm6", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:storage:3>)
    .addItemOutput(<botania:storage:4>)
    .build();
//精灵石英
RecipeBuilder.newBuilder("zwjlm7", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<minecraft:quartz>)
    .addItemOutput(<botania:quartz:5>)
    .build();
//精灵玻璃
RecipeBuilder.newBuilder("zwjlm8", "zwjlm", 1)
    .addFluidInput(<liquid:fluidedmana> * 1)
    .addItemInput(<botania:managlass>)
    .addItemOutput(<botania:elfglass>)
    .build();
