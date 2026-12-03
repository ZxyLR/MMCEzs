
#priority 100
#loader crafttweaker reloadable

import novaeng.hypernet.RegistryHyperNet;
import mods.modularmachinery.MachineModifier;
import novaeng.hypernet.ComputationCenterType;
import novaeng.hypernet.DatabaseType;
import novaeng.hypernet.ResearchStationType;
import novaeng.hypernet.DataProcessorType;
import mods.modularmachinery.MachineUpgradeHelper;
import novaeng.hypernet.upgrade.type.ProcessorModuleRAMType;
import novaeng.hypernet.upgrade.type.ProcessorModuleCPUType;
import novaeng.hypernet.upgrade.type.ProcessorModuleGPUType;

//HyperNet 数据处理计算机 CPU 模块 (等级1)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:cpu1>); 
ProcessorModuleCPUType.create(1000000, 1000000,  20 * 1000, 1.0F).register(
        "cpu1", "§3原始处理器模块 §b(等级1)", 4.0F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:cpu1>, "cpu1");

//HyperNet 数据处理计算机 CPU 模块 (等级2)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:cpu2>);
ProcessorModuleCPUType.create(1000000, 1000000,  90 * 1000, 5.0F).register(
        "cpu2", "§b先进处理器模块 §9(等级2)", 6.8F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:cpu2>, "cpu2");

//HyperNet 数据处理计算机 CPU 模块 (等级3)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:cpu3>);
ProcessorModuleCPUType.create(1000000, 1000000, 200 * 1000, 60.0F).register(
        "cpu3", "§2生物处理器模块 §6(等级3)", 8.7F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:cpu3>, "cpu3");

//HyperNet 数据处理计算机 CPU 模块 (等级4)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:cpu4>);
ProcessorModuleCPUType.create(1000000, 1000000, 7.0F * 1000 * 1000, 675.0F).register(
        "cpu4", "§e光子处理器模块 §c(等级4)", 11.0F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:cpu4>, "cpu4");

//HyperNet 数据处理计算机 CPU 模块 (等级5)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:cpu5>);
ProcessorModuleCPUType.create(1000000, 1000000, 15.0F * 1000 * 1000, 2000.0F).register(
        "cpu5", "§e中子处理器模块 §c(等级5)", 14.0F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:cpu5>, "cpu5");

//HyperNet 数据处理计算机 GPU 模块 (等级1)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:gpu1>);
ProcessorModuleGPUType.createGPUType(1000000, 1000000, 300 * 1000,  25.0F).register(
        "gpu1", "§b先进图形处理器模块 §9(等级1)", 7.0F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:gpu1>, "gpu1");

//HyperNet 数据处理计算机 GPU 模块 (等级2)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:gpu2>);
ProcessorModuleGPUType.createGPUType(1000000, 1000000, 1 * 1000 * 1000,  375.0F).register(
        "gpu2", "§2生物图形处理器模块 §6(等级2)", 9.2F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:gpu2>, "gpu2");

//HyperNet 数据处理计算机 GPU 模块 (等级3)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:gpu3>);
ProcessorModuleGPUType.createGPUType(1000000, 1000000, 70 * 1000 * 1000, 4.0F * 1250.0F).register(
        "gpu3", "§9量子图形处理器模块 §c(等级3)", 11.3F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:gpu3>, "gpu3");

//HyperNet 数据处理计算机内存模块 (等级1)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:ram1>);
ProcessorModuleRAMType.create(1000000, 1000000, 2 * 1000, 2.0F).register(
        "ram1", "§5内存§9模块 §b(等级1)", 4.0F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:ram1>, "ram1");


//HyperNet 数据处理计算机内存模块 (等级2)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:ram2>);
                             
ProcessorModuleRAMType.create(1000000, 1000000, 20 * 1000, 10.0F).register(
        "ram2", "§5内存§9模块 §9(等级2)", 6.4F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:ram2>, "ram2");


//HyperNet 数据处理计算机内存模块 (等级3)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:ram3>);
ProcessorModuleRAMType.create(1000000, 1000000, 150 * 1000, 125.0F).register(
        "ram3", "§5内存§9模块 §5(等级3)", 8.4F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:ram3>, "ram3");

//HyperNet 数据处理计算机内存模块 (等级4)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:ram4>);
ProcessorModuleRAMType.create(1000000, 1000000, 1000 * 1000, 1250.0F).register(
        "ram4", "§5内存§9模块 §6(等级4)", 9.7F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:ram4>, "ram4");

//HyperNet 数据处理计算机内存模块 (等级5)
MachineUpgradeHelper.registerSupportedItem(<contenttweaker:ram5>);
ProcessorModuleRAMType.create(1000000, 1000000, 15.0F * 1000 * 1000, 10 * 1250.0F).register(
        "ram5", "§5内存§9模块 §c(等级5)", 11.2F
);
MachineUpgradeHelper.addFixedUpgrade(<contenttweaker:ram5>, "ram5");