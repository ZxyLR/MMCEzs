//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;  

//泰拉锭
RecipeBuilder.newBuilder("zhandou", "zhandou", 600, 0)
.addEnergyPerTickInput(500)
.addFluidInput(<liquid:fluidedmana> *250)
.addItemInput(<botania:terrasword>).setChance(0.1)
.addItemInput(<botania:manaresource:4>)
.addItemOutput(<botania:manaresource:5> *16)
.build();
//盖亚锭
RecipeBuilder.newBuilder("zhandou1", "zhandou", 600, 0)
.addEnergyPerTickInput(1000)
.addFluidInput(<liquid:fluidedmana> *500)
.addItemInput(<botania:terrasword>).setChance(0.2)
.addItemInput(<botania:manaresource:14>)
.addItemOutput(<botania:manaresource:5> *32)
.addItemOutput(<botania:dice>)
.addItemOutput(<botania:overgrowthseed> *3)
.build();
//挑战卷
RecipeBuilder.newBuilder("zhandou2", "zhandou", 600, 0)
.addEnergyPerTickInput(2000)
.addFluidInput(<liquid:fluidedmana> *1000)
.addItemInput(<extrabotany:material:6>)
.addItemInput(<extrabotany:excaliber>).setChance(0.0)
.addItemOutput(<extrabotany:treasurebox>)
.addItemOutput(<extrabotany:treasurebox>).setChance(0.5)
.addItemOutput(<botania:dice>).setChance(0.1)
.addItemOutput(<custommc:item471>).setChance(0.2)
.build();
//空之律者
RecipeBuilder.newBuilder("zhandou3", "zhandou", 1200, 0)
.addEnergyPerTickInput(2000)
.addFluidInput(<liquid:fluidedmana> *1000)
.addItemInput(<extrabotany:excaliber>).setChance(0.0)
.addItemInput(<extrabotany:material:9>)
.addItemOutput(<extrabotany:specialbag> *4)
.addItemOutput(<extrabotany:specialbag> *2).setChance(0.4)
.build();
//龙
RecipeBuilder.newBuilder("zhandou4", "zhandou", 600, 0)
.addEnergyPerTickInput(200000)
.addItemInput(<draconicevolution:wyvern_sword>).setChance(0.3)
.addItemInput(<minecraft:end_crystal> *4)
.addItemOutput(<draconicevolution:dragon_heart>)
.addItemOutput(<minecraft:skull:5>)
.addItemOutput(<minecraft:skull:5>).setChance(0.5)
.addItemOutput(<minecraft:dragon_egg>)
.addItemOutput(<draconicevolution:draconium_dust> *64)
.build();
//混沌碎片
RecipeBuilder.newBuilder("zhandou5", "zhandou", 1200, 0)
.addEnergyPerTickInput(250000)
.addItemInput(<draconicevolution:draconic_sword>).setChance(0.5)
.addItemInput(<draconicevolution:chaos_shard> *2)
.addItemOutput(<draconicevolution:dragon_heart>)
.addItemOutput(<draconicevolution:draconium_dust> *64)
.addItemOutput(<draconicevolution:chaos_shard> *5)
.addItemOutput(<draconicevolution:chaos_shard>).setChance(0.1)
.build();

RecipeBuilder.newBuilder("zhandou6", "zhandou", 1200, 0)
.addEnergyPerTickInput(250000)
.addItemInput(<draconicevolution:draconic_staff_of_power>).setChance(0.1)
.addItemInput(<draconicevolution:chaos_shard> *2)
.addItemOutput(<draconicevolution:dragon_heart>)
.addItemOutput(<draconicevolution:draconium_dust> *64)
.addItemOutput(<draconicevolution:chaos_shard> *5)
.addItemOutput(<draconicevolution:chaos_shard>).setChance(0.5)
.build();