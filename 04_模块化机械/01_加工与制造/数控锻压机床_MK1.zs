import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeAdapterBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import crafttweaker.item.IIngredient;
import crafttweaker.item.IItemStack;

//==============================数控锻压机床==============================
// 并行线程数设置
MachineModifier.setInternalParallelism("numerical_control_machine",256);
MachineModifier.setMaxParallelism("numerical_control_machine",256);
MachineModifier.setMaxThreads("numerical_control_machine", 8);



// 为「数控机床」创建与「IC2模组：电动压缩机」的配方适配器并完成构建
RecipeAdapterBuilder.create("numerical_control_machine", "ic2:te_compressor")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.3, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 5, 1, false).build())
.setMaxThreads(1)
.build();

// 为「数控机床」创建与「IC2模组：电动压缩机」的配方适配器并完成构建
RecipeAdapterBuilder.create("numerical_control_machine", "ic2:metal_former")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.3, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 5, 1, false).build())
.setMaxThreads(1)
.build();


// 为「数控机床」创建与「IC2模组：金属成型机」的配方适配器并完成构建
RecipeAdapterBuilder.create("numerical_control_machine", "ic2:te_metal_former")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.3, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 5, 1, false).build())
.setMaxThreads(1)
.build();


// 为「数控机床」创建与「EnderIO模组：合金熔炉」的配方适配器并完成构建
RecipeAdapterBuilder.create("numerical_control_machine", "enderio:alloy_smelter")
.addModifier(RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.3, 1, false).build())
.addModifier(RecipeModifierBuilder.create("modularmachinery:energy",   "input", 5, 1, false).build())
.setMaxThreads(1)
.build();