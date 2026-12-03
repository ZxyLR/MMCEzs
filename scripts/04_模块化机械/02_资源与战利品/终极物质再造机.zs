#loader crafttweaker reloadable
import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer; 
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.SmartInterfaceType;


// ==================== 能耗基准（2026-10-30 下调） ====================
// 玩家反馈电力成本过高。基准：原版 IC2 质量发生器 4,000,000 RF 换 1 mB UU 物质。
// 本机统一按「原版 ×4 = 16,000,000 RF / mB」计价，四种模式单位成本完全一致：
//   模式 1：1 mB   16,000,000 RF/t（1 tick）  = 16M/mB
//   模式 2：2 mB   32,000,000 RF/t            = 16M/mB
//   模式 3：8 mB  128,000,000 RF/t            = 16M/mB
//   模式 4：32 mB 512,000,000 RF/t            = 16M/mB
// 说明：配方时长均为 1 tick，所以 addEnergyPerTickInput 的数值 = 单次合成总耗。
//   调价时改这四个数字即可，但请保持「RF/t ÷ mB = 16,000,000」这条比例。
// 旧值（已废弃）：32M / 128M / 512M / 2048M —— 
// 催化剂仍按原样叠加折扣：8% + 15% + 15%（全开约 0.665 倍，即 ≈10.6M/mB）。
// ==============================================================


# 智能数据接口初始化
MachineModifier.addSmartInterfaceType("uuwz",
    SmartInterfaceType.create("mode", 0)
);


//UU物质模式1
RecipeBuilder.newBuilder("UU1", "uuwz", 1)
.addEnergyPerTickInput(16000000)
.addSmartInterfaceDataInput("mode", 1, 1)
.addFluidOutput(<liquid:ic2uu_matter>)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();



//UU物质模式2
RecipeBuilder.newBuilder("UU2", "uuwz", 1)
.addEnergyPerTickInput(32000000)
.addSmartInterfaceDataInput("mode", 2, 2)
.addFluidOutput(<liquid:ic2uu_matter>*2)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();




//UU物质模式3
RecipeBuilder.newBuilder("UU3", "uuwz", 1)
.addEnergyPerTickInput(128000000)
.addSmartInterfaceDataInput("mode", 3, 3)
.addFluidOutput(<liquid:ic2uu_matter>*8)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();




//UU物质模式4
RecipeBuilder.newBuilder("UU4", "uuwz", 1)
.addEnergyPerTickInput(512000000)
.addSmartInterfaceDataInput("mode", 4, 4)
.addFluidOutput(<liquid:ic2uu_matter>*32)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();
