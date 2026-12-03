#loader postinit crafttweaker reloadable

import mods.modularmachinery.GeoMachineModel; // 导包
import crafttweaker.item.IItemStack;
import crafttweaker.world.IWorld;
import crafttweaker.block.IBlockState;
import crafttweaker.world.IBlockPos;
import crafttweaker.block.IBlock;
import crafttweaker.world.IFacing;
import crafttweaker.item.IIngredient;
import crafttweaker.world.IVector3d;
import crafttweaker.util.IAxisAlignedBB;
import crafttweaker.damage.IDamageSource;

import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IngredientArrayPrimer;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.RecipeTickEvent;
import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;

import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineStructureFormedEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.ControllerModelAnimationEvent;


import mods.modularmachinery.IMachineController;
import mods.modularmachinery.SmartInterfaceData;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.SmartInterfaceType;



// ==============================================================================
// 约束炉
// ==============================================================================
GeoMachineModel.registerGeoMachineModel(
    "rjl",
    "modularmachinery:machine/models/rjl.geo.json",
    "modularmachinery:machine/textures/blocks/rjl.png",
    "modularmachinery:machine/animations/rjl.animation.json"
);
MachineModifier.setMachineGeoModel("lx_stellar_crucible", "rjl");

MMEvents.onControllerModelAnimation("lx_stellar_crucible", function(event as ControllerModelAnimationEvent) {
    val ctrl = event.controller;
     
    // 检查机械是否正在工作。
    if (ctrl.isWorking) {
        // 为模型设置名为 "work" 的动画，只播放一次。
        event.addAnimation("work", true);
    } else {
        // 为模型设置名为 "idle" 的动画，并且会循环播放。
        event.addAnimation("idle", true);
    }
});
// ==============================================================================
// 机械星门
// ==============================================================================
GeoMachineModel.registerGeoMachineModel(
    "industrial_stargate",
    "modularmachinery:machine/models/industrial_stargate.geo.json",
    "modularmachinery:machine/textures/blocks/industrial_stargate.png",
    "modularmachinery:machine/animations/industrial_stargate.animation.json"
);
MachineModifier.setMachineGeoModel("lx_jxxm", "industrial_stargate");

MMEvents.onControllerModelAnimation("lx_jxxm", function(event as ControllerModelAnimationEvent) {
    val ctrl = event.controller;
     
    // 检查机械是否正在工作。
    if (ctrl.isWorking) {
        // 为模型设置名为 "work" 的动画，只播放一次。
        event.addAnimation("work", true);
    } else {
        // 为模型设置名为 "idle" 的动画，并且会循环播放。
        event.addAnimation("idle", true);
    }
});

// ==============================================================================
// 炼金炉
// ==============================================================================
GeoMachineModel.registerGeoMachineModel(
    "alchemy_furnace",
    "modularmachinery:machine/models/alchemy_furnace.geo.json",
    "modularmachinery:machine/textures/blocks/alchemy_furnace.png",
    "modularmachinery:machine/animations/alchemy_furnace.animation.json"
);
MachineModifier.setMachineGeoModel("lx_hgljl", "alchemy_furnace");
MMEvents.onControllerModelAnimation("lx_hgljl", function(event as ControllerModelAnimationEvent) {
    val ctrl = event.controller;
     
    // 检查机械是否正在工作。
    if (ctrl.isWorking) {
        // 为模型设置名为 "work" 的动画，只播放一次。
        event.addAnimation("work", true);
    } else {
        // 为模型设置名为 "idle" 的动画，并且会循环播放。
        event.addAnimation("idle", true);
    }
});

// ==============================================================================
// 召星仪式
// ==============================================================================
GeoMachineModel.registerGeoMachineModel(
    "meteor_ritual_engine",
    "modularmachinery:machine/models/meteor_ritual_engine.geo.json",
    "modularmachinery:machine/textures/blocks/meteor_ritual_engine.png",
    "modularmachinery:machine/animations/meteor_ritual_engine.animation.json"
);
//MachineModifier.setMachineGeoModel("", "meteor_ritual_engine");
// ==============================================================================
// 匠魂炉
// ==============================================================================
GeoMachineModel.registerGeoMachineModel(
    "forge_furnace",
    "modularmachinery:machine/models/forge_furnace.geo.json",
    "modularmachinery:machine/textures/blocks/forge_furnace.png",
    "modularmachinery:machine/animations/forge_furnace.animation.json"
);
MachineModifier.setMachineGeoModel("jhalloy_furnace", "forge_furnace");
MMEvents.onControllerModelAnimation("jhalloy_furnace", function(event as ControllerModelAnimationEvent) {
    val ctrl = event.controller;
      
    // 检查机械是否正在工作。
    if (ctrl.isWorking) {
        // 为模型设置名为 "work" 的动画，只播放一次。
        event.addAnimation("work", true);
    } else {
        // 为模型设置名为 "idle" 的动画，并且会循环播放。
        event.addAnimation("idle", true);
    }
});
// ==============================================================================
// 注魔祭坛 
// ==============================================================================
GeoMachineModel.registerGeoMachineModel(
    "arcane_altar",
    "modularmachinery:machine/models/arcane_altar.geo.json",
    "modularmachinery:machine/textures/blocks/arcane_altar.png",
    "modularmachinery:machine/animations/arcane_altar.animation.json"
);
MachineModifier.setMachineGeoModel("lx_zmjt", "arcane_altar");
MMEvents.onControllerModelAnimation("lx_zmjt", function(event as ControllerModelAnimationEvent) {
    val ctrl = event.controller;
      
    // 检查机械是否正在工作。
    if (ctrl.isWorking) {
        // 为模型设置名为 "infusion" 的动画，只播放一次。
        event.addAnimation("infusion", true);
    } else {
        // 为模型设置名为 "idle" 的动画，并且会循环播放。
        event.addAnimation("idle", true);
    }
});