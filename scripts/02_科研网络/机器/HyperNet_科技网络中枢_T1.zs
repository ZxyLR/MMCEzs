#priority 100
#loader crafttweaker reloadable

import novaeng.NovaEngUtils;
import novaeng.hypernet.RegistryHyperNet;
import novaeng.hypernet.ComputationCenter;
import novaeng.hypernet.ComputationCenterCache;
import novaeng.hypernet.ComputationCenterType;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;

MMEvents.onControllerGUIRender("computation_center_t1", function(event as ControllerGUIRenderEvent) {
    onGUIRender(event);
});

function onGUIRender(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val processor = ComputationCenter.from(ctrl);
    val type = processor.type;

    if (ctrl.ticksExisted % 20 == 0) {
        processor.readNBT();
    }

    var info as string[] = [
        utils.getText("gui.computation_center.name")
    ];

    if (ctrl.isWorking) {
        info += utils.getText("top.hypernet.online");
        info += utils.getText("top.hypernet.connected") + "§b" + ComputationCenterCache.getTotalConnected() + " §9/ §e" + type.maxConnections;
        info += utils.getText("top.hypernet.computation_point.total") + "§b" +
            formatFLOPS(ComputationCenterCache.getComputationPointConsumption()) +
            " / " +
            formatFLOPS(ComputationCenterCache.getComputationPointGeneration());
    } else {
        info += utils.getText("top.hypernet.offline");
    }

    info += utils.getText("top.hypernet.processor.circuit_durability") + "§a" + processor.circuitDurability + "（" + formatPercent(processor.circuitDurability, type.circuitDurability) + "）";

    info += "§7HyperNet Monitor v1.0";
    info += "§9//////////////////////////////////";

    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
}

function formatPercent(num1 as int, num2 as int) {
    return NovaEngUtils.formatFloat((num1 * 100) as float / num2 as float, 2) + "%";
}

function formatFLOPS(tflops as float) as string {
    if (tflops < 1000.0F) {
        return NovaEngUtils.formatFloat(tflops, 1) + "T FloPS";
    }
    return NovaEngUtils.formatFloat(tflops / 1000.0F, 1) + "P FloPS";
}

MachineModifier.setMachinePrefix("computation_center_t1", "§9难度: §a2.9");

MachineModifier.setMaxThreads("computation_center_t1", 0);

RegistryHyperNet.addComputationCenter("computation_center_t1");

// create(名, 能耗FE/t, 最大连接数, maxComputationPointCarrying, 电路耐久, 最小/最大电路消耗, 消耗概率)
// maxComputationPointCarrying = 网络转发上限：getComputationPointGeneration() 把它当总预算
//   在各数据处理机之间分配（remaining 逐个扣减），所以它就是「网络算力上限」。
// 单位 TFLoPS（1 PFLoPS = 1000 TFLoPS）。
// 2026-10-09：转发上限 800 -> 5000 PFLoPS = 5,000,000 TFLoPS。
//   原值 800 只对齐「1 级矩阵单台上限」，会卡住多台矩阵并网，故放开。
// 2026-10-14：最大连接数 30 -> 80。
RegistryHyperNet.addComputationCenterType(ComputationCenterType.create("computation_center_t1", 5 * 1000,80,5000 * 1000,1000,1,10,0.02F)
    .addFixIngredient(950, <contenttweaker:pcb1>));
