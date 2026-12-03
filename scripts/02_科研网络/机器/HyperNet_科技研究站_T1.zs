#priority 100
#loader crafttweaker reloadable

import novaeng.NovaEngUtils;
import novaeng.hypernet.NetNodeCache;
import novaeng.hypernet.ResearchStation;
import novaeng.hypernet.RegistryHyperNet;
import novaeng.hypernet.ComputationCenterCache;
import novaeng.hypernet.ResearchStationType;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;

MMEvents.onControllerGUIRender("research_station_t1", function(event as ControllerGUIRenderEvent) {
    onGUIRender(event);
});

function onGUIRender(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val researchStation = NetNodeCache.getResearchStation(ctrl);

    if (ctrl.ticksExisted % 20 == 0) {
        researchStation.readNBT();
    }

    var info as string[] = [
        utils.getText("gui.research_station.name")
    ];

    if (ctrl.isWorking) {
        info += utils.getText("top.hypernet.computation_point_consumption") + formatFLOPS(researchStation.computationPointConsumption);
    }

    if (researchStation.connected) {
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

function formatFLOPS(tflops as float) as string {
    if (tflops < 1000.0F) {
        return NovaEngUtils.formatFloat(tflops, 1) + "T FloPS";
    }
    return NovaEngUtils.formatFloat(tflops / 1000.0F, 1) + "P FloPS";
}

MachineModifier.setMachinePrefix("research_station_t1", "§9难度: §a2.9");

MachineModifier.setMaxThreads("research_station_t1", 0);

RegistryHyperNet.addResearchStationType(ResearchStationType.create("research_station_t1", 10 * 1000,7.9));
