//此资源为《科技之境》服务器官方资源。
//服务器官方QQ群：704749068
//作者QQ：1242839141
//此魔改文件来自科技先行组成员，感谢此玩家的贡献。
#loader crafttweaker reloadable

import mods.modularmachinery.RecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipePrimer;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.RecipeAdapterBuilder;
var counter = 0;
// ==================== 并行 ====================
// 内置 0；安装 1 次 +512，最多 10 次，封顶 5120
// 注意：ZenScript 具名 function 不捕获脚本级 val，函数体里只用字面量

function pcbParallel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();
    var n = (isNull(map["PCBPRO_INSTALL"]) ? 0 : map["PCBPRO_INSTALL"]) as int;
    var p = n * 512;
    if (p > 5120) {
        p = 5120;
    }
    return p;
}

// 配方启动时把当前并行写进这条配方（零开销方案）


// 统一入口：建配方时挂上"启动即同步并行"的处理器
function pcbBegin(id as string, tick as int) as RecipePrimer {
    return RecipeBuilder.newBuilder(id, "pcbpro", tick, 0)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val desired = pcbParallel(event.controller);
            if (desired <= 0) {
                event.setFailed("§c尚未安装并行控制器，无法加工。");
                return;
            }
            verxParallel.syncCustom(event.controller, event.activeRecipe, desired);
        });
}

function pcbInstall(ctrl as IMachineController) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    var n = (isNull(map["PCBPRO_INSTALL"]) ? 0 : map["PCBPRO_INSTALL"]) as int;
    if (n < 10) {
        map["PCBPRO_INSTALL"] = n + 1;
        ctrl.customData = data;
    }
}

// ==================== 工厂线程 / 并行 ====================
MachineModifier.setInternalParallelism("pcbpro", 0);
MachineModifier.setMaxParallelism("pcbpro", 5120);
MachineModifier.setMaxThreads("pcbpro", 10);

// 印刷线程（原 ic2 电路板链）
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§b电路板印刷线程")
        .addRecipe("pcbpro_1").addRecipe("pcbpro_2").addRecipe("pcbpro_3")
        .addRecipe("pcbpro_4").addRecipe("pcbpro_5").addRecipe("pcbpro_6"));
// 电路板雕刻线程（pcb1~pcb5）
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§b电路板雕刻线程1")
        .addRecipe("pcbpro_pcb1"));
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§b电路板雕刻线程2")
        .addRecipe("pcbpro_pcb2"));
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§b电路板雕刻线程3")
        .addRecipe("pcbpro_pcb3"));
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§b电路板雕刻线程4")
        .addRecipe("pcbpro_pcb4").addRecipe("pcbpro_pcb5"));
// 导线切割线程
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§e导线切割")
        .addRecipe("pcbpro_cable1").addRecipe("pcbpro_cable2")
        .addRecipe("pcbpro_cable3").addRecipe("pcbpro_cable4"));
// 材料雕刻线程
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§6材料雕刻线程")
        .addRecipe("pcbpro_mat1").addRecipe("pcbpro_mat2"));
// 电路板精细雕刻线程
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§5电路板精细雕刻线程")
        .addRecipe("pcbpro_fine1").addRecipe("pcbpro_fine2")
        .addRecipe("pcbpro_fine3").addRecipe("pcbpro_item26"));
// 并行安装线程
MachineModifier.addCoreThread("pcbpro",
    FactoryRecipeThread.createCoreThread("§d并行安装")
        .addRecipe("pcbpro_parallel_upgrade"));

// ==================== 并行安装 ====================
RecipeBuilder.newBuilder("pcbpro_parallel_upgrade", "pcbpro", 20)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<contenttweaker:dlb5> * 100)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        val map = event.controller.customData.asMap();
        var n = (isNull(map["PCBPRO_INSTALL"]) ? 0 : map["PCBPRO_INSTALL"]) as int;
        if (n >= 10) {
            event.setFailed("§c并行安装已达上限（5120）！");
        }
    })
    .addFinishHandler(function(event as RecipeFinishEvent) {
        pcbInstall(event.controller);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        pcbInstall(event.controller);
    })
    .setThreadName("§d并行安装")
    .addRecipeTooltip("§b➡️并行安装")
    .addRecipeTooltip("§7消耗 §e100 个电路板 §7+ §e1 个 512 并行控制器")
    .addRecipeTooltip("§7永久 §a+512 §7并行，最多安装 §e10 §7次")
    .addRecipeTooltip("§7内置并行 0，需先安装才能加工，最高 5120")
    .addRecipeTooltip("§7只有集成控制器才可以使用")
    .build();

