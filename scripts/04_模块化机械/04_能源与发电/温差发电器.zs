//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。

import mods.modularmachinery.RecipeBuilder;   
import mods.modularmachinery.RecipePrimer;  

RecipeBuilder.newBuilder("wencha", "wencha", 500, 0)
.addFluidInput(<liquid:water>*10000)
.addFluidInput(<liquid:lava>*1000)
.addEnergyPerTickOutput(400)
.build();

RecipeBuilder.newBuilder("wencha1", "wencha", 500, 0)
.addFluidInput(<liquid:cryotheum>*10000)
.addFluidInput(<liquid:pyrotheum>*10000)
.addEnergyPerTickOutput(20000)
.build();