//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

#loader crafttweaker reloadable


import crafttweaker.data.IData;
import crafttweaker.item.IIngredient;

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.FactoryRecipeThread;

import mods.modularmachinery.MachineUpgradeHelper;
import mods.modularmachinery.MachineUpgradeBuilder;




RecipeBuilder.newBuilder("mlyhq1", "mlyhq", 1)
    .addManaInput(10000)
	.setMaxThreads(5)
	.addFluidOutput(<liquid:fluidedmana> * 100)

    .build();
RecipeBuilder.newBuilder("mlyhq2", "mlyhq", 1)
    .addFluidInput(<liquid:fluidedmana> * 100)
	.addManaOutput(10000)
	.setMaxThreads(5)
    .build();