// ==================== 电路板印刷（基础 ic2 链） ====================
// 基础电路板：精炼铁锭 + 电路板 + 红石 + 铁板
pcbBegin("pcbpro_1", 10)
    .addItemInput(<ic2:ingot:2> * 2)
    .addItemInput(<ic2:crafting> * 6)
    .addItemInput(<minecraft:redstone> * 2)
    .addItemInput(<ic2:plate:3> * 1)//铁板
    .addFluidInput(<liquid:dlbsky_liquid> * 50)
    .addEnergyPerTickInput(10000)
    .addItemOutput(<ic2:crafting:1>)
    .addItemOutput(<ic2:crafting:2>)
    .setThreadName("§b电路板印刷线程")
    .addRecipeTooltip("§b➡️电路板印刷")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板印刷线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 50mB")
    .build();

// 高级电路板：基础电路板 + 青金石 + 红石 + 荧石粉
pcbBegin("pcbpro_2", 10)
    .addItemInput(<ic2:crafting:1> * 1)
    .addItemInput(<minecraft:dye:4> * 2)
    .addItemInput(<minecraft:redstone> * 4)
    .addItemInput(<minecraft:glowstone_dust> * 2)
    .addFluidInput(<liquid:dlbsky_liquid> * 50)
    .addEnergyPerTickInput(10000)
    .addItemOutput(<ic2:crafting:2>)
    .addItemOutput(<mets:super_circuit>).setChance(0.2)
    .addItemOutput(<super_solar_panels:crafting:23>).setChance(0.2)
    .setThreadName("§b电路板印刷线程")
    .addRecipeTooltip("§b➡️电路板印刷")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板印刷线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 50mB")
    .build();

// 超级电路：高级电路板
pcbBegin("pcbpro_3", 20)
    .addItemInput(<ic2:crafting:2> * 2)
    .addFluidInput(<liquid:dlbsky_liquid> * 50)
    .addEnergyPerTickInput(500000)
    .addItemOutput(<mets:super_circuit> * 2)
    .addItemOutput(<mets:super_circuit>).setChance(0.50)
    .addItemOutput(<ic2:crafting:2>).setChance(0.25)
    .addItemOutput(<mets:living_circuit>).setChance(0.10)
    .addItemOutput(<ic2:crafting:1>).setChance(0.25)
    .setThreadName("§b电路板印刷线程")
    .addRecipeTooltip("§b➡️电路板印刷")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板印刷线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 50mB")
    .build();

// 活体电路：超级电路 + 铌钛板 + 纳米活体金属 + 超级铱压缩板
pcbBegin("pcbpro_4", 20)
    .addItemInput(<mets:super_circuit> * 1)
    .addItemInput(<mets:niobium_titanium_plate> * 10)
    .addItemInput(<mets:nano_living_metal> * 4)
    .addItemInput(<mets:super_iridium_compress_plate> * 2)
    .addItemInput(<ic2:dust:6> * 10)
    .addFluidInput(<liquid:dlbsky_liquid> * 50)
    .addEnergyPerTickInput(400000)
    .addItemOutput(<mets:living_circuit> * 1)
    .addItemOutput(<mets:super_circuit>).setChance(0.2)
    .addItemOutput(<ic2:crafting:2>).setChance(0.3)
    .addItemOutput(<mets:living_circuit>).setChance(0.3)
    .addItemOutput(<ic2:crafting:1>).setChance(0.3)
    .setThreadName("§b电路板印刷线程")
    .addRecipeTooltip("§b➡️电路板印刷")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板印刷线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 50mB")
    .build();

// 量子太阳能电路：高级电路板 + 太阳能半导体
pcbBegin("pcbpro_5", 20)
    .addItemInput(<ic2:crafting:2> * 1)
    .addItemInput(<super_solar_panels:crafting:36> * 2)
    .addFluidInput(<liquid:dlbsky_liquid> * 50)
    .addEnergyPerTickInput(400000)
    .addItemOutput(<super_solar_panels:crafting:23> * 1)
    .addItemOutput(<super_solar_panels:crafting:23>).setChance(0.10)
    .addItemOutput(<ic2:crafting:2>).setChance(0.2)
    .addItemOutput(<ic2:crafting:1>).setChance(0.4)
    .setThreadName("§b电路板印刷线程")
    .addRecipeTooltip("§b➡️电路板印刷")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板印刷线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 50mB")
    .build();

