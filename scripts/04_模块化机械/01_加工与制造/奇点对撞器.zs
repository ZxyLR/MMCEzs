import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.RecipeBuilder;

val machineName = "singularity_collider";
val threadName = "§b§l✦ 奇点对撞主腔";

MachineModifier.setMaxThreads(machineName, 4);
MachineModifier.setInternalParallelism(machineName, 8);
MachineModifier.setMaxParallelism(machineName, 64);
MachineModifier.addCoreThread(machineName, FactoryRecipeThread.createCoreThread(threadName));


RecipeBuilder.newBuilder("singularity_collider_zero_point_core", machineName, 200)
    .setLoadJEI(true)
    .setParallelized(true)
    .setMaxThreads(1)
    .setThreadName(threadName)
    .addEnergyPerTickInput(200000000)
    .addItemInput(<contenttweaker:item40> * 1000)
    .addItemInput(<mekanism:antimatterpellet> * 32)
    .addItemInput(<eternalsingularity:eternal_singularity> * 1)
    .addItemOutput(<contenttweaker:item41> * 1)
    .addRecipeTooltip("§7对撞束流 §8› §f1000×压缩物质 §7+ §d32×反物质球")
    .addRecipeTooltip("§7奇点靶材 §8› §b1×永恒奇点 §8→ §f1×§b零点§f质§b能核")
    .addRecipeTooltip("§7束流功率 §8› §b200M RF/t §8· §f10s §8· §d40G RF/枚")
    .build();

MMEvents.onControllerGUIRender(machineName, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    if (isNull(ctrl)) {
        return;
    }
    val status = ctrl.isWorking ? "§b● 对撞中" : "§7○ 待机";
    var info as string[] = ["§b§l奇点对撞器"];
    info += status + " §8| §7活跃配方 §f" + verxLib.countActiveRecipes(ctrl);
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, ctrl, true);
});
