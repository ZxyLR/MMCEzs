import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;

function liveStatus(event as ControllerGUIRenderEvent) as string {
    val ctrl = event.controller;
    val status = ctrl.isWorking ? "§a运行中" : "§7待机";
    return status + " §7· 活跃配方 §f" + verxLib.countActiveRecipes(ctrl);
}

MMEvents.onControllerGUIRender("lx_cqyjs", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [
        "§b§l苍穹研究所",
        "§7工作状态: " + liveStatus(event)
    ];
    event.extraInfo = verxLib.appendTorchHud(info, ctrl);
});

MMEvents.onControllerGUIRender("lx_arcane_orb", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [
        "§d§l奥秘法球·虹晶天穹",
        "§7工作状态: " + liveStatus(event)
    ];
    event.extraInfo = verxLib.appendTorchHud(verxParallel.appendHud(info, ctrl, "lx_arcane_orb"), ctrl);
});

MMEvents.onControllerGUIRender("lx_zzzs", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [
        "§6§l机械星辉圣殿",
        "§7工作状态: " + liveStatus(event)
    ];
    event.extraInfo = verxLib.appendTorchHud(verxParallel.appendHud(info, ctrl, "lx_zzzs"), ctrl);
});

MMEvents.onControllerGUIRender("lx_yjc", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    var info as string[] = [
        "§b§l高新科研场",
        "§7工作状态: " + liveStatus(event)
    ];
    event.extraInfo = verxLib.appendTorchHud(verxParallel.appendHud(info, ctrl, "lx_yjc"), ctrl);
});