// 光谱电路（终极太阳能电路）：高级太阳能电路 + 量子组件
pcbBegin("pcbpro_6", 20)
    .addItemInput(<super_solar_panels:crafting:23> * 1)
    .addItemInput(<super_solar_panels:crafting:42> * 2)
    .addItemInput(<super_solar_panels:crafting:41> * 1)
    .addFluidInput(<liquid:dlbsky_liquid> * 50)
    .addEnergyPerTickInput(400000)
    .addItemOutput(<super_solar_panels:crafting:44> * 1)
    .addItemOutput(<super_solar_panels:crafting:44> * 1).setChance(0.15)
    .addItemOutput(<super_solar_panels:crafting:23>).setChance(0.15)
    .addItemOutput(<ic2:crafting:2>).setChance(0.25)
    .addItemOutput(<ic2:crafting:1>).setChance(0.25)
    .setThreadName("§b电路板印刷线程")
    .addRecipeTooltip("§b➡️电路板印刷")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板印刷线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 50mB")
    .build();

// ==================== 电路板雕刻（pcb1~pcb5，复刻元件制作仓） ====================
// 1 级电路板
pcbBegin("pcbpro_pcb1", 20)
    .addEnergyPerTickInput(2560)
    .addItemInput(<mekanism:controlcircuit> * 4)
    .addItemInput(<appliedenergistics2:material:23>)
    .addItemInput(<ic2:crafting:1> * 2)
    .addItemInput(<threng:material:6>)
    .addFluidInput(<liquid:dlbsky_liquid> * 10)
    .addItemOutput(<contenttweaker:pcb1>)
    .setThreadName("§b电路板雕刻线程1")
    .addRecipeTooltip("§b➡️电路板雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板雕刻线程1")
    .addRecipeTooltip("§7⇛ 刻出 §e1 级电路板")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 10mB")
    .build();

// 2 级电路板
pcbBegin("pcbpro_pcb2", 20)
    .addEnergyPerTickInput(5120)
    .addItemInput(<mekanism:controlcircuit:2>)
    .addItemInput(<mekanismecoenergistics:morecontrolcircuit:2> * 4)
    .addItemInput(<ic2:crafting:2> * 2)
    .addItemInput(<contenttweaker:pcb1> * 4)
    .addFluidInput(<liquid:dlbsky_liquid> * 10)
    .addItemOutput(<contenttweaker:pcb2>)
    .setThreadName("§b电路板雕刻线程2")
    .addRecipeTooltip("§b➡️电路板雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板雕刻线程2")
    .addRecipeTooltip("§7⇛ 刻出 §e2 级电路板")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 10mB")
    .build();

// 3 级电路板
pcbBegin("pcbpro_pcb3", 20)
    .addEnergyPerTickInput(10240)
    .addItemInput(<mekanismecoenergistics:morecontrolcircuit:2>)
    .addItemInput(<mets:super_circuit> * 4)
    .addItemInput(<mekanismecoenergistics:morecontrolcircuit:5> * 4)
    .addItemInput(<contenttweaker:pcb2> * 4)
    .addFluidInput(<liquid:dlbsky_liquid> * 10)
    .addItemOutput(<contenttweaker:pcb3>)
    .setThreadName("§b电路板雕刻线程3")
    .addRecipeTooltip("§b➡️电路板雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板雕刻线程3")
    .addRecipeTooltip("§7⇛ 刻出 §e3 级电路板")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 10mB")
    .build();

// 4 级电路板
pcbBegin("pcbpro_pcb4", 20)
    .addEnergyPerTickInput(20480)
    .addItemInput(<super_solar_panels:crafting:44>)
    .addItemInput(<mekanismecoenergistics:morecontrolcircuit:7> * 4)
    .addItemInput(<mets:living_circuit> * 4)
    .addItemInput(<contenttweaker:pcb3> * 4)
    .addFluidInput(<liquid:dlbsky_liquid> * 10)
    .addItemOutput(<contenttweaker:pcb4>)
    .setThreadName("§b电路板雕刻线程4")
    .addRecipeTooltip("§b➡️电路板雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板雕刻线程4")
    .addRecipeTooltip("§7⇛ 刻出 §e4 级电路板")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 10mB")
    .build();

// 5 级电路板
pcbBegin("pcbpro_pcb5", 20)
    .addEnergyPerTickInput(20480)
    .addItemInput(<modularmachinery:blocksmartinterface>)
    .addItemInput(<mekanismecoenergistics:energytabletneutron> * 16)
    .addItemInput(<contenttweaker:dlb4> * 4)
    .addItemInput(<contenttweaker:pcb4> * 4)
    .addItemInput(<contenttweaker:hx2>)
    .addItemInput(<contenttweaker:jdb2> * 64)
    .addFluidInput(<liquid:dlbsky_liquid> * 10)
    .addItemOutput(<contenttweaker:pcb5>)
    .setThreadName("§b电路板雕刻线程4")
    .addRecipeTooltip("§b➡️电路板雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§b§l电路板雕刻线程4")
    .addRecipeTooltip("§7⇛ 刻出 §e5 级电路板")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 10mB")
    .build();

