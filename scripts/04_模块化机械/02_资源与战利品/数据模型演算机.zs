#loader crafttweaker reloadable
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer;  
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IMachineController;

// 模拟室
recipes.remove(<deepmoblearning:simulation_chamber>);
mods.avaritia.ExtremeCrafting.addShaped("simulation", <deepmoblearning:simulation_chamber> * 1, [[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>], [<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <contenttweaker:meng_hx1>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <circulation_networks:netherforged_crystal>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <contenttweaker:meng_chilun>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <circulation_networks:netherforged_crystal>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:polymer_clay>, <deepmoblearning:machine_casing>],[<deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>, <deepmoblearning:machine_casing>]]);


//==================数据模型演算机==================

val machine as string = "lx_mxmns";
MachineModifier.setMachinePrefix(machine, "§9等级: §57.8");
MachineModifier.setMaxThreads(machine, 1);          // 单线程：同时只允许 1 条配方线程，避免"多线程 × 高并行"过于超模
MachineModifier.setInternalParallelism(machine, 16);

// ===================== 并行升级：科技金卡 =====================
// 每消耗 1 张科技金卡（contenttweaker:meng_kp1），控制器并行 +20；从内置 16 起算，上限 2000。
val MXM_BASE_PARALLEL = 16;
val MXM_PER_CARD = 20;
val MXM_MAX_PARALLEL = 2000;

MachineModifier.addCoreThread(machine, FactoryRecipeThread.createCoreThread("§b并行安装").addRecipe("lx_mxmns_parallel_upgrade"));

// 每条加工配方的 preCheck 都会调用：把 ActiveMachineRecipe.maxParallelism 顶到 16 + 已投入点数。
// 注意：ZenScript 命名函数内看不到脚本顶层 val，函数内必须重新声明常量。
function syncParallel_mxmns(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    val MXM_BASE_PARALLEL = 16;
    val MXM_PER_CARD = 20;
    val MXM_MAX_PARALLEL = 2000;
    val map = ctrl.customData.asMap();
    var points = (isNull(map["lx_mxmns_parallel"]) ? 0 : map["lx_mxmns_parallel"]) as int;
    var newParallel = MXM_BASE_PARALLEL + points;
    if (newParallel > MXM_MAX_PARALLEL) { newParallel = MXM_MAX_PARALLEL; }
    verxParallel.syncCustom(ctrl, recipe, newParallel);
}

MMEvents.onControllerGUIRender(machine, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = ctrl.customData.asMap();
    var info as string[] = [];	
    info += "§9========== 数据模型演算机 ==========";
    if (ctrl.isWorking) {
        info += "§9工作状态:§b工作中";
    } else {
        info += "§9工作状态:§c空闲中";
    }
    val par = isNull(map["lx_mxmns_parallel"]) ? 0 : map["lx_mxmns_parallel"] as int;
    var cur = 16 + par;
    if (cur > 2000) { cur = 2000; }
    info += "§9并行升级:§b" + (par / 20) + " §7张科技金卡（每张 +20）";
    info += "§9当前并行:§b" + cur + " §7/ §b2000";
    info += "§9==============================";      
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, event.controller, true);
});


