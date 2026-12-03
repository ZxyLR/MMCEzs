import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeModifier;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeModifierBuilder;


RecipeBuilder.newBuilder("yhqd_hcj", "yhqd_hcj", 10)
    // 第一组输入材料
    .addInput(<avaritia:singularity>)
    .addInput(<avaritia:singularity:1>)
    .addInput(<avaritia:singularity:2>)
    .addInput(<avaritia:singularity:3>)
    .addInput(<avaritia:singularity:4>)
    .addInput(<avaritia:singularity:5>)
    .addInput(<avaritia:singularity:6>)
    .addInput(<avaritia:singularity:7>)
    .addInput(<avaritia:singularity:8>)
    // 第二组输入材料
    .addInput(<avaritia:singularity:9>)
    .addInput(<jaopca:item_singularityaluminium>)
    .addInput(<jaopca:item_singularityardite>)
    .addInput(<jaopca:item_singularityastralstarmetal>)
    .addInput(<jaopca:item_singularitycobalt>)
    .addInput(<jaopca:item_singularitydraconium>)
    .addInput(<jaopca:item_singularitymithril>)
    .addInput(<jaopca:item_singularityosmium>)
    .addInput(<jaopca:item_singularitytitanium>)
    // 第三组输入材料
    .addInput(<jaopca:item_singularityuranium>)
    .addInput(<jaopca:item_singularityamber>)
    .addInput(<jaopca:item_singularityamethyst>)
    .addInput(<jaopca:item_singularityaquamarine>)
    .addInput(<jaopca:item_singularitycertusquartz>)
    .addInput(<jaopca:item_singularitychargedcertusquartz>)
    .addInput(<jaopca:item_singularitycoal>)
    .addInput(<jaopca:item_singularitydimensionalshard>)
    // 输出项（保持原有配置）
    .addOutput(<eternalsingularity:eternal_singularity> * 1).setChance(1.0)
    .build();