// ==================== 导线切割 ====================
// 铜块 → 铜导线 ×27
pcbBegin("pcbpro_cable1", 10)
    .addItemInput(<ore:blockCopper>)
    .addEnergyPerTickInput(5000)
    .addItemOutput((<ic2:cable>.withTag({type: 0 as byte, insulation: 0 as byte})) * 27)
    .setThreadName("§e导线切割")
    .addRecipeTooltip("§b➡️导线切割")
    .addRecipeTooltip("§7⇛ 所属线程：§e§l导线切割")
    .addRecipeTooltip("§7⇛ 铜块 → 铜导线 ×27")
    .build();

// 金块 → 金导线 ×36
pcbBegin("pcbpro_cable2", 10)
    .addItemInput(<minecraft:gold_block>)
    .addEnergyPerTickInput(5000)
    .addItemOutput((<ic2:cable:2>.withTag({type: 2 as byte, insulation: 0 as byte})) * 36)
    .setThreadName("§e导线切割")
    .addRecipeTooltip("§b➡️导线切割")
    .addRecipeTooltip("§7⇛ 所属线程：§e§l导线切割")
    .addRecipeTooltip("§7⇛ 金块 → 金导线 ×36")
    .build();

// 锡块 → 锡导线 ×27
pcbBegin("pcbpro_cable3", 10)
    .addItemInput(<ore:blockTin>)
    .addEnergyPerTickInput(5000)
    .addItemOutput((<ic2:cable:4>.withTag({type: 4 as byte, insulation: 0 as byte})) * 27)
    .setThreadName("§e导线切割")
    .addRecipeTooltip("§b➡️导线切割")
    .addRecipeTooltip("§7⇛ 所属线程：§e§l导线切割")
    .addRecipeTooltip("§7⇛ 锡块 → 锡导线 ×27")
    .build();

// 铁块 → 铁导线 ×36
pcbBegin("pcbpro_cable4", 10)
    .addItemInput(<minecraft:iron_block>)
    .addEnergyPerTickInput(5000)
    .addItemOutput((<ic2:cable:3>.withTag({type: 3 as byte, insulation: 0 as byte})) * 36)
    .setThreadName("§e导线切割")
    .addRecipeTooltip("§b➡️导线切割")
    .addRecipeTooltip("§7⇛ 所属线程：§e§l导线切割")
    .addRecipeTooltip("§7⇛ 铁块 → 铁导线 ×36")
    .build();

// ==================== 材料雕刻 ====================
// 精炼铁 + 铁锭 → ic2 电路零件
pcbBegin("pcbpro_mat1", 20)
    .addItemInput(<minecraft:iron_ingot>)
    .addItemInput(<ic2:ingot:2> * 3)
    .addFluidInput(<liquid:dlbsky_liquid> * 1)
    .addEnergyPerTickInput(5120)
    .addItemOutput(<ic2:crafting:5>)
    .setThreadName("§6材料雕刻线程")
    .addRecipeTooltip("§b➡️材料雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§6§l材料雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 1mB")
    .build();

// 电路零件 + 铁锭 + 精炼铁 → ic2 电路板（80% 额外产出一份）
pcbBegin("pcbpro_mat2", 20)
    .addItemInput(<ic2:crafting:5> * 2)
    .addItemInput(<minecraft:iron_ingot>)
    .addItemInput(<ic2:ingot:6>)
    .addFluidInput(<liquid:dlbsky_liquid> * 1)
    .addEnergyPerTickInput(5120)
    .addItemOutput(<ic2:crafting:6>)
    .addItemOutput(<ic2:crafting:6>).setChance(0.8)
    .setThreadName("§6材料雕刻线程")
    .addRecipeTooltip("§b➡️材料雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§6§l材料雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 1mB")
    .build();

// ==================== 电路板精细雕刻 ====================
// 量子能量片 → 无线电路板 4 级
pcbBegin("pcbpro_fine1", 20)
    .addItemInput(<modularmachinery:blockcasing:5>)
    .addItemInput(<mekanism:controlcircuit:2> * 2)
    .addItemInput(<mekanismecoenergistics:energytabletquantum> * 3)
    .addFluidInput(<liquid:dlbsky_liquid> * 999)
    .addEnergyPerTickInput(20480)
    .addItemOutput(<contenttweaker:wxdlb4>)
    .addItemOutput(<contenttweaker:wxdlb4>).setChance(0.6)
    .addItemOutput(<mekanismecoenergistics:energytabletquantum>).setChance(0.5)
    .setThreadName("§5电路板精细雕刻线程")
    .addRecipeTooltip("§b➡️电路板精细雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§5§l电路板精细雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 999mB")
    .build();

