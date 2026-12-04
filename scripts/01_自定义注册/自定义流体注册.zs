#priority 1000
#loader contenttweaker
import mods.contenttweaker.VanillaFactory;
import mods.contenttweaker.Fluid;
import mods.contenttweaker.Color;
import crafttweaker.liquid.ILiquidDefinition;
import crafttweaker.game.IGame;

function RegFluidSimplified(regName as string, color as int, applyColorEffect as bool) {    
    var fluid as Fluid = VanillaFactory.createFluid(regName, color);    
    fluid.colorize = applyColorEffect;    
    fluid.stillLocation = "contenttweaker:fluids/" + regName;
    fluid.flowingLocation = "contenttweaker:fluids/" + regName;
    fluid.register();    
}
// 注册流体
RegFluidSimplified("stellar_core_plasma_liquid", 0xFFFFFF, false);
RegFluidSimplified("molten_supercritical_infinity_liquid", 0xFFFFFF, false);
RegFluidSimplified("lt3_liquid", 0xFFFFFF, false);

// 磁约束聚变主腔专用工质，使用 ContentTweaker 自带流体贴图。
val fusionSteam as Fluid = VanillaFactory.createFluid("verx_fusion_steam", 0x9ADDFE);
fusionSteam.gaseous = true;
fusionSteam.register();

function Fluidcreate(regName as string, color as int, applyColorEffect as bool) {    
    var fluid as Fluid = VanillaFactory.createFluid(regName, color);    
    fluid.colorize = applyColorEffect;    
    fluid.stillLocation = "base:fluids/molten";
    fluid.flowingLocation = "base:fluids/molten_flowing";
    fluid.register();    
}
// 注册流体
//蚀刻液
Fluidcreate("dlbsky_liquid", 0x3fcf4c, true);

// 初级离心产物：龙卵悬浊浆（匠魂熔体纹理 + 着色，暗紫偏品红）
Fluidcreate("draconic_egg_slurry", 0x8E1A7A, true);

// 龙系基因液（匠魂熔体纹理 + 着色）
Fluidcreate("stable_dragon_gene", 0xB44DFF, true);      // 稳定 · 亮紫
Fluidcreate("awakened_dragon_gene", 0xFF8C1A, true);    // 觉醒 · 橙
Fluidcreate("chaotic_dragon_gene", 0x4A4A4A, true);     // 混沌 · 深灰

// 占位流体 ×10（色谱轮询：HSV 饱和度/明度取满，色相 0~324° 每 36° 一档）
Fluidcreate("placeholder_fluid_1", 0xFF0000, true);     // 红
Fluidcreate("placeholder_fluid_2", 0xFF9900, true);     // 橙
Fluidcreate("placeholder_fluid_3", 0xCCFF00, true);     // 黄绿
Fluidcreate("placeholder_fluid_4", 0x33FF00, true);     // 草绿
Fluidcreate("placeholder_fluid_5", 0x00FF66, true);     // 青绿
Fluidcreate("placeholder_fluid_6", 0x00FFFF, true);     // 青
Fluidcreate("placeholder_fluid_7", 0x0066FF, true);     // 蓝
Fluidcreate("placeholder_fluid_8", 0x3300FF, true);     // 靛
Fluidcreate("placeholder_fluid_9", 0xCC00FF, true);     // 紫
Fluidcreate("placeholder_fluid_10", 0xFF0099, true);    // 品红
