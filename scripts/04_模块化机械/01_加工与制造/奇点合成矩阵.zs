import crafttweaker.item.IItemStack;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;

// ===================== 配置变量 =====================
val ENERGY_PER_TICK = 1000000 ;
val PROCESS_TIME = 15;
val ENERGY_PER_TICK_MAX = 100000000 ;
val PROCESS_TIME_MAX = 20;
val MACHINE_ID = "HECHENG";
val MAX_THREADS = 1;
val MAX_HCSL = 576;
val MAX_KW = 64;
val MAX_CS1 = 17150;
val MAX_CS2 = 17850;
val MAX_CS3 = 16450;
val MAX_CS4 = 18550;
val MAX_YS = 1;

// ===================== 基础设置 =====================

MachineModifier.setInternalParallelism(MACHINE_ID, 128);
MachineModifier.setMaxThreads(MACHINE_ID, 16);

// 奇点合成矩阵控制器
recipes.remove(<modularmachinery:hecheng_controller>);
mods.avaritia.ExtremeCrafting.addShaped("NAMEPLACEHOLDER5832", <modularmachinery:hecheng_controller> * 1, [[<threng:material:13>, <threng:big_assembler:4>, <threng:material:13>, <contenttweaker:meng_hx1>, <environmentaltech:laser_core>, <contenttweaker:meng_hx1>, <threng:material:13>, <threng:big_assembler:4>, <threng:material:13>], [<threng:big_assembler:4>, <threng:big_assembler:3>, <threng:big_assembler:4>, <gravisuite:crafting:2>, <environmentaltech:laser_core>, <gravisuite:crafting:2>, <threng:big_assembler:4>, <threng:big_assembler:3>, <threng:big_assembler:4>],[<threng:material:13>, <threng:big_assembler:4>, <threng:material:13>, <contenttweaker:meng_hx2>, <environmentaltech:laser_core>, <contenttweaker:meng_hx2>, <threng:material:13>, <threng:big_assembler:4>, <threng:material:13>],[<mekanism:controlcircuit:4>, <gravisuite:crafting:2>, <mekanism:controlcircuit:4>, <avaritia:singularity:0>, <avaritia:singularity:0>, <avaritia:singularity:0>, <mekanism:controlcircuit:4>, <gravisuite:crafting:2>, <mekanism:controlcircuit:4>],[<contenttweaker:meng_hx1>, <contenttweaker:meng_zujian>, <contenttweaker:meng_hx2>, <avaritia:singularity:0>, <contenttweaker:meng_hexin>, <avaritia:singularity:0>, <contenttweaker:meng_hx2>, <contenttweaker:meng_zujian>, <contenttweaker:meng_hx1>],[<mekanism:controlcircuit:4>, <gravisuite:crafting:2>, <mekanism:controlcircuit:4>, <avaritia:singularity:0>, <avaritia:singularity:0>, <avaritia:singularity:0>, <mekanism:controlcircuit:4>, <gravisuite:crafting:2>, <mekanism:controlcircuit:4>],[<threng:material:13>, <threng:big_assembler:4>, <threng:material:13>, <contenttweaker:meng_hx2>, <environmentaltech:laser_core>, <contenttweaker:meng_hx2>, <threng:material:13>, <threng:big_assembler:4>, <threng:material:13>],[<threng:big_assembler:4>, <threng:big_assembler:3>, <threng:big_assembler:4>, <gravisuite:crafting:2>, <environmentaltech:laser_core>, <gravisuite:crafting:2>, <threng:big_assembler:4>, <threng:big_assembler:3>, <threng:big_assembler:4>],[<threng:material:13>, <threng:big_assembler:4>, <threng:material:13>, <contenttweaker:meng_hx1>, <environmentaltech:laser_core>, <contenttweaker:meng_hx1>, <threng:material:13>, <threng:big_assembler:4>, <threng:material:13>]]);


// ===================== 配方定义 =====================

