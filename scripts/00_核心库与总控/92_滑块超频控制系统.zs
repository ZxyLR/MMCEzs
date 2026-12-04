#priority -500

import crafttweaker.util.Math;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.IMachineController;

val machines = ["kjczgc_mk2", "gyl", "gyl_mk2", "lx_hxclq", "lx_hxclq_mk2", "lx_gdkc", "pcbpro", "cyan_triad_chamber", "lx_fsj_mk2"] as string[];

for machine in machines {
    MMEvents.onMachinePostTick(machine, function(event as MachineTickEvent) {
        val ctrl as IMachineController = event.controller;
        if (ctrl.ticksExisted % 10 != 0) {
            return;
        }

        val enabled = verxLib.isSliderOverclock(ctrl);
        val curEntry = ctrl.customData.asMap()["overclock"];
        val target = enabled ? 1.0f : 0.0f;
        if (isNull(curEntry) || Math.abs(curEntry.asFloat() - target) > 0.01f) {
            val data = ctrl.customData;
            data.asMap()["overclock"] = target;
            ctrl.customData = data;
        }

        val applied = ctrl.hasModifier("verx_slider_oc_energy");
        // hasModifier checks controller-wide modifiers, which also reach newly created recipe threads.
        if (enabled && !applied) {
            ctrl.addPermanentModifier("verx_slider_oc_energy", RecipeModifierBuilder.create("modularmachinery:energy", "input", 3.0f, 1, false).build());
            ctrl.addPermanentModifier("verx_slider_oc_item_out", RecipeModifierBuilder.create("modularmachinery:item", "output", 1.5f, 1, false).build());
            ctrl.addPermanentModifier("verx_slider_oc_fluid_out", RecipeModifierBuilder.create("modularmachinery:fluid", "output", 1.5f, 1, false).build());
        } else if (!enabled && applied) {
            ctrl.removePermanentModifier("verx_slider_oc_energy");
            ctrl.removePermanentModifier("verx_slider_oc_item_out");
            ctrl.removePermanentModifier("verx_slider_oc_fluid_out");
        }
    });
}
