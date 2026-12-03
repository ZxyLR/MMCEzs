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

MMEvents.onControllerGUIRender("research_station_t2", function(event as ControllerGUIRenderEvent) {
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

MachineModifier.setMachinePrefix("research_station_t2", "§9难度: §a3.5");

MachineModifier.setMaxThreads("research_station_t2", 0);

//注册为研究站类型：能耗 40000 FE/t，科技等级上限 9.9（t1 为 10000 / 7.9）
//注册后由 HyperNetRecipeManager 自动生成 research_station_t2_working 配方与核心线程
RegistryHyperNet.addResearchStationType(ResearchStationType.create("research_station_t2", 40 * 1000, 9.9));