// ========== HC_1 基础配方（铁） ==========
RecipeBuilder.newBuilder("HC_1", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotIron>*MAX_HCSL)
    .addItemOutput(<ore:blockIron>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_1 奇点配方（铁）- 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_1_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockIron>*MAX_CS2)
    .addItemOutput(<avaritia:singularity>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_2 基础配方（铜） ==========
RecipeBuilder.newBuilder("HC_2", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotCopper>*MAX_HCSL)
    .addItemOutput(<ore:blockCopper>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_2 奇点配方（铜）- 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_2_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockCopper>*MAX_CS2)
    .addItemOutput(<avaritia:singularity:5>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_3 基础配方（钛）- 合成常数1 ==========
RecipeBuilder.newBuilder("HC_3", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotTitanium>*MAX_HCSL)
    .addItemOutput(<ore:blockTitanium>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_3 奇点配方（钛）- 合成常数1 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_3_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockTitanium>*MAX_CS1)
    .addItemOutput(<jaopca:item_singularitytitanium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_4 基础配方（锡）- 1785 ==========
RecipeBuilder.newBuilder("HC_4", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotTin>*MAX_HCSL)
    .addItemOutput(<ore:blockTin>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_4 奇点配方（锡）- 1785 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_4_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockTin>*17850)
    .addItemOutput(<avaritia:singularity:6>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_5 基础配方（蕴魔秘银）- 17150 ==========
RecipeBuilder.newBuilder("HC_5", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotMithril>*MAX_HCSL)
    .addItemOutput(<ore:blockMithril>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_5 奇点配方（蕴魔秘银）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_5_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockMithril>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitymithril>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_6 基础配方（铀）- 17150 ==========
RecipeBuilder.newBuilder("HC_6", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotUranium>*MAX_HCSL)
    .addItemOutput(<ore:blockUranium>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_6 奇点配方（铀）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_6_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockUranium>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityuranium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_7 基础配方（黄玉）- 17150 ==========
RecipeBuilder.newBuilder("HC_7", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemTopaz>*MAX_HCSL)
    .addItemOutput(<ore:blockTopaz>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_7 奇点配方（黄玉）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_7_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockTopaz>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitytopaz>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_8 基础配方（橄榄石）- 17150 ==========
RecipeBuilder.newBuilder("HC_8", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemPeridot>*MAX_HCSL)
    .addItemOutput(<ore:blockPeridot>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_8 奇点配方（橄榄石）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_8_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockPeridot>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityperidot>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_9 基础配方（硼）- 17150 ==========
RecipeBuilder.newBuilder("HC_9", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotBoron>*MAX_HCSL)
    .addItemOutput(<ore:blockBoron>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_9 奇点配方（硼）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_9_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockBoron>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityboron>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_10 基础配方（金）- 16450 ==========
RecipeBuilder.newBuilder("HC_10", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotGold>*MAX_HCSL)
    .addItemOutput(<ore:blockGold>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_10 奇点配方（金）- 16450 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_10_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockGold>*MAX_CS3)
    .addItemOutput(<avaritia:singularity:1>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_11 基础配方（铝）- 17150 ==========
RecipeBuilder.newBuilder("HC_11", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotAluminum>*MAX_HCSL)
    .addItemOutput(<ore:blockAluminum>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_11 奇点配方（铝）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_11_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockAluminum>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityaluminium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_12 基础配方（阿迪特）- 17150 ==========
RecipeBuilder.newBuilder("HC_12", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotArdite>*MAX_HCSL)
    .addItemOutput(<ore:blockArdite>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_12 奇点配方（阿迪特）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_12_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockArdite>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityardite>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_13 基础配方（镍）- 17150 ==========
RecipeBuilder.newBuilder("HC_13", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotNickel>*MAX_HCSL)
    .addItemOutput(<ore:blockNickel>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_13 奇点配方（镍）- 17150 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_13_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockNickel>*MAX_CS2)
    .addItemOutput(<avaritia:singularity:9>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_14 基础配方（锇）- 17150 ==========
RecipeBuilder.newBuilder("HC_14", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotOsmium>*MAX_HCSL)
    .addItemOutput(<ore:blockOsmium>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_14 奇点配方（锇）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_14_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockOsmium>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityosmium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_15 基础配方（龙锭-龙之研究）- 17150 ==========
RecipeBuilder.newBuilder("HC_15", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotDraconium>*MAX_HCSL)
    .addItemOutput(<ore:blockDraconium>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_15 奇点配方（龙锭-龙之研究）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_15_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockDraconium>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitydraconium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_16 基础配方（钴）- 17150 ==========
RecipeBuilder.newBuilder("HC_16", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotCobalt>*MAX_HCSL)
    .addItemOutput(<ore:blockCobalt>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_16 奇点配方（钴）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_16_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockCobalt>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitycobalt>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_17 基础配方（紫水晶）- 17150 ==========
RecipeBuilder.newBuilder("HC_17", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemAmethyst>*MAX_HCSL)
    .addItemOutput(<ore:blockAmethyst>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_17 奇点配方（紫水晶）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_17_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockAmethyst>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityamethyst>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_18 基础配方（红石）- 18550 ==========
RecipeBuilder.newBuilder("HC_18", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:dustRedstone>*MAX_HCSL)
    .addItemOutput(<ore:blockRedstone>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_18 奇点配方（红石）- 18550 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_18_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockRedstone>*MAX_CS4)
    .addItemOutput(<avaritia:singularity:3>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_19 基础配方（磷灰石）- 17150 ==========
//RecipeBuilder.newBuilder("HC_19", MACHINE_ID, PROCESS_TIME)
//    .addEnergyPerTickInput(ENERGY_PER_TICK)
//    .addItemInput(<ore:gemApatite>*MAX_HCSL)
//    .addItemOutput(<ore:blockApatite>*MAX_KW)
//    .setMaxThreads(MAX_THREADS)
//    .build();



// ========== HC_20 基础配方（石英）- 16450 ==========
RecipeBuilder.newBuilder("HC_20", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemQuartz>*MAX_HCSL)
    .addItemOutput(<ore:blockQuartz>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_20 奇点配方（石英）- 16450 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_20_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockQuartz>*MAX_CS3)
    .addItemOutput(<avaritia:singularity:4>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_21 基础配方（锂）- 17150 ==========
RecipeBuilder.newBuilder("HC_21", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotLithium>*MAX_HCSL)
    .addItemOutput(<ore:blockLithium>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_21 奇点配方（锂）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_21_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockLithium>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitylithium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_22 基础配方（蓝宝石）- 17150 ==========
RecipeBuilder.newBuilder("HC_22", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemSapphire>*MAX_HCSL)
    .addItemOutput(<ore:blockSapphire>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_22 奇点配方（蓝宝石）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_22_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockSapphire>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitysapphire>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_23 基础配方（红宝石）- 17150 ==========
RecipeBuilder.newBuilder("HC_23", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemRuby>*MAX_HCSL)
    .addItemOutput(<ore:blockRuby>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_23 奇点配方（红宝石）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_23_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockRuby>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityruby>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_24 基础配方（煤炭）- 17150 ==========
RecipeBuilder.newBuilder("HC_24", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:coal>*MAX_HCSL)
    .addItemOutput(<ore:blockCoal>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_24 奇点配方（煤炭）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_24_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockCoal>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitycoal>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_25 基础配方（青金石）- 16450 ==========
RecipeBuilder.newBuilder("HC_25", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemLapis>*MAX_HCSL)
    .addItemOutput(<ore:blockLapis>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_25 奇点配方（青金石）- 16450 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_25_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockLapis>*MAX_CS3)
    .addItemOutput(<avaritia:singularity:2>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_26 基础配方（铅）- 17150 ==========
RecipeBuilder.newBuilder("HC_26", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotLead>*MAX_HCSL)
    .addItemOutput(<ore:blockLead>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_26 奇点配方（铅）- 17150 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_26_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockLead>*MAX_CS2)
    .addItemOutput(<avaritia:singularity:7>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_27 基础配方（银）- 17150 ==========
RecipeBuilder.newBuilder("HC_27", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotSilver>*MAX_HCSL)
    .addItemOutput(<ore:blockSilver>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_27 奇点配方（银）- 17150 - 无尽贪婪 ==========
RecipeBuilder.newBuilder("HC_27_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockSilver>*MAX_CS2)
    .addItemOutput(<avaritia:singularity:8>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_28 基础配方（琥珀）- 1716 ==========
RecipeBuilder.newBuilder("HC_28", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemAmber>*MAX_HCSL)
    .addItemOutput(<ore:blockAmber>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_28 奇点配方（琥珀）- 1716 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_28_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockAmber>*17150)
    .addItemOutput(<jaopca:item_singularityamber>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_29 基础配方（坦桑石）- 17150 ==========
RecipeBuilder.newBuilder("HC_29", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemTanzanite>*MAX_HCSL)
    .addItemOutput(<ore:blockTanzanite>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_29 奇点配方（坦桑石）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_29_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockTanzanite>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitytanzanite>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_30 基础配方（下届合金）- 17150 ==========
RecipeBuilder.newBuilder("HC_30", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotAncientDebris>*MAX_HCSL)
    .addItemOutput(<ore:blockAncientDebris>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_30 奇点配方（下届合金）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_30_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockAncientDebris>*MAX_CS2)
    .addItemOutput(<ore:singularityAncientDebris>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_31 基础配方（镁）- 17150 ==========
RecipeBuilder.newBuilder("HC_31", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:ingotMagnesium>*MAX_HCSL)
    .addItemOutput(<ore:blockMagnesium>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_31 奇点配方（镁）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_31_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<ore:blockMagnesium>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitymagnesium>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_32 基础配方（粘土）- 17150 ==========
RecipeBuilder.newBuilder("HC_32", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<minecraft:clay_ball>*512)
    .addItemOutput(<minecraft:clay>*128)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_32 奇点配方（粘土）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_32_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<minecraft:clay_ball>*4287)
    .addItemOutput(<avaritia:singularity:10>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_33 基础配方（星辉）- 17150 ==========
RecipeBuilder.newBuilder("HC_33", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:dustAstralStarmetal>*MAX_HCSL)
    .addItemOutput(<jaopca:block_blockastralstarmetal>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_33 奇点配方（星辉）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_33_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<jaopca:block_blockastralstarmetal>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityastralstarmetal>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_34 基础配方（海蓝宝石）- 17150 ==========
RecipeBuilder.newBuilder("HC_34", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemAquamarine>*MAX_HCSL)
    .addItemOutput(<jaopca:block_blockaquamarine>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_34 奇点配方（海蓝宝石）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_34_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<jaopca:block_blockaquamarine>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityaquamarine>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_35 基础配方（赛特斯）- 17150 ==========
RecipeBuilder.newBuilder("HC_35", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:material>*MAX_HCSL)
    .addItemOutput(<jaopca:block_blockcertusquartz>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_35 奇点配方（赛特斯）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_35_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<jaopca:block_blockcertusquartz>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitycertusquartz>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_36 基础配方（C赛特斯）- 17150 ==========
RecipeBuilder.newBuilder("HC_36", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<appliedenergistics2:material:1>*MAX_HCSL)
    .addItemOutput(<jaopca:block_blockchargedcertusquartz>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_36 奇点配方（C赛特斯）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_36_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<jaopca:block_blockchargedcertusquartz>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitychargedcertusquartz>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_37 基础配方（空间）- 17150 ==========
RecipeBuilder.newBuilder("HC_37", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemDimensionalShard>*MAX_HCSL)
    .addItemOutput(<jaopca:block_blockdimensionalshard>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_37 奇点配方（空间）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_37_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<jaopca:block_blockdimensionalshard>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularitydimensionalshard>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_38 基础配方（氟石）- 17150 ==========
RecipeBuilder.newBuilder("HC_38", MACHINE_ID, PROCESS_TIME)
    .addEnergyPerTickInput(ENERGY_PER_TICK)
    .addItemInput(<ore:gemFluorite>*MAX_HCSL)
    .addItemOutput(<jaopca:block_blockfluorite>*MAX_KW)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_38 奇点配方（氟石）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_38_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<jaopca:block_blockfluorite>*MAX_CS2)
    .addItemOutput(<jaopca:item_singularityfluorite>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_39 奇点配方（奇点）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_39_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<avaritia:singularity>*10000)
    .addItemOutput(<extendedcrafting:singularity_ultimate>)
    .setMaxThreads(MAX_THREADS)
    .build();

// ========== HC_40 奇点配方（终极）- 17150 - JAOPCA ==========
RecipeBuilder.newBuilder("HC_40_2", MACHINE_ID, PROCESS_TIME_MAX)
    .addEnergyPerTickInput(ENERGY_PER_TICK_MAX)
    .addItemInput(<extendedcrafting:singularity_ultimate>*8)
    .addItemInput(<eternalsingularity:eternal_singularity>)
    .addItemOutput(<extendedcrafting:material:32>)
    .setMaxThreads(MAX_THREADS)
    .build();