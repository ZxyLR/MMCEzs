#loader crafttweaker reloadable

import mods.modularmachinery.RecipeBuilder;     
import mods.modularmachinery.RecipePrimer; 
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.SmartInterfaceType;

// §l§5中子凝流矩阵
recipes.remove(<modularmachinery:zzlt_controller>);
mods.avaritia.ExtremeCrafting.addShaped("zzwdykzq", <modularmachinery:zzlt_controller> * 1, [[<quantumstorage:multistorage:3>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <quantumstorage:multistorage:3>], [<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <super_solar_panels:machines:15>, <contenttweaker:meng_zujian>, <super_solar_panels:machines:47>, <contenttweaker:meng_zujian>, <super_solar_panels:machines:15>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <super_solar_panels:machines:15>, <super_solar_panels:machines:47>, <denseneutroncollectors:compressed_neutron_collector>, <super_solar_panels:machines:47>, <super_solar_panels:machines:15>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <super_solar_panels:machines:15>, <contenttweaker:meng_zujian>, <contenttweaker:meng_ny1>, <contenttweaker:meng_zujian>, <super_solar_panels:machines:15>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <super_solar_panels:machines:15>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<draconicevolution:wyvern_energy_core>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <contenttweaker:meng_hx2>, <draconicevolution:wyvern_energy_core>],[<quantumstorage:multistorage:3>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <draconicevolution:wyvern_energy_core>, <quantumstorage:multistorage:3>]]);

# 智能数据接口初始化
MachineModifier.addSmartInterfaceType("zzlt",
    SmartInterfaceType.create("mode", 0)
);

//模式1
RecipeBuilder.newBuilder("zz1", "zzlt", 1)
.addEnergyPerTickInput(249600000)
.addSmartInterfaceDataInput("mode", 1, 1)
.addFluidOutput(<liquid:neutron>*4)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<mets:thorium_scrap>,["减少35%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.65, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();

//模式2
RecipeBuilder.newBuilder("zz2", "zzlt", 1)
.addEnergyPerTickInput(998400000)
.addSmartInterfaceDataInput("mode", 2, 2)
.addFluidOutput(<liquid:neutron>*16)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<mets:thorium_scrap>,["减少35%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.65, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();

//模式3
RecipeBuilder.newBuilder("zz3", "zzlt", 1)
.addEnergyPerTickInput(1996800000)
.addSmartInterfaceDataInput("mode", 3, 3)
.addFluidOutput(<liquid:neutron>*32)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<mets:thorium_scrap>,["减少35%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.65, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();

//模式4
RecipeBuilder.newBuilder("zz4", "zzlt", 1)
.addEnergyPerTickInput(3993600000)
.addSmartInterfaceDataInput("mode", 4, 4)
.addFluidOutput(<liquid:neutron>*64)
.addCatalystInput(<ic2:crafting:23>,["减少8%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.92, 1, false).build()])
.addCatalystInput(<ore:itemScrapBox>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0.35)
.addCatalystInput(<mets:thorium_scrap>,["减少35%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.65, 1, false).build()]).setChance(0.35)
.addCatalystInput(<avaritia:resource:5>,["减少15%能源需求"], [RecipeModifierBuilder.create("modularmachinery:energy", "input", 0.85, 1, false).build()]).setChance(0)
.build();

