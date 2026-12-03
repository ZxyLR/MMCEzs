#loader crafttweaker reloadable
#modloaded zenutils bloodmagic
// ===== 仅保留必要导入 =====
import crafttweaker.util.Math;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.RecipeModifierBuilder;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.MachineStructureUpdateEvent;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ActiveMachineRecipe;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.Sync;
import crafttweaker.item.IIngredient;
import native.WayofTime.bloodmagic.util.helper.NetworkHelper;
import native.WayofTime.bloodmagic.core.data.Binding;

val MACHINE as string = "lx_Blood_Altar";
static CAP_100K as long = 100000L;
static CAP_1M    as long = 1000000L;
static CAP_10M   as long = 10000000L;
// ============================================================================
// 存储等级：0=十万 / 1=百万 / 2=一千万 / 3=无限
// ============================================================================
function tierCap(tier as int) as long {
    if (tier >= 3) return 9223372036854775807L; // Long 最大值，代表无限
    if (tier == 2) return CAP_10M;
    if (tier == 1) return CAP_1M;
    return CAP_100K;
}
function tierName(tier as int) as string {
    if (tier >= 3) return "无限";
    if (tier == 2) return "一千万";
    if (tier == 1) return "百万";
    return "十万";
}
// ============================================================================
// 促进符文 → 工作时间修正（MMCE 原生 duration 修正器）
// ----------------------------------------------------------------------------
// 不能用 event.factoryRecipeThread.activeRecipe.totalTick = ... ！
// ActiveMachineRecipe 的 totalTick 会被反复重算覆盖：
//   · ActiveMachineRecipe.start(context)  —— 由 TileFactoryController.onThreadRecipeStart()
//     在 postEvent(FactoryRecipeStartEvent) 之后紧接着调用
//   · ActiveMachineRecipe.tick(ctrl, context) —— 每 tick 由 RecipeThread.onTick() 调用
// 两处都是同一句：
//   totalTick = Math.round(RecipeModifier.applyModifiers(
//                   context, RequirementTypesMM.REQUIREMENT_DURATION, null,
//                   recipe.getRecipeTotalTickTime(), false));
// 所以脚本写在 FactoryRecipeStartHandler 里的 totalTick 在同一调用栈内就被冲掉，
// 实际工作时间永远是配方声明的 tickTime（这里是 20t）。
//
// 正确做法：往线程/上下文里挂一个 registry name = "modularmachinery:duration" 的
// RecipeModifier。applyModifiers 对该类型返回 (基础tick + inputAdd) * inputMul，
// 其中 applyModifiers 传入的 ioType 为 null，而 ModifierApplier.apply() 在
// ioType == null 时走 input 分支，所以修正器必须声明成 "input"。
// operation：0=加法(ADD)，1=乘法(MULTIPLY)。
// ============================================================================
function applyCjfwDuration(thread as FactoryRecipeThread, cjfw as int) as void {
    // 加法修正：-cjfw，即 totalTick = 20 - cjfw（整数运算，无浮点误差）
    val mod = RecipeModifierBuilder.create("modularmachinery:duration", "input", (-cjfw) as float, 0, false).build();
    if (!isNull(mod)) {
        thread.addModifier("cjfw_duration", mod);
    }
}
// ============================================================================
// 数字格式化：带字母后缀（K / M / G / T / P / E）
// ============================================================================
function formatNumber(value as long) as string {
    if (value < 1000) {
        return "" + value;
    } else if (value < 1000000) {
        return "" + ((value as float) / 1000.0) + "K";
    } else if (value < 1000000000) {
        return "" + ((value / 1000) as float / 1000.0) + "M";
    } else if (value < 1000000000000) {
        return "" + ((value / 1000000) as float / 1000.0) + "G";
    } else if (value < 1000000000000000) {
        return "" + ((value / 1000000000) as float / 1000.0) + "T";
    } else if (value < 1000000000000000000) {
        return "" + ((value / 1000000000000) as float / 1000.0) + "P";
    } else {
        return "" + ((value / 1000000000000000) as float / 1000.0) + "E";
    }
}
// ============================================================================
// ============================================================================
// 线程与并行
// ============================================================================
MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§c生命源质输入(流体接口)"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§c生命源质输入(祭坛)"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4血之献祭层级I"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4血之献祭层级II"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4血之献祭层级III"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4血之献祭层级IV"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4血之献祭层级V"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4血之献祭层级VI"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§8灵魂网络充能"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§d无限生命源质系统"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("并行安装").addRecipe("BloodAltarparallel_upgrade"));
MachineModifier.setInternalParallelism(MACHINE, 64);

// ===================== 并行升级配方 =====================
function syncParallel_bloodaltar(ctrl as IMachineController, recipe as ActiveMachineRecipe) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    var upgrades = (isNull(map["BloodAltarparallelUpgrades"]) ? 0 : map["BloodAltarparallelUpgrades"]) as int;
    // 基础并行 64 —— 与 MachineModifier.setInternalParallelism(MACHINE, 64) 对齐
    val baseParallel = 64;
    val extra = upgrades * 512;                                     
    var newParallel = baseParallel + extra;
    if (newParallel > 2048) {                                    
        newParallel = 2048;                                       
    }
    verxParallel.syncCustom(ctrl, recipe, newParallel);
}