// 无线电路板 4 级 → 无线电路板 7 级
pcbBegin("pcbpro_fine2", 20)
    .addItemInput(<contenttweaker:wxdlb4> * 3)
    .addItemInput(<contenttweaker:jdb2>)
    .addItemInput(<mekanismecoenergistics:energytabletspectral>)
    .addFluidInput(<liquid:dlbsky_liquid> * 999)
    .addEnergyPerTickInput(40960)
    .addItemOutput(<contenttweaker:wxdlb7>)
    .addItemOutput(<contenttweaker:wxdlb7>).setChance(0.3)
    .addItemOutput(<mekanismecoenergistics:energytabletspectral>).setChance(0.2)
    .setThreadName("§5电路板精细雕刻线程")
    .addRecipeTooltip("§b➡️电路板精细雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§5§l电路板精细雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 999mB")
    .build();
	
//飞龙电路元件 

RecipeBuilder.newBuilder("lyjhy" + counter, "pcbpro", 400)
    .addEnergyPerTickInput(400000)
    .addInputs(<contenttweaker:wxdlb3>*8,<contenttweaker:item104>*4,<draconicevolution:wyvern_core>*2)                         
    .addOutputs(<contenttweaker:wxdlb1>)                                           
    .addItemOutput(<contenttweaker:wxdlb1>).setChance(0.3)
    .addItemOutput(<contenttweaker:wxdlb3>).setChance(0.2)
    .setThreadName("§5电路板精细雕刻线程")
    .addRecipeTooltip("§b➡️电路板精细雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§5§l电路板精细雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 999mB")
    .build();
	counter += 1;
// 暗影电路板 + 无线电路板 7 级 → 无线电路板 3 级
pcbBegin("pcbpro_fine3", 20)
    .addItemInput(<contenttweaker:dlb4>)
    .addItemInput(<mekanismecoenergistics:energytabletprotonic> * 3)
    .addItemInput(<contenttweaker:wxdlb7> * 3)
    .addFluidInput(<liquid:dlbsky_liquid> * 999)
    .addEnergyPerTickInput(40960)
    .addItemOutput(<contenttweaker:wxdlb3>)
    .addItemOutput(<contenttweaker:wxdlb3>).setChance(0.1)
    .addItemOutput(<contenttweaker:dlb4>).setChance(0.1)
    .setThreadName("§5电路板精细雕刻线程")
    .addRecipeTooltip("§b➡️电路板精细雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§5§l电路板精细雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 999mB")
    .build();

// 幻灵电路板（原激光蚀刻机 item26 配方，搬到这里）
pcbBegin("pcbpro_item26", 20)
    .addItemInput(<contenttweaker:item50>)
    .addItemInput(<contenttweaker:dlb4>)
    .addItemInput(<threng:material:14>)
    .addItemInput(<contenttweaker:item54>)
    .addFluidInput(<liquid:dlbsky_liquid> * 999)
    .addEnergyPerTickInput(25600)
    .addItemOutput(<contenttweaker:item26>)
    .setThreadName("§5电路板精细雕刻线程")
    .addRecipeTooltip("§b➡️电路板精细雕刻")
    .addRecipeTooltip("§7⇛ 所属线程：§5§l电路板精细雕刻线程")
    .addRecipeTooltip("§7⇛ 消耗 §b蚀刻液 999mB")
    .build();

// ==================== GUI ====================
MMEvents.onControllerGUIRender("pcbpro", function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    var n = (isNull(map["PCBPRO_INSTALL"]) ? 0 : map["PCBPRO_INSTALL"]) as int;
    var p = n * 512;
    if (p > 5120) {
        p = 5120;
    }
    var GuiInfo as string[] = [
        "§l§9电路板雕刻工厂",
        "§7⇛ 并行安装：§a" + n + "§7/10",
        "§7⇛ 当前并行：§a" + p + " §7/ 5120",
        "§7⇛ 核心线程：§a9",
        "§7⇛ 每次安装消耗 §e100 电路板 §7+ §e1 个 512 并行控制器"
    ];
    GuiInfo += verxLib.overclockHudLine(ctrl);
    event.extraInfo = verxLib.appendDiagAndTorchHud(GuiInfo, event.controller, true);
});
