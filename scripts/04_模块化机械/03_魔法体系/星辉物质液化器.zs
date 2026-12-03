//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141

#loader crafttweaker reloadable

import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;


MachineModifier.setMaxThreads("xhwzyh", 20);

RecipeBuilder.newBuilder("xhwzyh1", "xhwzyh", 800)
    .addCatalystInput(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.horologium", crystalProperties: {collectiveCapability: 100, size: 900, fract: 0, purity: 100}}}),
        ["§6这个星座隐匿于时间长河之中。肉眼难以发现，它的光线似乎能扭曲时间，在它的光芒下时间飞速流逝。", "§7效果：§d工作效率 §a§l[x400%]"],
        [
            RecipeModifierBuilder.create("modularmachinery:Fluid", "Output", 4.0F, 1, false).build(),
        ]
    ).setChance(0.0F)
    .addItemInput(<astralsorcery:itemcraftingcomponent> * 1)
    .addFluidPerTickOutput(<liquid:astralsorcery.liquidstarlight> * 5)
    .build();