RecipeBuilder.newBuilder("BloodAltarparallel_upgrade", MACHINE, 1)
    .setParallelized(false)
    .setMaxThreads(1)
    .addItemInput(<modularmachinery:blockparallelcontroller:4>)    
    .addPreCheckHandler(function(event as RecipeCheckEvent) {
        if (!verxLib.isFactoryCtrl(event.controller)) {
            event.setFailed("§c并行安装仅限集成控制器！");
            return;
        }
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["BloodAltarparallelUpgrades"]) ? 0 : map["BloodAltarparallelUpgrades"]) as int;
        if (current >= 4) {                                                            
            event.setFailed("已达到并行升级上限！无法继续升级。");
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent) {
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var current = (isNull(map["BloodAltarparallelUpgrades"]) ? 0 : map["BloodAltarparallelUpgrades"]) as int;
        map["BloodAltarparallelUpgrades"] = current + 1;
        ctrl.customData = data;
    })
    .addRecipeTooltip("[并行安装] 消耗并行控制器，为机器增加并行数量")
    .addRecipeTooltip("[并行安装] 该配方只有集成控制器才能使用！！！")
    .setThreadName("并行安装")
    .build();
// ============================================================================
// 结构扫描：符文计数、祭坛等级/容量、初始化虚拟存储
// ============================================================================
MMEvents.onStructureUpdate(MACHINE, function(e as MachineStructureUpdateEvent) {
    val c   = e.controller;
    val dat = c.customData;
    val map = dat.asMap();
    val sdfw = c.getBlocksInPattern(<bloodmagic:blood_rune:1>);
    val zrfw = c.getBlocksInPattern(<bloodmagic:blood_rune:6>);
    val zwfw = c.getBlocksInPattern(<bloodmagic:blood_rune:5>);
    val crfw = c.getBlocksInPattern(<bloodmagic:blood_rune:7>);
    val cjfw = c.getBlocksInPattern(<bloodmagic:blood_rune:9>);
    val zrsl = 1 * Math.clamp(cjfw, 0, 19);
    var jtdj = 0;
    val w = c.world;
    val x = c.pos.x;
    val y = c.pos.y;
    val z = c.pos.z;
    val altar = w.getBlock(x, y - 2, z);
    val tier  = altar.data.bloodAltar.upgradeLevel;
    val cap   = altar.data.bloodAltar.capacity;
    if (tier == "ONE")   jtdj += 1;
    if (tier == "TWO")   jtdj += 2;
    if (tier == "THREE") jtdj += 3;
    if (tier == "FOUR")  jtdj += 4;
    if (tier == "FIVE")  jtdj += 5;
    if (tier == "SIX")   jtdj += 6;
    map["sdfw"] = sdfw;
    map["zwfw"] = zwfw;
    map["crfw"] = crfw;
    map["cjfw"] = zrsl;
    map["zrfw"] = zrfw;
    map["ccjx"] = cap;
    map["jtdj"] = jtdj;
    // 虚拟生命源质存储系统
    if (isNull(map["virtualLifeEssence"])) map["virtualLifeEssence"] = 0L as long;
    if (isNull(map["unlocked"])) map["unlocked"] = 0;
    if (isNull(map["storageTier"])) map["storageTier"] = ((map["unlocked"] as int) == 1 ? 3 : 0);
    if (isNull(map["starIngot"])) map["starIngot"] = 0L as long;
    if (isNull(map["soulCrystal"])) map["soulCrystal"] = 0L as long;
    if (isNull(map["soulStarIngot"])) map["soulStarIngot"] = 0L as long;
    c.customData = dat;
    // —— 转位符文：流体输入乘算 modifier（线性 +10%/个）
    //    0个=×1.0（1000mb），1个=×1.1（1100mb），n个=×(1+0.1n)
    //    必须用 addPermanentModifier：
    //      · addModifier() 写的是线程的 semiPermanentModifiers，而 RecipeThread.onFinished()
    //        在每次配方完成时会 Map.clear() 它 —— 转位符文的乘数会在第一次转换后就消失，
    //        导致输入退回 1000mb 而产物仍是 1000×(1+0.1n) LP（凭空多出 LP）。
    //      · copyCoreThread()/copyDataToAnother() 只复制 permanentModifiers，不复制
    //        semiPermanentModifiers，所以空闲超时后被回收重建的线程根本拿不到这个乘数。
    //    addPermanentModifier() 写控制器 customModifiers（NBT 持久化），
    //    并在每次 flushContextModifier() 时重新灌入上下文。
    //    另：c.hasModifier() 检查的正是 customModifiers，故下面的守卫与 addPermanentModifier 配套。
    if (c.hasModifier("zwfw_fluid_mul")) c.removePermanentModifier("zwfw_fluid_mul");
    val fluidMul = (1.0 + 0.1 * zwfw) as float;
    c.addPermanentModifier("zwfw_fluid_mul", RecipeModifierBuilder.create("modularmachinery:fluid", "input", fluidMul, 1, false).build());
});
MMEvents.onControllerGUIRender(MACHINE, function(e as ControllerGUIRenderEvent) {
    // [性能补丁] 每帧只做一次 NBT->IData 装箱（旧版 D(...) 一次 + asMap() 一次 = 每帧两次深转）
    val map  = e.controller.customData.asMap();
    val sdfw = isNull(map["sdfw"]) ? 0 : map["sdfw"].asInt();
    val zwfw = isNull(map["zwfw"]) ? 0 : map["zwfw"].asInt();
    val crfw = isNull(map["crfw"]) ? 0 : map["crfw"].asInt();
    val cjfw = isNull(map["cjfw"]) ? 0 : map["cjfw"].asInt();
    val zrfw = isNull(map["zrfw"]) ? 0 : map["zrfw"].asInt();
    val ccjx = isNull(map["ccjx"]) ? 0 : map["ccjx"].asInt();
    val virtualLifeEssence = isNull(map["virtualLifeEssence"]) ? 0L : map["virtualLifeEssence"].asLong();
    val storageTier = isNull(map["storageTier"]) ? 0 : map["storageTier"].asInt();
    val jtdj = isNull(map["jtdj"]) ? 0 : map["jtdj"].asInt();
    // ——效果计算
    val sl        = Math.max(1, 20 - cjfw);             // 促进符文：每个 -1t，最低 1t
    val transMul  = 1.0 + 0.1 * zwfw;                    // 转位符文：线性 +10%/个
    val perOpLP   = (1000.0 * transMul) as int;          // 单次转换量（mb）
    val speedMul  = 1.0 + 0.2 * sdfw;                    // 速度符文：每个 +20% 速度
    val altarCapL = ccjx as long;
    val showCap = (storageTier >= 3 ? 9223372036854775807L : (altarCapL < tierCap(storageTier) ? altarCapL : tierCap(storageTier)));
    var upgrades = (isNull(map["BloodAltarparallelUpgrades"]) ? 0 : map["BloodAltarparallelUpgrades"]) as int;
    var maxParallel = 64 + upgrades * 512;
    if (maxParallel > 2048) {
        maxParallel = 2048;
    }
    var info as string[] = [];
    info += "§8╔════ §4§l☬ 血 之 祭 坛 §6§l♛ §8════╗";
    info += (storageTier >= 3 ? ("§c ⋙ 生命源质: §a" + formatNumber(virtualLifeEssence) + " §7mb / §6∞ LP") : ("§c ⋙ 生命源质: §a" + formatNumber(virtualLifeEssence) + " §7LP / §6" + formatNumber(showCap) + " §7LP"));
    info += "§6 ⋙ 祭坛层级: §e§l" + jtdj + "§7/6 §6✬   §e存储阶: §f" + storageTier + "§7/3 §8(" + tierName(storageTier) + ")";
    info += "§4 ⋙ 献祭并行: §a" + maxParallel + "§7/§a2048 §8(升级 " + upgrades + "/4)";
    info += "§5 ⋙ 单次转换: §f" + perOpLP + " mb §7/ §a" + sl + "t   §7速度倍率: §f×" + ((((speedMul * 100.0) as int) / 100.0) as double);
    info += "§d ⋙ 符文摘要: §7速§f" + sdfw + " §7转§f" + zwfw + " §7促§f" + cjfw + " §7增§f" + zrfw + " §7超§f" + crfw;
    info += "§7 ⋙ 祭坛状态: " + (e.controller.isWorking ? "§c献祭运转中" : "§8静默待命") + " §7· 活跃线程 §f" + verxLib.countActiveRecipes(e.controller);
    e.extraInfo = verxLib.appendDiagAndTorchHud(info, e.controller, true);
});
// ============================================================================
// 生命源质存储（照搬自血魔法2）：流体→虚拟存储
// 基础：每次 1000mb / 20t
// 转位符文：每 +1 个，转换量 +10%（线性）
// 促进符文：每 +1 个，工作时间 -1t（最多 19 个，最低 1t）
// ============================================================================
RecipeBuilder.newBuilder("v2_charge_virtual_lifeessence", MACHINE, 20, 0)
    .addFluidInput(<liquid:lifeessence> * 1000)
    .addPreCheckHandler(function(event as RecipeCheckEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var dirty = false;
        if (isNull(map["virtualLifeEssence"])) { map["virtualLifeEssence"] = 0L as long; dirty = true; }
        if (isNull(map["unlocked"])) { map["unlocked"] = 0; dirty = true; }
        if (isNull(map["storageTier"])) { map["storageTier"] = ((map["unlocked"] as int) == 1 ? 3 : 0); dirty = true; }
        if (isNull(map["starIngot"])) { map["starIngot"] = 0L as long; dirty = true; }
        if (isNull(map["soulCrystal"])) { map["soulCrystal"] = 0L as long; dirty = true; }
        if (isNull(map["soulStarIngot"])) { map["soulStarIngot"] = 0L as long; dirty = true; }
        // [性能补丁] 只有真补了缺失键才写回：旧版每次 preCheck（约 1 秒一次）无条件写一次 NBT
        if (dirty) ctrl.customData = data;
        val storageTier = map["storageTier"] as int;
        if (storageTier < 3) {
            val virtualLifeEssence = map["virtualLifeEssence"] as long;
            if (isNull(map["ccjx"])) {
                event.setFailed("§4未读取到祭坛容量，请重新放置控制器！");
                return;
            }
            val altarCap = (map["ccjx"] as int) as long;
            val tierCapL = tierCap(storageTier);
            val capLimit = (altarCap < tierCapL ? altarCap : tierCapL) as long;
            if (virtualLifeEssence >= capLimit) {
                event.setFailed("§4已达存储上限 " + formatNumber(capLimit) + "LP（祭坛 " + formatNumber(altarCap) + " / 等级 " + formatNumber(tierCapL) + "），增加符文或升级存储等级可提升上限！");
                return;
            }
        }
    })
    .addFactoryStartHandler(function(event as FactoryRecipeStartEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        val cjfw = map["cjfw"] as int; // 促进符文（已 clamp 0-19）
        // 动态设置工作时间：基础 20t，每个促进符文 -1t，最低 1t
        // 注意：必须走 duration 修正器，直接写 totalTick 会被 start()/tick() 覆盖
        applyCjfwDuration(event.factoryRecipeThread, cjfw);
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        val storageTier = map["storageTier"] as int;
        val zwfw = map["zwfw"] as int; // 转位符文数量
        val currentLE = map["virtualLifeEssence"] as long;
        // 单次转换量：1000 × (1 + 0.1 × 转位符文数)
        val transAmount = (1000.0 * (1.0 + 0.1 * zwfw)) as long;
        val newLE = currentLE + transAmount;
        if (storageTier >= 3) {
            map["virtualLifeEssence"] = newLE;
        } else {
            val altarCap = (map["ccjx"] as int) as long;
            val tierCapL = tierCap(storageTier);
            val capLimit = (altarCap < tierCapL ? altarCap : tierCapL) as long;
            map["virtualLifeEssence"] = Math.min(newLE, capLimit);
        }
        ctrl.customData = data;
    })
    .setMaxThreads(2)
    .addRecipeTooltip("§7将流体生命源质转化为虚拟存储")
    .addRecipeTooltip("§b转位符文：每 +1 个，转换量 +10%")
    .addRecipeTooltip("§b促进符文：每 +1 个，工作时间 -1t（最多19个）")
    .setThreadName("§c生命源质输入(流体接口)")
    .setParallelized(false)
    .build();
	
	RecipeBuilder.newBuilder("mm_lp_in_altar", MACHINE, 20, 0)
    .addItemInput(<bloodmagic:sacrificial_dagger>).setChance(0).setParallelizeUnaffected(true)
    .addPreCheckHandler(function(ev as RecipeCheckEvent) {
        val ctrl = ev.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var dirty = false;
        if (isNull(map["virtualLifeEssence"])) { map["virtualLifeEssence"] = 0L as long; dirty = true; }
        if (isNull(map["storageTier"])) { map["storageTier"] = 0; dirty = true; }
        // [性能补丁] 只有真补了缺失键才写回：旧版每次 preCheck（约 1 秒一次）无条件写一次 NBT
        if (dirty) ctrl.customData = data;
        val storageTier = map["storageTier"] as int;
        if (storageTier < 3) {
            if (isNull(map["ccjx"])) {
                ev.setFailed("§4未读取到祭坛容量，请重新放置控制器！");
                return;
            }
            val cur = map["virtualLifeEssence"] as long;
            val altarCap = (map["ccjx"] as int) as long;
            val tierCapL = tierCap(storageTier);
            val capLimit = (altarCap < tierCapL ? altarCap : tierCapL) as long;
            if (cur >= capLimit) {
                ev.setFailed("§4虚拟生命源质已达上限 " + formatNumber(capLimit) + "LP！");
                return;
            }
        }
        val altarBlk = ctrl.world.getBlock(ctrl.pos.getOffset(down, 2));
        if (isNull(altarBlk) || isNull(altarBlk.data) || isNull(altarBlk.data.bloodAltar) || (altarBlk.data.bloodAltar.Amount as long) <= 0) {
            ev.setFailed("§4正下二格的祭坛中没有生命源质！");
            return;
        }
    })
    .addFactoryStartHandler(function(ev as FactoryRecipeStartEvent) {
        val map = ev.controller.customData.asMap();
        val cjfw = map["cjfw"] as int; // 促进符文（已 clamp 0-19）
        // 动态工作时间：基础 20t，每个促进符文 -1t，最低 1t
        applyCjfwDuration(ev.factoryRecipeThread, cjfw);
    })
    .addFactoryFinishHandler(function(ev as FactoryRecipeFinishEvent) {
        val c   = ev.controller;
        val dat = c.customData;
        val map = dat.asMap();
        val w   = c.world;
        val apos = c.pos.getOffset(down, 2);
        val aAmt = w.getBlock(apos).data.bloodAltar.Amount as long;
        val cur  = map["virtualLifeEssence"] as long;
        val storageTier = map["storageTier"] as int;
        val zwfw = map["zwfw"] as int; // 转位符文数量
        // 单次转存量：基础 1000 × (1 + 0.1 × 转位符文数)
        var add as long = (1000.0 * (1.0 + 0.1 * zwfw)) as long;
        if (add > aAmt) add = aAmt; // 不超过祭坛现有源质
        var remain as long = aAmt - add;
        if (storageTier < 3) {
            val altarCap = (map["ccjx"] as int) as long;
            val tierCapL = tierCap(storageTier);
            val capLimit = (altarCap < tierCapL ? altarCap : tierCapL) as long;
            val room = capLimit - cur;
            if (room <= 0) return;
            if (add > room) {
                add = room;
                remain = aAmt - add;
            }
        }
        val newVal = cur + add;
        Sync.addSyncTask(function() {
            map["virtualLifeEssence"] = newVal;
            if (!w.remote) {
                w.setBlockState(<blockstate:bloodmagic:altar>, {bloodAltar:{Amount:remain}}, apos);
            }
            c.customData = dat;
        });
    })
    .addRecipeTooltip("§7将正下二格祭坛的生命源质转入虚拟存储")
    .addRecipeTooltip("§7基础：每次 1000 LP / 20t")
    .addRecipeTooltip("§b转位符文：每 +1 个，转存量 +10%")
    .addRecipeTooltip("§b促进符文：每 +1 个，工作时间 -1t（最多19个）")	
    .setParallelized(false)
    .setThreadName("§c生命源质输入(祭坛)")
