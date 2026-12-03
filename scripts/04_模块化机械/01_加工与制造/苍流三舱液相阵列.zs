// 苍流 · 三舱液相阵列

import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.SmartInterfaceType;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;

// cyan_triad_chamber_factory_controller 仅可在高新科研场合成（高新科研场.zs，配方 lx_yjc_cyan_triad_chamber）。
recipes.remove(<modularmachinery:cyan_triad_chamber_factory_controller>);


val MACHINE = "cyan_triad_chamber";
val THREAD_MODE0 = "§3§l0号·冰火联产舱";
val THREAD_MODE1 = "§b§l1号·凛冰反应舱";
val THREAD_MODE2 = "§6§l2号·炽焱反应舱";

MachineModifier.setMaxThreads(MACHINE, 4);
MachineModifier.setInternalParallelism(MACHINE, 32);
MachineModifier.setMaxParallelism(MACHINE, 128);

MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread(THREAD_MODE0));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread(THREAD_MODE1));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread(THREAD_MODE2));

MachineModifier.addSmartInterfaceType(MACHINE, SmartInterfaceType.create("mode", 0)
    .setHeaderInfo("§b苍流液相配方模式")
    .setValueInfo("当前模式 §e%.0f")
    .setFooterInfo("§70=冰火温差联产 | 1=凛冰参与配方 | 2=炽焱参与配方")
    .setJeiTooltip("配方模式 §e%.0f", 1)
    .setNotEqualMessage("§c当前智能数据接口 mode 不匹配！")
);

function cyanGetMode(ctrl as IMachineController) as int {
    val iface = ctrl.getSmartInterfaceData("mode");
    if (!isNull(iface)) {
        return iface.value as int;
    }
    val mode = ctrl.customData.asMap()["mode"];
    if (!isNull(mode)) {
        return mode.asInt();
    }
    return 0;
}

function cyanIsOverclock(ctrl as IMachineController) as bool {
    return verxLib.isSliderOverclock(ctrl);
}

// ===================== mode == 0 · 冰火温差联产 T3 =====================
RecipeBuilder.newBuilder("cyan_dual_t3_std", MACHINE, 20, 15)
    .setLoadJEI(true)
    .setThreadName(THREAD_MODE0)
    .addFluidInput(<liquid:water> * 64000)
    .addFluidInput(<liquid:lava> * 64000)
    .addItemInput(<thermalfoundation:material:1025> * 2)
    .addItemInput(<thermalfoundation:material:1024> * 2)
    .addEnergyPerTickInput(4800000)
    .addFluidOutput(<liquid:cryotheum> * 36000)
    .addFluidOutput(<liquid:pyrotheum> * 36000)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§3♻ 冰火双相协同联产 T3 · §a标准模式")
    .addRecipeTooltip("§7水 §f64,000 mB §7+ §7岩浆 §f64,000 mB §7+ §b凛冰粉 §f2 §7+ §6炽焱粉 §f2")
    .addRecipeTooltip("§8→ §b极寒之凛冰 §f36,000 mB §7+ §6烈焰之炽焱 §f36,000 mB §8/ §e20 tick")
    .addRecipeTooltip("§7能耗 §e4,800,000 RF/t §8| §7产出倍率 §a1.0×")
    .addRecipeTooltip("§8需要 mode=0，点击右下角超频按钮切换至 §7标准模式")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        if (cyanGetMode(ctrl) != 0) {
            event.setFailed("§c此配方需要 mode=0（冰火温差联产 T3）");
        } else if (cyanIsOverclock(ctrl)) {
            event.setFailed("§c当前为超频模式，标准配方已停用！请点击超频按钮切回标准");
        }
    })
    .build();

