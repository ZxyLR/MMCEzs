//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer; 

//末影龙
RecipeBuilder.newBuilder("tuzai", "tuzai", 1200, 0)
.addItemInput(<avaritia:infinity_sword>).setChance(0.0)
.addItemInput(<minecraft:end_crystal> *4)
.addItemOutput(<draconicevolution:dragon_heart>)
.addItemOutput(<minecraft:dragon_egg>)
.addItemOutput(<draconicevolution:draconium_dust> *8)
.build();

//凋零
RecipeBuilder.newBuilder("tuzai1", "tuzai", 1200, 0)
.addItemInput(<avaritia:infinity_sword>).setChance(0.0)
.addItemInput(<minecraft:soul_sand> *4)
.addItemInput(<minecraft:skull:1>)
.addItemOutput(<minecraft:nether_star>)
.build();

//猪
RecipeBuilder.newBuilder("tuzai2", "tuzai", 400, 0)
.addItemInput(<minecraft:porkchop> *2).setChance(0.35)
.addItemOutput(<minecraft:porkchop> *6)
.build();
//羊
RecipeBuilder.newBuilder("tuzai3", "tuzai", 400, 0)
.addItemInput(<minecraft:mutton> *2).setChance(0.35)
.addItemOutput(<minecraft:mutton> *6)
.addItemOutput(<minecraft:wool> *4)
.build();
//牛
RecipeBuilder.newBuilder("tuzai4", "tuzai", 400, 0)
.addItemInput(<minecraft:beef> *2).setChance(0.35)
.addItemOutput(<minecraft:beef> *6)
.addItemOutput(<minecraft:leather> *4)
.build();
//鸡
RecipeBuilder.newBuilder("tuzai5", "tuzai", 400, 0)
.addItemInput(<minecraft:egg>).setChance(0.35)
.addItemOutput(<minecraft:chicken> *6)
.addItemOutput(<minecraft:egg>)
.addItemOutput(<minecraft:feather> *2)
.build();

RecipeBuilder.newBuilder("tuzai6", "tuzai", 400, 0)
.addItemInput(<minecraft:slime_ball> *2).setChance(0.35)
.addItemOutput(<minecraft:slime_ball> *6)
.build();
