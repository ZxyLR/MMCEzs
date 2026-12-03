//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;   
import mods.modularmachinery.RecipePrimer;  

import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;

MachineModifier.setInternalParallelism("pcb",512);
MachineModifier.setMaxParallelism("pcb",512);
MachineModifier.setMaxThreads("pcb", 6);

RecipeBuilder.newBuilder("pcb", "pcb", 10, 0)
.addItemInput(<ic2:ingot:2> *2) 
.addItemInput(<ic2:crafting> *6) 
.addItemInput(<minecraft:redstone> *2) 
.addItemInput(<ic2:plate:3> *1) 
.addEnergyPerTickInput(200)
.addItemOutput(<ic2:crafting:1>)
.addItemOutput(<ic2:crafting:2>)
.build();

RecipeBuilder.newBuilder("pcb1", "pcb", 10, 0)
.addItemInput(<ic2:crafting:1> *1) 
.addItemInput(<minecraft:dye:4> *2) 
.addItemInput(<minecraft:redstone> *4) 
.addItemInput(<minecraft:glowstone_dust> *2) 
.addEnergyPerTickInput(500)
.addItemOutput(<ic2:crafting:2>)
.addItemOutput(<mets:super_circuit>).setChance(0.02)
.addItemOutput(<super_solar_panels:crafting:23>).setChance(0.02)
.build();

RecipeBuilder.newBuilder("pcb2", "pcb", 20, 0)
.addItemInput(<ic2:crafting:2> *2) 
.addItemInput(<mets:niobium_titanium_plate> *20) 
.addItemInput(<ic2:dust:6> *9)
.addEnergyPerTickInput(1000)
.addItemOutput(<mets:super_circuit>*2)
.addItemOutput(<mets:super_circuit>).setChance(0.05)
.addItemOutput(<ic2:crafting:2>).setChance(0.1)
.addItemOutput(<mets:living_circuit>).setChance(0.01)
.addItemOutput(<ic2:crafting:1>).setChance(0.2)
.build();

RecipeBuilder.newBuilder("pcb3", "pcb", 20, 0)
.addItemInput(<mets:super_circuit> *1) 
.addItemInput(<mets:niobium_titanium_plate> *24) 
.addItemInput(<mets:nano_living_metal> *2)
.addItemInput(<mets:super_iridium_compress_plate> *2)
.addItemInput(<ic2:dust:6> *5)
.addEnergyPerTickInput(2500)
.addItemOutput(<mets:living_circuit>*1)
.addItemOutput(<mets:super_circuit>).setChance(0.05)
.addItemOutput(<ic2:crafting:2>).setChance(0.1)
.addItemOutput(<mets:living_circuit>).setChance(0.02)
.addItemOutput(<ic2:crafting:1>).setChance(0.2)
.build();

RecipeBuilder.newBuilder("pcb4", "pcb", 20, 0)
.addItemInput(<ic2:crafting:2> *1) 
.addItemInput(<super_solar_panels:crafting:36> *4)
.addEnergyPerTickInput(1000)
.addItemOutput(<super_solar_panels:crafting:23>*1)
.addItemOutput(<super_solar_panels:crafting:23>).setChance(0.02)
.addItemOutput(<ic2:crafting:2>).setChance(0.05)
.addItemOutput(<ic2:crafting:1>).setChance(0.1)
.build();

RecipeBuilder.newBuilder("pcb5", "pcb", 20, 0)
.addItemInput(<super_solar_panels:crafting:23> *1) 
.addItemInput(<super_solar_panels:crafting:42> *4)
.addItemInput(<super_solar_panels:crafting:41> *4)
.addEnergyPerTickInput(5000)
.addItemOutput(<super_solar_panels:crafting:44>*1)
.addItemOutput(<super_solar_panels:crafting:44>*1).setChance(0.01)
.addItemOutput(<super_solar_panels:crafting:23>).setChance(0.05)
.addItemOutput(<ic2:crafting:2>).setChance(0.1)
.addItemOutput(<ic2:crafting:1>).setChance(0.2)
.build();