#loader crafttweaker reloadable

//无尽锭
mods.avaritia.ExtremeCrafting.remove(<avaritia:resource:6>);
recipes.remove(<avaritia:resource:6>);
// 无尽催化剂
mods.avaritia.ExtremeCrafting.remove(<avaritia:resource:5>);
recipes.remove(<avaritia:resource:5>);
mods.avaritia.ExtremeCrafting.addShaped("NAMEPLACEHOLDER23451",
 <avaritia:resource:5> * 2,
[[<avaritia:ultimate_stew>, null, null, null, null, null, null, null, <avaritia:ultimate_stew>], [null, <contenttweaker:lh7>, null, null, <contenttweaker:lh7>, null, null, <contenttweaker:lh7>, null],[null, null, <contenttweaker:nls9>, <plustic:mirionblock>, <avaritia:endest_pearl>, <deepmoblearningbm:block_blood_infused_glitch_ingot>, <contenttweaker:sp8>, null, null],[null, null, <avaritiatweaks:gaia_block>, <contenttweaker:realm_conviction>, <contenttweaker:bs4>, <contenttweaker:realm_conviction>, <extrabotany:blockorichalcos>, null, null],[null, <contenttweaker:lh7>, <draconicadditions:chaos_crystal_stable>, <contenttweaker:bs4>, <eternalsingularity:eternal_singularity>, <contenttweaker:bs4>, <avaritia:cosmic_meatballs>, <contenttweaker:lh7>, null],[null, null, <tconstruct:metal:4>, <contenttweaker:realm_conviction>, <contenttweaker:bs4>, <contenttweaker:realm_conviction>, <contenttweaker:lbk:0>, null, null],[null, null, <contenttweaker:mlfw1>, <sakura:sakura_diamond_block>, <avaritia:extremely_primordial_pearl>, <thermalfoundation:storage_alloy:7>, <contenttweaker:ycnbs2>, null, null],[null, <contenttweaker:lh7>, null, null, <contenttweaker:lh7>, null, null, <contenttweaker:lh7>, null],[<avaritia:ultimate_stew>, null, null, null, null, null, null, null, <avaritia:ultimate_stew>]]);



// ============================================================================
//  新配方写在这下面（目前为空）
// ============================================================================
//
//  无尽工作台可用接口（已从 jar 里 javap 确认）：
//    mods.avaritia.ExtremeCrafting.addShaped("名字", <输出>, [[第1行9格], [第2行9格], ...]);
//    mods.avaritia.ExtremeCrafting.addShapeless("名字", <输出>, [<材料1>, <材料2>, ...]);
//    mods.avaritia.ExtremeCrafting.remove(<输出>);            // 按产物删，最常用
//    mods.avaritia.ExtremeCrafting.removeShaped(<输出>);      // 只删有序
//    mods.avaritia.ExtremeCrafting.removeShapeless(<输出>);   // 只删无序
//
//  参考：原无尽锭是 9 宽 × 5 高 的有序配方，原无尽催化剂是 23 项无序配方。
//  写法范例可以看本目录的「无尽煲.zs」，以及 scripts/IC2.zs。
//
//  示例（记得把名字换成不重复的）：
//  mods.avaritia.ExtremeCrafting.addShaped("infinity_ingot_new", <avaritia:resource:6> * 1, [
//      [<avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>],
//      [<avaritia:resource:4>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:5>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:5>, <avaritia:resource:1>, <avaritia:resource:4>],
//      [<avaritia:resource:4>, <avaritia:resource:5>, <avaritia:resource:1>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:1>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:4>],
//      [<avaritia:resource:4>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:5>, <avaritia:resource:1>, <avaritia:resource:5>, <avaritia:resource:5>, <avaritia:resource:1>, <avaritia:resource:4>],
//      [<avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>, <avaritia:resource:4>]
//  ]);

