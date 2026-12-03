#priority 60
#loader crafttweaker

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;

// ============================================================================
// 《科技之境 - VerX》四相龙脉枢纽（lx_dragonvein_hub）
// 定位：龙脉工程终局精炼厂
//   · 四相基因液闭环：龙卵浆 → 稳定 / 觉醒 / 混沌
//   · 龙辉晶体三阶：xhsj7 → xhsj8 → xhsj9
//   · 龙芯九阶：lx1 → lx2 → … → lx9（终供云梦聚合器）
// 结构：config/modularmachinery/machinery/01_加工与制造/四相龙脉枢纽.json
// 线程：10 路；并行：基础 1，上限 2048（11 个并行控制器位，单个 512）
// 加速火把：不支持；并行升级：支持
// ============================================================================

val MACHINE = "lx_dragonvein_hub";

// ============================================================================
// 一、控制器获取
// 已迁至 龙研所.zs（龙研聚合仪 lx_lyjhy 产出）
// ============================================================================

// ============================================================================
// 二、机器参数
// ============================================================================
MachineModifier.setMaxThreads(MACHINE, 10);
MachineModifier.setInternalParallelism(MACHINE, 1);
MachineModifier.setMaxParallelism(MACHINE, 2048);

// ============================================================================
// 三、四相基因液闭环
// ============================================================================

// 青龙 · 木脉：龙卵浆 → 稳定龙系基因液
RecipeBuilder.newBuilder("dv_gene_stable", MACHINE, 200)
    .addEnergyPerTickInput(400000)
    .addFluidInput(<liquid:draconic_egg_slurry> * 1000)
    .addInputs(<appliedenergistics2:material:9>*16,<contenttweaker:item104>,<contenttweaker:bs1>* 2)
    .addFluidOutput(<liquid:stable_dragon_gene> * 1000)
    .setThreadName("§a青龙 · 木脉")
    .setMaxThreads(1)
    .addRecipeTooltip("§7龙卵悬浊浆在催化下析出稳定龙系基因液。")
    .build();

// 白虎 · 金脉：稳定基因液 → 觉醒龙系基因液
RecipeBuilder.newBuilder("dv_gene_awakened", MACHINE, 240)
    .addEnergyPerTickInput(800000)
    .addFluidInput(<liquid:stable_dragon_gene> * 1000)
    .addInputs(<draconicevolution:energy_storage_core>)
    .addFluidOutput(<liquid:awakened_dragon_gene> * 2000)
    .setThreadName("§f白虎 · 金脉")
    .setMaxThreads(1)
    .addRecipeTooltip("§7以神龙能量击穿基因锁，稳定基因液觉醒。")
    .build();

// 朱雀 · 火脉：觉醒基因液 → 混沌龙系基因液
RecipeBuilder.newBuilder("dv_gene_chaotic", MACHINE, 280)
    .addEnergyPerTickInput(1200000)
    .addFluidInput(<liquid:awakened_dragon_gene> * 1000)
    .addItemInput(<contenttweaker:nls8>)
    .addItemInput(<contenttweaker:item212> * 2)
    .addFluidOutput(<liquid:chaotic_dragon_gene> * 1000)
    .setThreadName("§c朱雀 · 火脉")
    .setMaxThreads(1)
    .addRecipeTooltip("§7混沌龙素能量栓与压缩龙素共同作用，基因液彻底混沌化。")
    .build();

// ============================================================================
// 四、龙辉晶体三阶
// ============================================================================

// 玄武 · 水脉：龙辉晶体 · 初阶
RecipeBuilder.newBuilder("dv_xhsj7", MACHINE, 320)
    .addEnergyPerTickInput(1600000)
    .addFluidInput(<liquid:draconic_egg_slurry> * 4000)
    .addFluidInput(<liquid:stable_dragon_gene> * 2000)
    .addItemInput(<contenttweaker:lx2>)
    .addItemOutput(<contenttweaker:xhsj7>)
    .setThreadName("§9玄武 · 水脉")
    .setMaxThreads(1)
    .addRecipeTooltip("§7稳定基因液在二阶龙芯上结晶，得到龙辉晶体。")
    .build();

// 龙辉 · 二阶
RecipeBuilder.newBuilder("dv_xhsj8", MACHINE, 400)
    .addEnergyPerTickInput(2000000)
    .addItemInput(<contenttweaker:xhsj7> * 2)
    .addFluidInput(<liquid:awakened_dragon_gene> * 2000)
    .addItemInput(<contenttweaker:lx4>)
    .addItemOutput(<contenttweaker:xhsj8>)
    .setThreadName("§d龙辉 · 共鸣")
    .setMaxThreads(1)
    .addRecipeTooltip("§7觉醒基因液与四阶龙芯共振，龙辉晶体升阶。")
    .build();

// 龙辉 · 三阶
RecipeBuilder.newBuilder("dv_xhsj9", MACHINE, 500)
    .addEnergyPerTickInput(3000000)
    .addItemInput(<contenttweaker:xhsj8> * 2)
    .addFluidInput(<liquid:chaotic_dragon_gene> * 2000)
    .addItemInput(<contenttweaker:lx6>)
    .addItemOutput(<contenttweaker:xhsj9>)
    .setThreadName("§d龙辉 · 共鸣")
    .setMaxThreads(1)
    .addRecipeTooltip("§7混沌基因液淬炼，龙辉晶体抵达三阶。")
    .build();

