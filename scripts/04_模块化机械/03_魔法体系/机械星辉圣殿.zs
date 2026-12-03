import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;

val MACHINE = "lx_zzzs";

recipes.remove(<modularmachinery:lx_zzzs_factory_controller>);

MachineModifier.setMaxThreads(MACHINE, 13);




// 公共并行升级：原存档键保留，统一五阶安装与共享额度。
verxParallel.setupAllTiers("lx_zzzs", "vxp_lx_zzzs", "zzzsParallelUpgrades", 512, 16, 528, "机械星辉圣殿");

// 天体水晶精炼
RecipeBuilder.newBuilder("sanctum_xhsj1", MACHINE, 100)
    .addEnergyPerTickInput(500000)
    .addItemInput(<astralsorcery:itemcelestialcrystal> * 1)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 1000)
    .addItemOutput(<contenttweaker:xhsj1> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

// 五星座共鸣 · 天辉晶体

RecipeBuilder.newBuilder("sanctum_xhsj2", MACHINE, 200)
    .addEnergyPerTickInput(2000000)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<astralsorcery:itemconstellationpaper>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.aevitas"}})).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:xhsj1> * 1)
    .addItemInput(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.aevitas", crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 4)
    .addItemOutput(<contenttweaker:xhsj2> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_xhsj3", MACHINE, 200)
    .addEnergyPerTickInput(2000000)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<astralsorcery:itemconstellationpaper>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.evorsio"}})).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:xhsj1> * 1)
    .addItemInput(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.evorsio", crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 4)
    .addItemOutput(<contenttweaker:xhsj3> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_xhsj4", MACHINE, 200)
    .addEnergyPerTickInput(2000000)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<astralsorcery:itemconstellationpaper>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.discidia"}})).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:xhsj1> * 1)
    .addItemInput(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.discidia", crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 4)
    .addItemOutput(<contenttweaker:xhsj4> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_xhsj5", MACHINE, 200)
    .addEnergyPerTickInput(2000000)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<astralsorcery:itemconstellationpaper>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.vicio"}})).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:xhsj1> * 1)
    .addItemInput(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.vicio", crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 4)
    .addItemOutput(<contenttweaker:xhsj5> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_xhsj6", MACHINE, 200)
    .addEnergyPerTickInput(2000000)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<astralsorcery:itemconstellationpaper>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.armara"}})).setChance(0).setParallelizeUnaffected(true)
    .addItemInput(<contenttweaker:xhsj1> * 1)
    .addItemInput(<astralsorcery:itemtunedcelestialcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.armara", crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 4)
    .addItemOutput(<contenttweaker:xhsj6> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

// 五星座无瑕天体水晶

RecipeBuilder.newBuilder("sanctum_wxsj_aevitas", MACHINE, 300)
    .addEnergyPerTickInput(8000000)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.aevitas", collectorType: 1, crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 25).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<contenttweaker:xhsj2> * 9)
    .addItemOutput(<contenttweaker:wxsj1> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_wxsj_evorsio", MACHINE, 300)
    .addEnergyPerTickInput(8000000)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.evorsio", collectorType: 1, crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 25).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<contenttweaker:xhsj3> * 9)
    .addItemOutput(<contenttweaker:wxsj3> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_wxsj_discidia", MACHINE, 300)
    .addEnergyPerTickInput(8000000)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.discidia", collectorType: 1, crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 25).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<contenttweaker:xhsj4> * 9)
    .addItemOutput(<contenttweaker:wxsj4> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_wxsj_vicio", MACHINE, 300)
    .addEnergyPerTickInput(8000000)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.vicio", collectorType: 1, crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 25).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<contenttweaker:xhsj5> * 9)
    .addItemOutput(<contenttweaker:wxsj5> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();

RecipeBuilder.newBuilder("sanctum_wxsj_armara", MACHINE, 300)
    .addEnergyPerTickInput(8000000)
    .addItemInput(<astralsorcery:blockcelestialcollectorcrystal>.withTag({astralsorcery: {constellationName: "astralsorcery.constellation.armara", collectorType: 1, crystalProperties: {size: 900, purity: 100, collectiveCapability: 100}}}) * 25).setChance(0).setParallelizeUnaffected(true)
    .addFluidInput(<liquid:astralsorcery.liquidstarlight> * 10000)
    .addItemInput(<contenttweaker:xhsj6> * 9)
    .addItemOutput(<contenttweaker:wxsj2> * 1)
    .setMaxThreads(1)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        verxParallel.sync(event.controller, event.activeRecipe, "lx_zzzs");
    })
    .build();
