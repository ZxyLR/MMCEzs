//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;  

//基础机械外框
RecipeBuilder.newBuilder("jxkj", "jxkj", 10, 0) 
.addEnergyPerTickInput(4000) 
.addItemInput(<ore:ingotIron> *8)
.addItemOutput(<ic2:resource:12>)
.addItemOutput(<ic2:crafting:1>).setChance(0.3)
.build();
//机械高级外壳
RecipeBuilder.newBuilder("jxkj1", "jxkj", 10, 0) 
.addEnergyPerTickInput(8000)
.addItemInput(<ic2:crafting:15> *2)
.addItemInput(<ic2:crafting:3> *2)
.addItemInput(<ore:ingotIron> *8)
.addItemInput(<ore:ingotSteel> *8)
.addItemOutput(<ic2:resource:13>)
.addItemOutput(<ic2:crafting:2>).setChance(0.2)
.build();
RecipeBuilder.newBuilder("jxkj2", "jxkj", 10, 0) 
.addEnergyPerTickInput(8000)
.addItemInput(<ic2:crafting:15> *2)
.addItemInput(<ic2:crafting:3> *2)
.addItemInput(<ic2:resource:12>)
.addItemInput(<ore:ingotSteel> *8)
.addItemOutput(<ic2:resource:13>)
.addItemOutput(<ic2:crafting:2>).setChance(0.2)
.build();
//钢制外壳
RecipeBuilder.newBuilder("jxkj3", "jxkj", 10, 0) 
.addEnergyPerTickInput(10000)
.addItemInput(<ic2:resource:13>)
.addItemInput(<ore:ingotOsmium> *4)
.addItemInput(<ore:ingotSteel> *4)
.addItemOutput(<mekanism:basicblock:8>)
.addItemOutput(<mekanism:controlcircuit:1>).setChance(0.3)
.build();
//简易机械框架
RecipeBuilder.newBuilder("jxkj4", "jxkj", 10, 0) 
.addEnergyPerTickInput(8000)
.addItemInput(<enderio:item_material:20>)
.addItemInput(<minecraft:iron_bars> *4)
.addItemInput(<ore:ingotSteel> *4)
.addItemOutput(<enderio:item_material>)
.addItemOutput(<enderio:item_alloy_ball> *2).setChance(0.3)
.build();
//机械框架
RecipeBuilder.newBuilder("jxkj5", "jxkj", 10, 0)
.addEnergyPerTickInput(8000)
.addItemInput(<thermalfoundation:material:26>)
.addItemInput(<minecraft:glass> *4)
.addItemInput(<ore:ingotSteel> *4)
.addItemOutput(<thermalexpansion:frame>)
.addItemOutput(<thermalfoundation:fertilizer:1> *4).setChance(0.3)
.build();

RecipeBuilder.newBuilder("shudao", "shudao", 1, 0)
.addEnergyPerTickInput(2100000000)  // 替换为2.1G对应的字面量，加L表示long类型
.addEnergyPerTickOutput(2100000000) // 同理，输出也同步修改为2.1G
.build();