// ============================================================================
// 五、龙芯九阶
// ============================================================================

// 地脉 · 二阶
RecipeBuilder.newBuilder("dv_lx2", MACHINE, 200)
    .addEnergyPerTickInput(500000)
    .addItemInput(<contenttweaker:lx1>)
    .addFluidInput(<liquid:stable_dragon_gene> * 1000)
    .addFluidInput(<liquid:draconic_egg_slurry> * 2000)
    .addItemOutput(<contenttweaker:lx2>)
    .setThreadName("§2地脉 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7地脉温养，龙芯完成第一次蜕壳。")
    .build();

// 天脉 · 三阶
RecipeBuilder.newBuilder("dv_lx3", MACHINE, 240)
    .addEnergyPerTickInput(900000)
    .addItemInput(<contenttweaker:lx2>)
    .addItemInput(<contenttweaker:item212> * 4)
    .addItemInput(<contenttweaker:xhsj7>)
    .addItemOutput(<contenttweaker:lx3>)
    .setThreadName("§2地脉 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7压缩龙素与初阶龙辉晶体共同稳固龙芯。")
    .build();

// 龙魂 · 四阶
RecipeBuilder.newBuilder("dv_lx4", MACHINE, 280)
    .addEnergyPerTickInput(1300000)
    .addItemInput(<contenttweaker:lx3>)
    .addFluidInput(<liquid:awakened_dragon_gene> * 1000)
    .addItemInput(<contenttweaker:nls6> * 2)
    .addItemOutput(<contenttweaker:lx4>)
    .setThreadName("§6龙魂 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7觉醒基因液洗炼龙芯，龙魂初醒。")
    .build();

// 四相 · 五阶
RecipeBuilder.newBuilder("dv_lx5", MACHINE, 320)
    .addEnergyPerTickInput(1800000)
    .addItemInput(<contenttweaker:lx4>)
    .addFluidInput(<liquid:chaotic_dragon_gene> * 1000)
    .addItemInput(<contenttweaker:item211>)
    .addItemOutput(<contenttweaker:lx5>)
    .setThreadName("§6龙魂 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7四相之力灌注，龙芯进入五阶。")
    .build();

// 六阶
RecipeBuilder.newBuilder("dv_lx6", MACHINE, 360)
    .addEnergyPerTickInput(2400000)
    .addItemInput(<contenttweaker:lx5>)
    .addItemInput(<contenttweaker:xhsj8> * 2)
    .addItemInput(<contenttweaker:nls7>)
    .addItemOutput(<contenttweaker:lx6>)
    .setThreadName("§5归流 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7二阶龙辉晶体嵌入龙芯，龙脉归流。")
    .build();

// 七阶
RecipeBuilder.newBuilder("dv_lx7", MACHINE, 400)
    .addEnergyPerTickInput(3000000)
    .addItemInput(<contenttweaker:lx6>)
    .addItemInput(<contenttweaker:xhsj9> * 2)
    .addItemInput(<contenttweaker:nls8>)
    .addItemOutput(<contenttweaker:lx7>)
    .setThreadName("§5归流 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7三阶龙辉晶体与混沌龙素能量栓共同淬炼。")
    .build();

// 八阶：四相齐聚
RecipeBuilder.newBuilder("dv_lx8", MACHINE, 480)
    .addEnergyPerTickInput(4000000)
    .addItemInput(<contenttweaker:lx7>)
    .addFluidInput(<liquid:draconic_egg_slurry> * 4000)
    .addFluidInput(<liquid:stable_dragon_gene> * 1000)
    .addFluidInput(<liquid:awakened_dragon_gene> * 1000)
    .addFluidInput(<liquid:chaotic_dragon_gene> * 1000)
    .addItemOutput(<contenttweaker:lx8>)
    .setThreadName("§d四相 · 归流")
    .setMaxThreads(1)
    .addRecipeTooltip("§7青龙、白虎、朱雀、玄武四相基因液齐聚，龙芯八阶。")
    .build();

// 九阶 · 源核
RecipeBuilder.newBuilder("dv_lx9", MACHINE, 600)
    .addEnergyPerTickInput(6000000)
    .addItemInput(<contenttweaker:lx8>)
    .addItemInput(<contenttweaker:item211> * 4)
    .addItemInput(<contenttweaker:item212> * 8)
    .addItemInput(<contenttweaker:xhsj9> * 4)
    .addItemOutput(<contenttweaker:lx9>)
    .setThreadName("§b源核 · 龙芯")
    .setMaxThreads(1)
    .addRecipeTooltip("§7四相归流、龙辉圆满，龙芯九阶源核现世。")
    .build();

// ============================================================================
// 六、说明
// ============================================================================
// · 本文件只新增加工配方与机器参数，不改动机器结构 JSON。
// · 配方并行由结构中的 11 个并行控制器位提供，单个终极并行控制器额定 512，
//   MachineModifier.setMaxParallelism 封顶 2048。
// · 龙芯 lx1 由龙研所产出，lx9 供云梦聚合器使用，中间阶为本机新增。
