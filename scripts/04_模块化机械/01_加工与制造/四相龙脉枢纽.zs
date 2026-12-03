#priority 60
#loader crafttweaker

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;

val MACHINE = "lx_dragonvein_hub";

MachineModifier.setMaxThreads(MACHINE, 10);
MachineModifier.setInternalParallelism(MACHINE, 1);
MachineModifier.setMaxParallelism(MACHINE, 2048);

// 稳定基因液
RecipeBuilder.newBuilder("dv_gene_stable", MACHINE, 200)
    .addEnergyPerTickInput(400000)
    .addFluidInput(<liquid:draconic_egg_slurry> * 1000)
    .addInputs(<appliedenergistics2:material:9> * 16, <contenttweaker:item104>, <contenttweaker:bs1> * 2)
    .addFluidOutput(<liquid:stable_dragon_gene> * 1000)
    .setMaxThreads(1)
    .build();

// 觉醒基因液
RecipeBuilder.newBuilder("dv_gene_awakened", MACHINE, 240)
    .addEnergyPerTickInput(800000)
    .addFluidInput(<liquid:stable_dragon_gene> * 1000)
    .addInputs(<draconicevolution:energy_storage_core>)
    .addFluidOutput(<liquid:awakened_dragon_gene> * 2000)
    .setMaxThreads(1)
    .build();

// 混沌基因液
RecipeBuilder.newBuilder("dv_gene_chaotic", MACHINE, 280)
    .addEnergyPerTickInput(1200000)
    .addFluidInput(<liquid:awakened_dragon_gene> * 1000)
    .addItemInput(<contenttweaker:nls8>)
    .addItemInput(<contenttweaker:item1> * 2)
    .addFluidOutput(<liquid:chaotic_dragon_gene> * 1000)
    .setMaxThreads(1)
    .build();

// 二阶产物
RecipeBuilder.newBuilder("dv_lx2", MACHINE, 200)
    .addEnergyPerTickInput(500000)
    .addItemInput(<contenttweaker:lx1>)
    .addFluidInput(<liquid:stable_dragon_gene> * 1000)
    .addFluidInput(<liquid:draconic_egg_slurry> * 2000)
    .addItemOutput(<contenttweaker:lx2>)
    .setMaxThreads(1)
    .build();
