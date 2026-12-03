#priority 100
#loader crafttweaker reloadable

import novaeng.NovaEngUtils;
import novaeng.hypernet.NetNodeCache;
import novaeng.hypernet.RegistryHyperNet;
import novaeng.hypernet.ComputationCenterCache;
import novaeng.hypernet.DatabaseType;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;

MMEvents.onControllerGUIRender("database_t1", function(event as ControllerGUIRenderEvent) {
    onGUIRender(event);
});

function onGUIRender(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val database = NetNodeCache.getDatabase(ctrl);

    if (ctrl.ticksExisted % 10 == 0) {
        database.readNBT();
    }

    var info as string[] = [
        utils.getText("gui.database.name")
    ];

    info += utils.getText("top.hypernet.database.stored.research") + database.storedResearchCognition.length + " / " + database.type.maxResearchDataStoreSize;

    if (database.connected) {
        info += utils.getText("top.hypernet.online");
        info += utils.getText("top.hypernet.computation_point.total") + "§b" +
            formatFLOPS(ComputationCenterCache.getComputationPointConsumption()) +
            " / " +
            formatFLOPS(ComputationCenterCache.getComputationPointGeneration());
    } else {
        info += utils.getText("top.hypernet.offline");
    }

    info += "§7HyperNet Monitor v1.0";
    info += "§9//////////////////////////////";

    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
}

function formatPercent(num1 as float, num2 as float) {
    return NovaEngUtils.formatFloat((num1 * 100) as float / num2 as float, 2) + "%";
}

function formatFLOPS(tflops as float) as string {
    if (tflops < 1000.0F) {
        return NovaEngUtils.formatFloat(tflops, 1) + "T FloPS";
    }
    return NovaEngUtils.formatFloat(tflops / 1000.0F, 1) + "P FloPS";
}

MachineModifier.setMachinePrefix("database_t1", "§9难度: §a2.8");

MachineModifier.setMaxThreads("database_t1", 0);

RegistryHyperNet.addDatabaseType(DatabaseType.create("database_t1", 5 * 1000, 60));