.build();
// ============================================================================
// ============================================================================
//0级 → 1级
RecipeBuilder.newBuilder("v2_unlock_tier1", MACHINE, 100, 0)
    .addInput(<bloodmagic:blood_orb>.withTag({orb: "bloodmagic:archmage"}))
    .addPreCheckHandler(function(event as RecipeCheckEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var dirty = false;
        if (isNull(map["unlocked"])) { map["unlocked"] = 0; dirty = true; }
        if (isNull(map["storageTier"])) { map["storageTier"] = ((map["unlocked"] as int) == 1 ? 3 : 0); dirty = true; }
        if (isNull(map["virtualLifeEssence"])) { map["virtualLifeEssence"] = 0L as long; dirty = true; }
        if (isNull(map["starIngot"])) { map["starIngot"] = 0L as long; dirty = true; }
        if (isNull(map["soulCrystal"])) { map["soulCrystal"] = 0L as long; dirty = true; }
        if (isNull(map["soulStarIngot"])) { map["soulStarIngot"] = 0L as long; dirty = true; }
        // [性能补丁] 只有真补了缺失键才写回：旧版每次 preCheck（约 1 秒一次）无条件写一次 NBT
        if (dirty) ctrl.customData = data;
        val storageTier = map["storageTier"] as int;
        if (storageTier != 0) {
            event.setFailed("§4第1级升级仅限存储等级 0 级（当前 " + storageTier + " 级）");
            return;
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["storageTier"] = (map["storageTier"] as int) + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .addRecipeTooltip("§7存储等级 0→1")
    .addRecipeTooltip("§7解锁百万存储（1,000,000mb）")
    .setThreadName("§d无限生命源质系统")
    .setParallelized(false)
    .build();

//1级 → 2级
RecipeBuilder.newBuilder("v2_unlock_tier2", MACHINE, 100, 0)
    .addInput(<forbiddenmagicre:eldritch_orb>)
    .addPreCheckHandler(function(event as RecipeCheckEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var dirty = false;
        if (isNull(map["unlocked"])) { map["unlocked"] = 0; dirty = true; }
        if (isNull(map["storageTier"])) { map["storageTier"] = ((map["unlocked"] as int) == 1 ? 3 : 0); dirty = true; }
        if (isNull(map["virtualLifeEssence"])) { map["virtualLifeEssence"] = 0L as long; dirty = true; }
        if (isNull(map["starIngot"])) { map["starIngot"] = 0L as long; dirty = true; }
        if (isNull(map["soulCrystal"])) { map["soulCrystal"] = 0L as long; dirty = true; }
        if (isNull(map["soulStarIngot"])) { map["soulStarIngot"] = 0L as long; dirty = true; }
        // [性能补丁] 只有真补了缺失键才写回：旧版每次 preCheck（约 1 秒一次）无条件写一次 NBT
        if (dirty) ctrl.customData = data;
        val storageTier = map["storageTier"] as int;
        if (storageTier != 1) {
            event.setFailed("§4第2级升级仅限存储等级 1 级（当前 " + storageTier + " 级）");
            return;
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["storageTier"] = (map["storageTier"] as int) + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .addRecipeTooltip("§7存储等级 1→2")
    .addRecipeTooltip("§7解锁千万存储（10,000,000mb）")
    .setThreadName("§d无限生命源质系统")
    .setParallelized(false)
    .build();

// —— 第三级：鲜血圣杯，2级 → 3级（无限）——
RecipeBuilder.newBuilder("v2_unlock_infinite_storage", MACHINE, 100, 0)
    .addInput(<contenttweaker:zw2>)
    .addPreCheckHandler(function(event as RecipeCheckEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        var dirty = false;
        if (isNull(map["unlocked"])) { map["unlocked"] = 0; dirty = true; }
        if (isNull(map["storageTier"])) { map["storageTier"] = ((map["unlocked"] as int) == 1 ? 3 : 0); dirty = true; }
        if (isNull(map["virtualLifeEssence"])) { map["virtualLifeEssence"] = 0L as long; dirty = true; }
        if (isNull(map["starIngot"])) { map["starIngot"] = 0L as long; dirty = true; }
        if (isNull(map["soulCrystal"])) { map["soulCrystal"] = 0L as long; dirty = true; }
        if (isNull(map["soulStarIngot"])) { map["soulStarIngot"] = 0L as long; dirty = true; }
        // [性能补丁] 只有真补了缺失键才写回：旧版每次 preCheck（约 1 秒一次）无条件写一次 NBT
        if (dirty) ctrl.customData = data;
        val storageTier = map["storageTier"] as int;
        if (storageTier != 2) {
            event.setFailed("§4第3级升级仅限存储等级 2 级（当前 " + storageTier + " 级）");
            return;
        }
    })
    .addFactoryFinishHandler(function(event as FactoryRecipeFinishEvent){
        val ctrl = event.controller;
        val data = ctrl.customData;
        val map = data.asMap();
        map["storageTier"] = (map["storageTier"] as int) + 1;
        ctrl.customData = data;
    })
    .setMaxThreads(1)
    .addRecipeTooltip("§7存储等级 2→3")
    .addRecipeTooltip("§7解锁无限存储（∞）")
    .setThreadName("§d无限生命源质系统")
    .setParallelized(false)
    .build();
	
// ============================================================================
// 灵魂网络充能：虚拟存储 → 宝珠灵魂网络
// 基础：每次 1000 LP / 20t
// 转位符文：每 +1 个，转换量 +10%（线性）
// 促进符文：每 +1 个，工作时间 -1t（最多 19 个，最低 1t）
// 速率上限：5000 LP/t（即 1t 工作时单次最多 5000 LP）
// ============================================================================
RecipeBuilder.newBuilder("mm_lp_to_orb", MACHINE, 20)
    .addPreCheckHandler(function(ev as RecipeCheckEvent) {
        val c   = ev.controller;
        val d   = D(c.customData);
        val w   = c.world;
        val pos = c.pos.getOffset(up, 1);
        val blk = w.getBlock(pos);
        val bd  = blk.data;
        
        if (isNull(bd) || isNull(bd.inventory.inventoryArray) || bd.inventory.inventoryArray.length == 0 || isNull(bd.inventory.inventoryArray[0].id)) {
            ev.setFailed("§4上方输出仓没有宝珠或者没有生命源质输出仓");
            return;
        }
        
        val tag = bd.inventory.inventoryArray[0].tag;
        if (isNull(tag.binding)) {
            ev.setFailed("§4宝珠没有绑定，无法充能");
            return;
        }
        
        // —— 动态转换量计算
        val zwfw = d.getInt("zwfw", 0);        // 转位符文
        val cjfw = d.getInt("cjfw", 0);        // 促进符文（已 clamp 0-19）
        val sl   = Math.max(1, 20 - cjfw);     // 工作时间
        val baseTrans = (1000.0 * (1.0 + 0.1 * zwfw)) as long; // 基础转换量
        val maxTrans  = 5000L * sl;             // 速率上限：5000 LP/t × 工作时间
        val transAmount = Math.min(baseTrans, maxTrans);         // 实际转换量
        
        if (d.getLong("virtualLifeEssence", 0L) < transAmount) {
            ev.setFailed("§4内部生命源质不足（需要 " + transAmount + "）");
            return;
        }
        
        val item = <bloodmagic:blood_orb>.withTag(tag).native;
        val sn   = NetworkHelper.getSoulNetwork(Binding.fromStack(item));
        if (sn.currentEssence >= NetworkHelper.getMaximumForTier(NetworkHelper.getCurrentMaxOrb(sn))) {
            ev.setFailed("§4灵魂网络已满");
            return;
        }
    })
    .addFactoryStartHandler(function(ev as FactoryRecipeStartEvent) {
        val c   = ev.controller;
        val dat = c.customData;
        val map = dat.asMap();
        val d   = D(dat);
        
        // —— 促进符文：动态设置工作时间
        val cjfw = map["cjfw"] as int;
        applyCjfwDuration(ev.factoryRecipeThread, cjfw);
        
        // —— 动态转换量计算（与 PreCheck 一致）
        val zwfw = map["zwfw"] as int;
        val sl   = Math.max(1, 20 - cjfw);
        val baseTrans = (1000.0 * (1.0 + 0.1 * zwfw)) as long;
        val maxTrans  = 5000L * sl;
        val transAmount = Math.min(baseTrans, maxTrans);
        
        val w   = c.world;
        val pos = c.pos.getOffset(up, 1);
        val tag = w.getBlock(pos).data.inventory.inventoryArray[0].tag;
        val item = <bloodmagic:blood_orb>.withTag(tag).native;
        val sn = NetworkHelper.getSoulNetwork(Binding.fromStack(item));
        sn.currentEssence += transAmount;
        map["virtualLifeEssence"] = d.getLong("virtualLifeEssence", 0L) - transAmount;
        c.customData = dat;
    })
    .addRecipeTooltip("§7将虚拟生命源质充入上方宝珠的灵魂网络")
    .addRecipeTooltip("§7基础：每次 1000 LP / 20t")
    .addRecipeTooltip("§b转位符文：每 +1 个，转换量 +10%")
    .addRecipeTooltip("§b促进符文：每 +1 个，工作时间 -1t（最多19个）")
    .addRecipeTooltip("§c速率上限：5000 LP/t（1t 工作时单次最多 5000 LP）")
    .setParallelized(false)
    .setThreadName("§8灵魂网络充能")
.build();
function tierThreadName(tier as int) as string {
    if (tier <= 1) return "§4血之献祭层级I";
    if (tier == 2) return "§4血之献祭层级II";
    if (tier == 3) return "§4血之献祭层级III";
    if (tier == 4) return "§4血之献祭层级IV";
    if (tier == 5) return "§4血之献祭层级V";
    return "§4血之献祭层级VI";
}
function BM_Synthesis(
    name as string,
    need as int,
    sumNeed as double,
    reqTier as int,
    inputIng as IIngredient,
    outputIng as IIngredient
) {
    // 根据祭坛层级强制把配方绑定到对应的『血之献祭层级』线程
    val threadName as string = tierThreadName(reqTier);
    var t as int = Math.max(1, (Math.ceil(sumNeed / (need as double)) as int));
    RecipeBuilder.newBuilder(name, "lx_Blood_Altar", t)
        .addItemInputs(inputIng)
        .addOutput(outputIng)
        .addPreCheckHandler(function(event as RecipeCheckEvent) {
            val d    = D(event.controller.customData);
            val tier = d.getInt("jtdj", 0);
            val cap = 500000 as int;
            if (tier < reqTier) {
                event.setFailed("§4祭坛等级不足以运行配方！");
                return;
            }
            // 并行硬上限 = 基础 64 + 每级 512（终极并行控制器），顶 2048
            syncParallel_bloodaltar(event.controller, event.activeRecipe);
            val capParallel = event.activeRecipe.maxParallelism;
            // 再按「每 tick 生命源质消耗上限 cap」夹一次
            var pmax as int = (cap / need) as int;
            if (pmax > capParallel) pmax = capParallel;
            if (pmax < 1 ) pmax = 1;
            verxParallel.syncRecipeLimit(event.activeRecipe, pmax);
        })
        .addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
            val ctrl = event.controller;
            val dat  = ctrl.customData;
            val map  = dat.asMap();
            val p    = event.factoryRecipeThread.activeRecipe.parallelism as int;
            map["hcjd"]    = 0.0;
            map["hcjdmax"] = (p as double) * sumNeed;
            ctrl.customData = dat;
        })
        .addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
            val ctrl = event.controller;
            if (ctrl.world.remote) {
                return;
            }
            val dat = ctrl.customData;
            val map = dat.asMap();
            val progressData = map["hcjd"];
            val essenceData = map["virtualLifeEssence"];
            val jd = isNull(progressData) ? 0.0 : progressData.asDouble();
            val jdMax = isNull(map["hcjdmax"]) ? 0.0 : map["hcjdmax"].asDouble();
            val xyccL = isNull(essenceData) ? 0L : essenceData.asLong();
            val xycc = xyccL as double;
            val recipe = event.factoryRecipeThread.activeRecipe;
            val p = recipe.parallelism as int;
            val needThisTick = (need * p) as double;
            val remaining = jdMax - jd;
            if (jd < jdMax) {
                event.preventProgressing("§6合成中, 还差 §a" + remaining + "§6 生命源质");
            }
            if (xycc < needThisTick) {
                val nextProgress = Math.max(0.0, jd - 1.0); // 生命源质不足时每 tick 回退 1
                if (isNull(progressData) || nextProgress != jd) {
                    map["hcjd"] = nextProgress;
                    ctrl.customData = dat;
                }
                return;
            }
            val sdfw = isNull(map["sdfw"]) ? 0 : map["sdfw"].asInt();
            val speed = 1.0 + 0.2 * sdfw;
            var move = speed * needThisTick;
            if (move > remaining) {
                move = remaining;
            }
            if (move > xycc) {
                move = xycc;
            }
            if (move <= 0.0) {
                return;
            }
            val nextProgress = jd + move;
            val nextEssence = (xycc - move) as long;
            if (isNull(progressData) || isNull(essenceData) || nextProgress != jd || nextEssence != xyccL) {
                map["hcjd"] = nextProgress;
                map["virtualLifeEssence"] = nextEssence;
                ctrl.customData = dat;
            }
            if (nextProgress >= jdMax) {
                recipe.tick = recipe.totalTick;
            }
        })
        .setThreadName(threadName)
        .addRecipeTooltip("§6所需基础生命源质：" + need)
        .addRecipeTooltip("§6所需生命源质总量：" + sumNeed)
        .addRecipeTooltip("§6配方所要求最低层级：" + reqTier)
    .build();
}
BM_Synthesis("bm_slate_0", 20, 1000,   1, <minecraft:stone>,           <bloodmagic:slate>);
BM_Synthesis("bm_slate_1", 20, 2000,   2, <bloodmagic:slate>,          <bloodmagic:slate:1>);
BM_Synthesis("bm_slate_2", 20, 5000,   3, <bloodmagic:slate:1>,        <bloodmagic:slate:2>);
BM_Synthesis("bm_slate_3", 20, 15000,  4, <bloodmagic:slate:2>,        <bloodmagic:slate:3>);
BM_Synthesis("bm_slate_4", 100, 30000,  5, <bloodmagic:slate:3>,        <bloodmagic:slate:4>);
BM_Synthesis("bm_orb_weak",20, 2000,   1, <minecraft:diamond>,         <bloodmagic:blood_orb>.withTag({orb:"bloodmagic:weak"}));
BM_Synthesis("bm_orb_app", 20, 5000,   2, <minecraft:redstone_block>,  <bloodmagic:blood_orb>.withTag({orb:"bloodmagic:apprentice"}));
BM_Synthesis("bm_orb_mag", 20, 25000,  3, <minecraft:gold_block>,      <bloodmagic:blood_orb>.withTag({orb:"bloodmagic:magician"}));
BM_Synthesis("bm_orb_mas", 20, 40000,  4, <bloodmagic:blood_shard>,    <bloodmagic:blood_orb>.withTag({orb:"bloodmagic:master"}));
BM_Synthesis("bm_orb_arch",20, 80000,  5, <minecraft:nether_star>,     <bloodmagic:blood_orb>.withTag({orb:"bloodmagic:archmage"}));
BM_Synthesis("bm_orb_trans",100,200000, 6, <bloodmagic:decorative_brick:2>, <bloodmagic:blood_orb>.withTag({orb:"bloodmagic:transcendent"}));
BM_Synthesis("bm_bucket_lp",20, 1000,  1, <minecraft:bucket>,          <forge:bucketfilled>.withTag({FluidName:"lifeessence", Amount:1000}));
BM_Synthesis("bm_tools_2", 20, 1000,   3, <minecraft:magma_cream>,     <bloodmagic:inscription_tool:2>.withTag({uses:10}));
BM_Synthesis("bm_tools_1", 20, 1000,   3, <minecraft:lapis_block>,     <bloodmagic:inscription_tool:1>.withTag({uses:10}));
BM_Synthesis("bm_tools_4", 20, 1000,   3, <minecraft:ghast_tear>,      <bloodmagic:inscription_tool:4>.withTag({uses:10}));
BM_Synthesis("bm_tools_3", 20, 1000,   3, <minecraft:obsidian>,        <bloodmagic:inscription_tool:3>.withTag({uses:10}));
BM_Synthesis("bm_custom_1",100,10000,  5, <taiga:abyssum_ingot>,      <contenttweaker:blood_abyss_ingot>);//注血深渊锭
BM_Synthesis("bm_lava_core",100,10000,  3, <bloodmagic:lava_crystal>,   <bloodmagic:activation_crystal>);
BM_Synthesis("bm_custom_2",100,10000,  4, <deepmoblearning:glitch_infused_ingot>,<deepmoblearningbm:blood_infused_glitch_ingot>);//注血故障锭
BM_Synthesis("bm_custom_3",100,2500,  3, <minecraft:glowstone_dust>,<bloodarsenal:base_item:2>);//注血萤石粉
BM_Synthesis("bm_custom_4",200,100000,  5, <bloodarsenal:blood_diamond:1>,<bloodarsenal:blood_diamond:2>);//注血钻石
BM_Synthesis("bm_custom_5",100,30000,  4, <tconevo:material>,<tconevo:metal:25>);//束缚锭
BM_Synthesis("bm_custom_6",100,5000,  3, <bloodarsenal:base_item:3>,<bloodarsenal:base_item:4>);//注血铁锭
BM_Synthesis("bm_custom_7",2500,1000000,  5, <contenttweaker:item47>,<bloodmagic:decorative_brick:2>);//晶簇块
BM_Synthesis("bm_custom_8",20,2000,  4, <minecraft:ender_pearl>,<bloodmagic:teleposition_focus>);//晶簇块

//注血深渊锭
mods.bloodmagic.BloodAltar.addRecipe(<contenttweaker:blood_abyss_ingot>,<taiga:abyssum_ingot>,3,10000,2000,20);
//晶簇块
mods.bloodmagic.BloodAltar.addRecipe(<bloodmagic:decorative_brick:2>,<contenttweaker:item47>,4,100000,2000,2000);

//晶簇砖
recipes.addShaped("verx_r_904_1", <bloodmagic:decorative_brick:3> * 1, [[<bloodmagic:decorative_brick:2>, <bloodmagic:decorative_brick:2>, null], [<bloodmagic:decorative_brick:2>, <bloodmagic:decorative_brick:2>, null],[null, null, null]]);

//原生意志晶体
recipes.addShaped("verx_r_904_2", <contenttweaker:item42> * 1, [[<bloodmagic:demon_crystal:0>, <bloodmagic:demon_crystal:0>, <bloodmagic:demon_crystal:0>], [<bloodmagic:demon_crystal:0>, <bloodmagic:demon_crystal:0>, <bloodmagic:demon_crystal:0>],[<bloodmagic:demon_crystal:0>, <bloodmagic:demon_crystal:0>, <bloodmagic:demon_crystal:0>]]);

//腐蚀意志晶体
recipes.addShaped("verx_r_904_3", <contenttweaker:item43> * 1, [[<bloodmagic:demon_crystal:1>, <bloodmagic:demon_crystal:1>, <bloodmagic:demon_crystal:1>],
 [<bloodmagic:demon_crystal:1>, <bloodmagic:demon_crystal:1>, <bloodmagic:demon_crystal:1>],
 [<bloodmagic:demon_crystal:1>, <bloodmagic:demon_crystal:1>, <bloodmagic:demon_crystal:1>]]);

//复仇意志晶体
recipes.addShaped("verx_r_904_4", <contenttweaker:item44> * 1, [[<bloodmagic:demon_crystal:3>, <bloodmagic:demon_crystal:3>, <bloodmagic:demon_crystal:3>], [<bloodmagic:demon_crystal:3>, <bloodmagic:demon_crystal:3>, <bloodmagic:demon_crystal:3>],[<bloodmagic:demon_crystal:3>, <bloodmagic:demon_crystal:3>, <bloodmagic:demon_crystal:3>]]);

//坚毅意志晶体
recipes.addShaped("verx_r_904_5", <contenttweaker:item45> * 1, [[<bloodmagic:demon_crystal:4>, <bloodmagic:demon_crystal:4>, <bloodmagic:demon_crystal:4>], [<bloodmagic:demon_crystal:4>, <bloodmagic:demon_crystal:4>, <bloodmagic:demon_crystal:4>],[<bloodmagic:demon_crystal:4>, <bloodmagic:demon_crystal:4>, <bloodmagic:demon_crystal:4>]]);

//破坏意志晶体
recipes.addShaped("verx_r_904_6", <contenttweaker:item46> * 1, [[<bloodmagic:demon_crystal:2>, <bloodmagic:demon_crystal:2>, <bloodmagic:demon_crystal:2>], [<bloodmagic:demon_crystal:2>, <bloodmagic:demon_crystal:2>, <bloodmagic:demon_crystal:2>],[<bloodmagic:demon_crystal:2>, <bloodmagic:demon_crystal:2>, <bloodmagic:demon_crystal:2>]]);

// ============================================================================
// 鲜血圣杯（血之祭坛 3 级无限存储解锁物）—— 终极工作台 9×9 圣杯造型套娃配方
// ============================================================================
mods.avaritia.ExtremeCrafting.remove(<contenttweaker:zw2>);
mods.avaritia.ExtremeCrafting.addShaped("verx_blood_chalice_zw2", <contenttweaker:zw2> * 1, [
    [null, <contenttweaker:blood_abyss_plate>, <bloodarsenal:blood_diamond:2>, <bloodmagic:slate:4>, <bloodmagic:slate:4>, <bloodmagic:slate:4>, <bloodarsenal:blood_diamond:2>, <contenttweaker:blood_abyss_plate>, null],
    [null, <contenttweaker:blood_abyss_plate>, <contenttweaker:lh7>, <avaritia:resource:5>, <contenttweaker:lhsj3>, <avaritia:resource:5>, <contenttweaker:lh7>, <contenttweaker:blood_abyss_plate>, null],
    [null, <contenttweaker:blood_abyss_plate>, <contenttweaker:realm_conviction>, <avaritia:resource:5>, <forbiddenmagicre:eldritch_orb>, <avaritia:resource:5>, <contenttweaker:realm_conviction>, <contenttweaker:blood_abyss_plate>, null],
    [null, null, <contenttweaker:blood_abyss_plate>, <deepmoblearningbm:block_blood_infused_glitch_ingot>, <contenttweaker:lhsj3>, <deepmoblearningbm:block_blood_infused_glitch_ingot>, <contenttweaker:blood_abyss_plate>, null, null],
    [null, null, null, <contenttweaker:mlfw1>, <bloodarsenal:blood_diamond:2>, <contenttweaker:mlfw1>, null, null, null],
    [null, null, null, <contenttweaker:dlb3>, <bloodmagic:slate:4>, <contenttweaker:dlb3>, null, null, null],
    [null, null, null, <contenttweaker:bs4>, <bloodarsenal:blood_diamond:2>, <contenttweaker:bs4>, null, null, null],
    [null, null, <deepmoblearningbm:block_blood_infused_glitch_ingot>, <contenttweaker:realm_conviction>, <contenttweaker:nls9>, <contenttweaker:realm_conviction>, <deepmoblearningbm:block_blood_infused_glitch_ingot>, null, null],
    [null, <contenttweaker:blood_abyss_plate>, <bloodmagic:slate:4>, <contenttweaker:lh7>, <contenttweaker:nls9>, <contenttweaker:lh7>, <bloodmagic:slate:4>, <contenttweaker:blood_abyss_plate>, null]
]);

