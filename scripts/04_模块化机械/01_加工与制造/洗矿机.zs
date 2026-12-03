//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;  


recipes.addShaped("verx_r_23_1", <modularmachinery:xkj_controller>, [[<contenttweaker:meng_hx2>, <contenttweaker:meng_hx1>, <contenttweaker:meng_hx2>],[<contenttweaker:meng_chilun>, <contenttweaker:meng_hexin>, <contenttweaker:meng_chilun>], [<contenttweaker:meng_hx2>, <contenttweaker:meng_zujian>, <contenttweaker:meng_hx2>]]);


//沙砾筛矿
RecipeBuilder.newBuilder("xkj", "xkj", 200, 0)
.addEnergyPerTickInput(600)
.addItemInput(<minecraft:gravel> *1)
.addItemOutput(<minecraft:coal> *5).setChance(0.12)
.addItemOutput(<minecraft:redstone> *5).setChance(0.09)
.addItemOutput(<thermalfoundation:material:65> *2).setChance(0.1)
.addItemOutput(<thermalfoundation:material> *2).setChance(0.1)
.addItemOutput(<thermalfoundation:material:64> *2).setChance(0.09)
.addItemOutput(<thermalfoundation:material:1> *2).setChance(0.08)
.addItemOutput(<thermalfoundation:material:67> *2).setChance(0.09)
.addItemOutput(<thermalfoundation:material:66> *2).setChance(0.09)
.addItemOutput(<minecraft:dye:4> *5).setChance(0.08)
.build();
//红沙筛矿
RecipeBuilder.newBuilder("xkj1", "xkj", 200, 0)
.addEnergyPerTickInput(600)
.addItemInput(<minecraft:sand> *1)
.addItemOutput(<thermalfoundation:material:68> *2).setChance(0.08)
.addItemOutput(<thermalfoundation:material:69> *2).setChance(0.07)
.addItemOutput(<thermalfoundation:material:70> *2).setChance(0.06)
.addItemOutput(<thermalfoundation:material:71> *2).setChance(0.06)
.addItemOutput(<thermalfoundation:material:72> *2).setChance(0.06)
.addItemOutput(<mekanism:otherdust> *2).setChance(0.07)
.addItemOutput(<mekanism:dust:2> *2).setChance(0.06)
.addItemOutput(<ic2:crushed:6> *2).setChance(0.06)
.build();