RecipeBuilder.newBuilder("cyan_dual_t3_oc", MACHINE, 20, 15)
    .setLoadJEI(true)
    .setThreadName(THREAD_MODE0)
    .addFluidInput(<liquid:water> * 64000)
    .addFluidInput(<liquid:lava> * 64000)
    .addItemInput(<thermalfoundation:material:1025> * 2)
    .addItemInput(<thermalfoundation:material:1024> * 2)
    .addEnergyPerTickInput(14400000)
    .addFluidOutput(<liquid:cryotheum> * 54000)
    .addFluidOutput(<liquid:pyrotheum> * 54000)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§3♻ 冰火双相协同联产 T3 · §6§l⚡ 超频模式")
    .addRecipeTooltip("§7水 §f64,000 mB §7+ §7岩浆 §f64,000 mB §7+ §b凛冰粉 §f2 §7+ §6炽焱粉 §f2")
    .addRecipeTooltip("§8→ §b极寒之凛冰 §f54,000 mB §7+ §6烈焰之炽焱 §f54,000 mB §8/ §e20 tick")
    .addRecipeTooltip("§7能耗 §c14,400,000 RF/t §8(§c×3.0§8) §7| §7产出倍率 §e1.5×")
    .addRecipeTooltip("§8需要 mode=0，点击右下角超频按钮切换至 §6超频模式")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        if (cyanGetMode(ctrl) != 0) {
            event.setFailed("§c此配方需要 mode=0（冰火温差联产 T3）");
        } else if (!cyanIsOverclock(ctrl)) {
            event.setFailed("§c当前为标准模式，超频配方已停用！请点击超频按钮切换至超频");
        }
    })
    .build();

// ===================== mode == 1 · 凛冰参与配方 · 极寒末影液 =====================
RecipeBuilder.newBuilder("cyan_gelid_enderium_std", MACHINE, 20, 20)
    .setLoadJEI(true)
    .setThreadName(THREAD_MODE1)
    .addFluidInput(<liquid:cryotheum> * 2000)
    .addFluidInput(<liquid:enderium> * 8000)
    .addEnergyPerTickInput(4000000)
    .addFluidOutput(<liquid:gelid_enderium> * 1000)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§5❄ 极寒末影液合成 · §a标准模式")
    .addRecipeTooltip("§7极寒之凛冰 §f2,000 mB §7+ §2熔融末影 §f8,000 mB")
    .addRecipeTooltip("§8→ §b极寒末影液 §f1,000 mB §8/ §e20 tick")
    .addRecipeTooltip("§7能耗 §e4,000,000 RF/t §8| §7产出倍率 §a1.0×")
    .addRecipeTooltip("§8需要 mode=1，点击右下角超频按钮切换至 §7标准模式")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        if (cyanGetMode(ctrl) != 1) {
            event.setFailed("§c此配方需要 mode=1（凛冰参与配方 · 极寒末影液）");
        } else if (cyanIsOverclock(ctrl)) {
            event.setFailed("§c当前为超频模式，标准配方已停用！请点击超频按钮切回标准");
        }
    })
    .build();

RecipeBuilder.newBuilder("cyan_gelid_enderium_oc", MACHINE, 20, 20)
    .setLoadJEI(true)
    .setThreadName(THREAD_MODE1)
    .addFluidInput(<liquid:cryotheum> * 2000)
    .addFluidInput(<liquid:enderium> * 8000)
    .addEnergyPerTickInput(12000000)
    .addFluidOutput(<liquid:gelid_enderium> * 1500)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§5❄ 极寒末影液合成 · §6§l⚡ 超频模式")
    .addRecipeTooltip("§7极寒之凛冰 §f2,000 mB §7+ §2熔融末影 §f8,000 mB")
    .addRecipeTooltip("§8→ §b极寒末影液 §f1,500 mB §8/ §e20 tick")
    .addRecipeTooltip("§7能耗 §c12,000,000 RF/t §8(§c×3.0§8) §7| §7产出倍率 §e1.5×")
    .addRecipeTooltip("§8需要 mode=1，点击右下角超频按钮切换至 §6超频模式")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        if (cyanGetMode(ctrl) != 1) {
            event.setFailed("§c此配方需要 mode=1（凛冰参与配方 · 极寒末影液）");
        } else if (!cyanIsOverclock(ctrl)) {
            event.setFailed("§c当前为标准模式，超频配方已停用！请点击超频按钮切换至超频");
        }
    })
    .build();