//烈焰人
RecipeBuilder.newBuilder("lyr", machine, 200, 0)
.addEnergyPerTickInput(2048)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_blaze>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_hellish>)
.addItemOutput(<deepmoblearning:pristine_matter_blaze>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//苦力怕
RecipeBuilder.newBuilder("klp", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_creeper>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_creeper>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//末影龙
RecipeBuilder.newBuilder("myl", machine, 200, 0)
.addEnergyPerTickInput(4096)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_dragon>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_extraterrestrial>)
.addItemOutput(<deepmoblearning:pristine_matter_dragon>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//末影人
RecipeBuilder.newBuilder("myr", machine, 200, 0)
.addEnergyPerTickInput(4096)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_enderman>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_extraterrestrial>)
.addItemOutput(<deepmoblearning:pristine_matter_enderman>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();


//恶魂
RecipeBuilder.newBuilder("eh", machine, 200, 0)
.addEnergyPerTickInput(2048)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_ghast>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_hellish>)
.addItemOutput(<deepmoblearning:pristine_matter_ghast>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//守卫者
RecipeBuilder.newBuilder("swz", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_guardian>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_guardian>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//潜影贝
RecipeBuilder.newBuilder("qyb", machine, 200, 0)
.addEnergyPerTickInput(4096)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_shulker>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_extraterrestrial>)
.addItemOutput(<deepmoblearning:pristine_matter_shulker>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//骷髅
RecipeBuilder.newBuilder("kl", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_skeleton>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_skeleton>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//史莱姆
RecipeBuilder.newBuilder("slm", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_slime>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_slime>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//蜘蛛
RecipeBuilder.newBuilder("zhizhu", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_spider>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_spider>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//女巫
RecipeBuilder.newBuilder("nw", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_witch>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_witch>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//凋零
RecipeBuilder.newBuilder("dl", machine, 200, 0)
.addEnergyPerTickInput(4096)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_wither>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_extraterrestrial>)
.addItemOutput(<deepmoblearning:pristine_matter_wither>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//凋零骷髅
RecipeBuilder.newBuilder("dlkl", machine, 200, 0)
.addEnergyPerTickInput(2048)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_wither_skeleton>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_hellish>)
.addItemOutput(<deepmoblearning:pristine_matter_wither_skeleton>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//僵尸
RecipeBuilder.newBuilder("jiangshi", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_zombie>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_zombie>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//寒冰人
RecipeBuilder.newBuilder("hbr", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_thermal_elemental>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_thermal_elemental>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//巫妖
RecipeBuilder.newBuilder("wyw", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_twilight_forest>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_twilight>)
.addItemOutput(<deepmoblearning:pristine_matter_twilight_forest>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//米诺陶
RecipeBuilder.newBuilder("mnt", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_twilight_swamp>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_twilight>)
.addItemOutput(<deepmoblearning:pristine_matter_twilight_swamp>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//冰雪女王
RecipeBuilder.newBuilder("bxnw", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_twilight_glacier>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_twilight>)
.addItemOutput(<deepmoblearning:pristine_matter_twilight_glacier>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//幻影骑士
RecipeBuilder.newBuilder("hyqs", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_twilight_darkwood>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_twilight>)
.addItemOutput(<deepmoblearning:pristine_matter_twilight_darkwood>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//蓝色史莱姆
RecipeBuilder.newBuilder("slml", machine, 200, 0)
.addEnergyPerTickInput(1024)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_tinker_slime>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_overworldian>)
.addItemOutput(<deepmoblearning:pristine_matter_tinker_slime>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//系统故障
RecipeBuilder.newBuilder("gz", machine, 200, 0)
.addEnergyPerTickInput(4096)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_glitch>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_extraterrestrial>)
.addItemOutput(<deepmoblearning:pristine_matter_glitch>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

//混沌守卫
RecipeBuilder.newBuilder("hws", machine, 200, 0)
.addEnergyPerTickInput(8192)
.addItemInput(<deepmoblearning:polymer_clay>)
.addItemInput(<deepmoblearning:data_model_chaosguardian>.withTag({tier: 4})).setChance(0).setParallelizeUnaffected(true)
.addItemOutput(<deepmoblearning:living_matter_legend>)
.addItemOutput(<deepmoblearning:pristine_matter_chaosguardian>).setChance(0.42)
.addCatalystInput(<draconicadditions:chaotic_energy_core>,
    ["混沌能量注入,提升200%效率"],
    [
        RecipeModifierBuilder.create("modularmachinery:energy", "input", 16, 1, false).build(),
        RecipeModifierBuilder.create("modularmachinery:duration", "input", 0.25, 1, false).build()
    ]).setChance(0)
.addPreCheckHandler(function(event as RecipeCheckEvent) { syncParallel_mxmns(event.controller, event.activeRecipe); })
.build();

// ===================== 并行升级配方 =====================
RecipeBuilder.newBuilder("lx_mxmns_parallel_upgrade", machine, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<contenttweaker:meng_kp1>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val ctrl = event.controller;
        val map = ctrl.customData.asMap();
        var points = (isNull(map["lx_mxmns_parallel"]) ? 0 : map["lx_mxmns_parallel"]) as int;
        if (16 + points >= 2000) {
            event.setFailed("§c并行已达上限 2000！科技金卡不再生效。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var points = (isNull(map["lx_mxmns_parallel"]) ? 0 : map["lx_mxmns_parallel"]) as int;
        var next = points + 20;
        if (next > 1984) { next = 1936; }
        map["lx_mxmns_parallel"] = next;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗 1 张科技金卡，为数据模型演算机增加 20 并行")
    .addRecipeTooltip("[并行安装] 内置 16 并行，上限 2000（最多 100 张科技金卡）")
    .setThreadName("§b并行安装")
    .build();
