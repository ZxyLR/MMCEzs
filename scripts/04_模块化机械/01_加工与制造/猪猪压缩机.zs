//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;

//钢锭
RecipeBuilder.newBuilder("ysj", "ysj", 600, 0)
.addItemInput(<ore:ingotPigiron> *2)
.addItemInput(<ore:coal> *6)
.addItemOutput(<ore:ingotSteel> *1)
.build();

//基岩粉
RecipeBuilder.newBuilder("ysj1", "ysj", 100, 0)
.addItemInput(<minecraft:flint_and_steel> *1)
.addItemInput(<ore:coal> *4)
.addItemOutput(<enderio:item_material:20> *6)
.build();