// ===================== mode == 2 · THREAD_MODE2 · 炽焱参与配方（预留） =====================
// 此处预留给消耗烈焰之炽焱的配方。
// ===================== mode == 2 · 炽焱参与配方 · 高温酸解蚀刻液 =====================
RecipeBuilder.newBuilder("cyan_etching_acid_std", MACHINE, 20, 20)
    .setLoadJEI(true)
    .setThreadName(THREAD_MODE2)
    .addFluidInput(<liquid:pyrotheum> * 2000)
    .addFluidInput(<liquid:hydrofluoric_acid> * 2000)
    .addItemInput(<ore:dustSulfur> * 4)
	.addItemInput(<thaumcraft:flesh_block>)
    .addEnergyPerTickInput(4000000)
    .addFluidOutput(<liquid:dlbsky_liquid> * 2000)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§6♨ 高温酸解蚀刻液 · §a标准模式")
    .addRecipeTooltip("§7烈焰之炽焱 §f2,000 mB §7+ §a氢氟酸 §f2,000 mB §7+ §e硫粉 §f4")
    .addRecipeTooltip("§8→ §2蚀刻液 §f2,000 mB §8/ §e20 tick §8| §7能耗 §e4,000,000 RF/t")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        if (cyanGetMode(ctrl) != 2) {
            event.setFailed("§c此配方需要 mode=2（2号·炽焱反应舱）");
        } else if (cyanIsOverclock(ctrl)) {
            event.setFailed("§c当前为超频模式，请将滑块调回 0");
        }
    })
    .build();

RecipeBuilder.newBuilder("cyan_etching_acid_oc", MACHINE, 20, 20)
    .setLoadJEI(true)
    .setThreadName(THREAD_MODE2)
    .addFluidInput(<liquid:pyrotheum> * 2000)
    .addFluidInput(<liquid:hydrofluoric_acid> * 2000)
    .addItemInput(<ore:dustSulfur> * 4)
	.addItemInput(<thaumcraft:flesh_block>)
    .addEnergyPerTickInput(12000000)
    .addFluidOutput(<liquid:dlbsky_liquid> * 3000)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§6♨ 高温酸解蚀刻液 · §6§l⚡ 超频模式")
    .addRecipeTooltip("§7烈焰之炽焱 §f2,000 mB §7+ §a氢氟酸 §f2,000 mB §7+ §e硫粉 §f4")
    .addRecipeTooltip("§8→ §2蚀刻液 §f3,000 mB §8/ §e20 tick §8| §7能耗 §c12,000,000 RF/t (§c×3.0§8)")
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val ctrl = event.controller;
        if (cyanGetMode(ctrl) != 2) {
            event.setFailed("§c此配方需要 mode=2（2号·炽焱反应舱）");
        } else if (!cyanIsOverclock(ctrl)) {
            event.setFailed("§c当前为标准模式，请将滑块调到 1");
        }
    })
    .build();
// ===================== 独立液相凝聚 · UU 物质 =====================
// 12,960 mB 液态 UU → 20× UU 物质，总耗能 1G RF（20 tick × 50,000,000 RF/t），自由线程不锁 mode
RecipeBuilder.newBuilder("cyan_uu_matter_solid", MACHINE, 20, 10)
    .setLoadJEI(true)
    .addFluidInput(<liquid:ic2uu_matter> * 12960)
    .addEnergyPerTickInput(50000000)
    .addItemOutput(<ic2:misc_resource:3> * 20)
    .setParallelized(true)
    .setMaxThreads(1)
    .addRecipeTooltip("§5✦ UU 物质液相凝聚")
    .addRecipeTooltip("§7液态 UU §f12,960 mB §8→ §5UU 物质 §f20 §8/ §e20 tick")
    .addRecipeTooltip("§7总耗能 §e1G RF §8(50,000,000 RF/t) §8| §7自由线程运行，不受 mode 限制")
    .build();

// ===================== 控制器 HUD =====================
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val mode = cyanGetMode(ctrl);
    var modeText as string = "§cmode=" + mode + "（无效）";
    if (mode == 0) {
        modeText = "§3mode=0 · 冰火温差联产 T3";
    } else if (mode == 1) {
        modeText = "§bmode=1 · 凛冰参与配方 · 极寒末影液";
    } else if (mode == 2) {
        modeText = "§6mode=2 · 炽焱参与配方（预留）";
    }
    val status = ctrl.isWorking ? "§a● 运转中" : "§c○ 待机中";

    var info as string[] = ["§b§l苍流 · 三舱液相阵列"];
    info += status + " §8| §7活跃配方 §e" + verxLib.countActiveRecipes(ctrl);
    info += modeText;
    if (mode == 0 || mode == 1) {
        info += "§7模式配方 · " + verxLib.overclockHudLine(ctrl);
    } else {
        val ocStatus = cyanIsOverclock(ctrl) ? "§e超频" : "§f标准";
        info += "§7超频按钮: " + ocStatus + " §8（当前模式无超频配方）";
    }
    event.extraInfo = verxLib.appendDiagAndTorchHud(info, ctrl, true);
});
