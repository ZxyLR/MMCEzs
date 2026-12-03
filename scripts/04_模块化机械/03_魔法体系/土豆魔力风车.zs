//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;        
import mods.modularmachinery.RecipePrimer;


//8分钟一个魔力池
RecipeBuilder.newBuilder("tudoumolifengche", "tudoumolifengche", 20, 0)
.addItemInput(<minecraft:potato>*1)
.addManaOutput(2000)             
.build();

RecipeBuilder.newBuilder("tudoumolifengche2", "tudoumolifengche", 20, 10)
.addItemInput(<minecraft:poisonous_potato>*1)
.addManaOutput(4000)
.build();