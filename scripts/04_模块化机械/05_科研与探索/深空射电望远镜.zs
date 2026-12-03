#loader crafttweaker reloadable
import mods.modularmachinery.RecipeBuilder;
import mods.modularmachinery.IngredientArrayBuilder;
import mods.modularmachinery.MachineModifier;
import mods.modularmachinery.MMEvents;
import mods.modularmachinery.FactoryRecipeThread;
import mods.modularmachinery.RecipeCheckEvent;
import mods.modularmachinery.RecipeStartEvent;
import mods.modularmachinery.IMachineController;
import mods.modularmachinery.ControllerGUIRenderEvent;
import mods.modularmachinery.FactoryRecipeStartEvent;
import mods.modularmachinery.FactoryRecipeFinishEvent;
import mods.modularmachinery.FactoryRecipeTickEvent;
import mods.modularmachinery.MachineTickEvent;
import mods.modularmachinery.SmartInterfaceType;
import crafttweaker.item.IItemStack;
import crafttweaker.world.IWorld;
import crafttweaker.data.IData;
import novaeng.hypernet.HyperNetHelper;

// ★ 2026-10-29：信号源由 9 个改为 7 个。方位仍用 36 格环（每格 10°），
//   7 个源按 5 格步长排布 → 0/50/100/150/200/250/300°，300°→360° 之间留 6 格空档。
//   若要重新均分，改 T_AZ 即可（ringDiff 的环形差算法与格数无关，只要 ≤18 就取短边）。
val T_NAME as string[] = ["近地信标", "熔狱残响", "穹末星籁", "暮光脉冲", "精灵汐音", "堙虚低语", "须弥振波"];
val T_AZ   as int[]    = [0,  5, 10, 15, 20, 25, 30];
val T_FREQ as int[]    = [1,  2,  3,  4,  5,  6,  7];
val T_MAG  as int[]    = [1,  2,  3,  4,  5,  6,  7];
val T_WIN  as int[]    = [0,  1,  5,  2,  8,  3,  6];   //【已停用】原天象窗口，未删除以便恢复

// 窗口代号（【已停用】仅供查档 / 恢复时参考）：
//   0 全天   1 夜晚   2 白天   3 新月夜   4 满月夜
//   5 晴天   6 雨天   7 雷暴   8 深夜(tod>=18000 且为夜)
// 月相：world.moonPhase 0~7，**0 = 满月，4 = 新月**
// 时段：tod = world.time % 24000，13000~23000 判为夜

val MACHINE = "lx_sksdwyj";          //机器ID

var counter = 0;

HyperNetHelper.proxyMachineForHyperNet(MACHINE);
MachineModifier.setMaxThreads(MACHINE, 0);
MachineModifier.setMaxParallelism(MACHINE, 512);   //兑现时的并行上限
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§3深空巡天"));
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§4深空测绘"));
// 无尽催化剂加速升级专用线程：独立核心线程，不占用「深空巡天」的观测线程
MachineModifier.addCoreThread(MACHINE, FactoryRecipeThread.createCoreThread("§d加速升级").addRecipe("lx_sksdwyj_catalyst_speed_1"));

// ===================== 智能接口：方位 + 频段 =====================
MachineModifier.addSmartInterfaceType(MACHINE,
    SmartInterfaceType.create("az", 0)
        .setHeaderInfo("§b天线方位角")
        .setValueInfo("方位刻度：§e%.0f §7(每格 10°)")
        .setFooterInfo("§7在 0~35 之间扫描，寻找信号峰")
        .setJeiTooltip("方位刻度：§e%.0f", 0)
        .setNotEqualMessage("方位角未初始化！")
);
MachineModifier.addSmartInterfaceType(MACHINE,
    SmartInterfaceType.create("freq", 0)
        .setHeaderInfo("§b接收频段")
        .setValueInfo("接收频段：§e%.0f")
        .setFooterInfo("§70 = 坐标模式（旧行为）  §f1~7 = 深空巡天")
        .setJeiTooltip("接收频段：§e%.0f", 0)
        .setNotEqualMessage("接收频段未初始化！")
);

//同步智能接口 -> customData，并 clamp
MMEvents.onMachinePostTick(MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    // [性能补丁 2026-11] 原来每 tick 无条件读一次 customData（空转也跑，客户端也跑）。
    //   az/freq 是玩家在智能接口上拨的旋钮，0.5 秒同步一次足够，顺带补上服务端判断。
    if (ctrl.world.remote) { return; }
    if (ctrl.ticksExisted % 10 != 0) { return; }
    val data = ctrl.customData;
    val map = data.asMap();

    val nAz = ctrl.getSmartInterfaceData("az");
    var az = 0;
    if (!isNull(nAz)) {
        val v = nAz.value;
        az = v as int;
        if (v < 0.0F)  { az = 0;  nAz.value = 0.0F; }
        if (v > 35.0F) { az = 35; nAz.value = 35.0F; }
    }
    val nFr = ctrl.getSmartInterfaceData("freq");
    var fr = 0;
    if (!isNull(nFr)) {
        val w = nFr.value;
        fr = w as int;
        if (w < 0.0F) { fr = 0; nFr.value = 0.0F; }
        if (w > 7.0F) { fr = 7; nFr.value = 7.0F; }
    }

    val lastAz = isNull(map["az"])   ? -1 : map["az"].asInt();
    val lastFr = isNull(map["freq"]) ? -1 : map["freq"].asInt();
    if (lastAz != az || lastFr != fr) {
        map["az"]   = az;
        map["freq"] = fr;
        ctrl.customData = data;
    }
});

// ===================== 工具函数（只吃参数，不引用顶层常量）=====================

//环形方位差（36 格制）
function ringDiff(a as int, b as int) as int {
    var d = a - b;
    if (d < 0) { d = -d; }
    if (d > 18) { d = 36 - d; }
    return d;
}
// ============================================================================
// 【已停用 · 2026-10-11】天象窗口三件套
//   取消天象门槛后，windowOk / windowName / forecast 都不再被调用，
//   保留在此以便随时恢复（恢复步骤见文件头「★ 2026-10-11 变更」）。
//   weatherText 仍在用（GUI 第 1 行显示当前天象），不要一起删。
// ============================================================================
//天象窗口判定
function windowOk(win as int, world as IWorld) as bool {
    val tod   = (world.time % 24000) as int;
    val night = tod >= 13000 && tod <= 23000;
    val day   = tod < 12000;
    val moon  = world.moonPhase;
    val rain  = world.raining;
    val storm = world.worldInfo.thundering;
    if (win == 0) { return true; }
    if (win == 1) { return night; }
    if (win == 2) { return day; }
    if (win == 3) { return night && moon == 4; }
    if (win == 4) { return night && moon == 0; }
    if (win == 5) { return !rain; }
    if (win == 6) { return rain; }
    if (win == 7) { return storm; }
    if (win == 8) { return night && tod >= 18000; }
    return false;
}

function windowName(win as int) as string {
    if (win == 0) { return "§a全天"; }
    if (win == 1) { return "§9夜晚"; }
    if (win == 2) { return "§e白天"; }
    if (win == 3) { return "§5新月夜"; }
    if (win == 4) { return "§f满月夜"; }
    if (win == 5) { return "§b晴天"; }
    if (win == 6) { return "§3雨天"; }
    if (win == 7) { return "§4雷暴"; }
    if (win == 8) { return "§1深夜"; }
    return "§7未知";
}

//窗口预报：距离下一次可观测还有多久
function forecast(win as int, world as IWorld) as string {
    val tod  = (world.time % 24000) as int;
    val moon = world.moonPhase;
    val night = tod >= 13000 && tod <= 23000;
    if (win == 0) { return "§a随时可观测"; }
    if (win == 1) {
        if (night) { return "§a窗口已开"; }
        val wait = tod < 13000 ? 13000 - tod : 24000 - tod + 13000;
        return "§7距入夜 §e" + (wait / 20) + " §7秒";
    }
    if (win == 2) {
        if (tod < 12000) { return "§a窗口已开"; }
        return "§7距天亮 §e" + ((24000 - tod) / 20) + " §7秒";
    }
    if (win == 8) {
        if (night && tod >= 18000) { return "§a窗口已开"; }
        if (night) { return "§7距深夜 §e" + ((18000 - tod) / 20) + " §7秒"; }
        val wait = tod < 13000 ? 18000 - tod : 24000 - tod + 18000;
        return "§7距深夜 §e" + (wait / 20) + " §7秒";
    }
    if (win == 3 || win == 4) {
        val target = win == 3 ? 4 : 0;
        var days = target - moon;
        if (days < 0) { days += 8; }
        if (days == 0 && night) { return "§a窗口已开"; }
        if (days == 0) { return "§7今夜稍后"; }
        return "§7约 §e" + days + " §7天后（月相 §e" + moon + "§7 → §e" + target + "§7）";
    }
    if (win == 5) { return world.raining ? "§7等待放晴" : "§a窗口已开"; }
    if (win == 6) { return world.raining ? "§a窗口已开" : "§7等待降雨（无法预报）"; }
    if (win == 7) { return world.worldInfo.thundering ? "§a窗口已开" : "§7等待雷暴（无法预报）"; }
    return "";
}

//当前天象文字
function weatherText(world as IWorld) as string {
    val tod = (world.time % 24000) as int;
    var t = "§e昼";
    if (tod >= 13000 && tod <= 23000) { t = "§9夜"; }
    var w = "§b晴";
    if (world.worldInfo.thundering) { w = "§4雷暴"; }
    else if (world.raining) { w = "§3雨"; }
    return t + " §7月相§f" + world.moonPhase + " §7" + w;
}

//露天判定
function isAntennaOpen(ctrl as IMachineController) as bool {
    val PROBE_HEIGHT   = 45;   //天线探针相对控制器的高度（结构最高 y=41）
    val SKY_SCAN_RANGE = 64;   //从探针往上最多检查多少格
    val world = ctrl.world;
    val base = ctrl.pos.up(PROBE_HEIGHT);
    var dy = 0;
    while (dy < SKY_SCAN_RANGE) {
        if (!world.isAirBlock(base.up(dy))) { return false; }
        dy += 1;
    }
    return true;
}

function refreshAntennaOpen(ctrl as IMachineController) as bool {
    val CHECK_INTERVAL = 400;  //两次露天扫描的最小间隔（tick），400 = 20 秒

    val gen = ctrl.ticksExisted / CHECK_INTERVAL;

    val data = ctrl.customData;   //整段只取一次
    val map = data.asMap();
    var dirty = false;

    var lastGen = -1;
    if (!isNull(map["sksdwyj_gen"])) { lastGen = map["sksdwyj_gen"].asInt(); }

    var open = false;
    if (gen == lastGen && !isNull(map["sksdwyj_open"])) {
        open = map["sksdwyj_open"].asBool();   //本段内：读缓存，不碰世界
    } else {
        //跨代才真扫一次：isAntennaOpen 内部只在此时取 world
        open = isAntennaOpen(ctrl);
        map["sksdwyj_open"] = open;
        map["sksdwyj_gen"] = gen;
        dirty = true;
    }

    if (dirty) { ctrl.customData = data; }
    return open;
}

MMEvents.onMachinePostTick(MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.ticksExisted % 400 != 0) { return; }   //400 必须与 refreshAntennaOpen 的 CHECK_INTERVAL 一致
    if (ctrl.world.remote) { return; }
    refreshAntennaOpen(ctrl);
});

// ===================== 控制器 GUI =====================
//匿名 lambda 能闭包捕获顶层 val，所以这里可以直接用 T_* 数组
MMEvents.onControllerGUIRender(MACHINE, function(event as ControllerGUIRenderEvent) {
    val ctrl = event.controller;
    val map = ctrl.customData.asMap();
    val world = ctrl.world;
    val az   = isNull(map["az"])   ? 0 : map["az"].asInt();
    val freq = isNull(map["freq"]) ? 0 : map["freq"].asInt();

    var info as string[] = [];
    info += "§9══════ §b深空射电望远镜 §9══════";
    //每帧路径：只读上面这一次 asMap 拿到的布尔，绝不做世界扫描（扫描在 preTick / onMachineTick）
    val wth = weatherText(world);    //只算一次，两个分支复用，避免每帧重复读 4 个世界取值器
    //三态：键缺失 = 还没扫过（机器刚放 / 刚重载），不能当成「被遮挡」误报
    val openRaw = map["sksdwyj_open"];
    if (isNull(openRaw)) {
        info += "§7天线：§7检测中… §7| " + wth;
    } else if (openRaw.asBool()) {
        info += "§a天线：§a露天 §7| " + wth;
    } else {
        info += "§c天线：§c被遮挡 §7| " + wth;
    }
    info += "§b指向：§f方位 §e" + az + " §7(§f" + (az * 10) + "°§7) §f/ 频段 §e" + freq;
    val accelNow = isNull(map["sksdAccel"]) ? 0 : map["sksdAccel"].asInt();
    info += "§b加速：§f无尽催化剂 §a+" + accelNow + "% §7/ 上限 §e800%";

    if (freq == 0) {
        info += "§7※ 频段 0 = 坐标模式，正在输出外星坐标";
    } else {
        // 找方位上最近的源，算信号强度
        var best = 0;
        var bestD = 99;
        var i = 0;
        while (i < 7) {
            val d = ringDiff(az, T_AZ[i]);
            if (d < bestD) { bestD = d; best = i; }
            i += 1;
        }
        var strength = 0;
        if (bestD <= 3) { strength = 100 - bestD * 25; }
        var bar = "";
        var k = 0;
        while (k < 10) {
            if (k < strength / 10) { bar = bar + "█"; } else { bar = bar + "░"; }
            k += 1;
        }
        info += "§b信号：§f" + bar + " §e" + strength + "%";

        // 当前是否真的锁定（方位 + 频段都中）
        var hit = -1;
        var h = 0;
        while (h < 7) {
            if (T_FREQ[h] == freq && ringDiff(az, T_AZ[h]) <= 1) { hit = h; h = 7; }
            else { h += 1; }
        }
        if (hit < 0) {
            info += "§7  未锁定信号源（最近方位 §e" + T_AZ[best] + "§7，请调频段）";
        } else {
            val exp  = isNull(map["exp_" + hit]) ? 0 : map["exp_" + hit].asInt();
            val need = T_MAG[hit] * 3000;
            val pct  = (exp * 100 / need) as int;
            val stk  = isNull(map["stock_" + hit]) ? 0 : map["stock_" + hit].asInt();
            // ★ 2026-10-11：取消天象门槛后，不再显示该源的「窗口」与预报
            //   （当前天象已在第 1 行「天线：… | 夜 月相4 雨」显示）。
            //   恢复天象窗口时，把下面两行解注释即可：
            // info += "§d锁定：§f" + T_NAME[hit] + " §7| 窗口 " + windowName(T_WIN[hit]);
            // info += "§7  " + forecast(T_WIN[hit], world);
            info += "§d锁定：§f" + T_NAME[hit];
            info += "§d深场观测：§f" + exp + " §7/ §f" + need + " §7(§b" + pct + "%§7) §7| 待传回 §e" + stk;
        }
    }


    // 位标列表：智能接口「选中」的那个亮起（§a§l），其余压暗（§8）。
    //   判据只用频段 —— T_FREQ 是 1~7 一一对应 7 个位标，freq 本身就等于「选了哪个位标」。
    //   方位 az 只影响信号强度与是否真的锁定，由上方「信号」「锁定」两行负责显示。
    //   所以会出现「选中但没瞄准」的状态：这里高亮、锁定行显示未锁定，属正常。
    //   freq == 0（坐标模式）时没有选中任何位标，全部压暗。
    var j = 0;
    var line = "§d位标：";
    while (j < 7) {
        val on = (freq != 0) && T_FREQ[j] == freq;
        if (on) { line = line + "§a§l" + T_NAME[j] + "§r§7 "; }
        else    { line = line + "§8" + T_NAME[j] + "§7 "; }
        j += 1;
        if (j == 4) { info += line; line = ""; }
    }
    if (line != "") { info += line; }
    info += "§9═══════════════════════════";
    event.extraInfo = verxLib.appendTorchHud(info, event.controller);
});

// ===================== 线程 §3深空巡天：长驻累积配方 =====================
//duration 取 1,000,000（≈13.9 小时）等效"永不结束"；万一跑完也会自动重启，
//曝光存在 customData 里，不受影响。这样就不必依赖 preventProgressing 的语义。
RecipeBuilder.newBuilder("lx_sksdwyj_sky", MACHINE, 1000000)
.requireResearch("Research_SKSDWYJ")
.requireComputationPoint(2.0F)
.addEnergyPerTickInput(4096)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val fr = isNull(map["freq"]) ? -1 : map["freq"].asInt();
    if (fr < 1) { event.setFailed("§7接收频段未调到巡天档（需 §e1~7§7）"); }
})
.addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote) { return; }
    // 2026-10-29：删掉闲置的 `val world = ctrl.world;`（每 tick 一次 IWorld 包装，
    // 只服务于已停用的 ③ 天象窗口）。恢复天象窗口时，需在此处补回这行。
    // 5 tick 一批累加曝光：非批次的 tick 直接返回（不进度、也不碰 NBT）
    val EXP_BATCH = 5;
    if (ctrl.ticksExisted % EXP_BATCH != 0) { return; }
    val data = ctrl.customData;
    val map = data.asMap();
    val az   = isNull(map["az"])   ? 0 : map["az"].asInt();
    val freq = isNull(map["freq"]) ? 0 : map["freq"].asInt();

    // ① 天线必须露天（20 秒最多重扫一次，其余 tick 读缓存）
    if (!refreshAntennaOpen(ctrl)) {
        event.setFailed(false, "§c天线被遮挡，观测中断");
        return;
    }

    // ② 找命中的信号源（方位 ±1 格 + 频段相等）
    var hit = -1;
    var i = 0;
    while (i < 7) {
        if (T_FREQ[i] == freq && ringDiff(az, T_AZ[i]) <= 1) { hit = i; i = 7; }
        else { i += 1; }
    }
    if (hit < 0) {
        event.setFailed(false, "§7未对准任何信号源（方位 §e" + az + "§7 / 频段 §e" + freq + "§7）");
        return;
    }

    // ③ 天象窗口 ——【2026-10-11 已停用】对准即可观测，不再要求特定天象。
    //    恢复：把下面 3 行解注释，并把 ④ 的编号改回 ⑤。
    // if (!windowOk(T_WIN[hit], world)) {
    //     event.setFailed(false, "§7不在观测窗口（需要 " + windowName(T_WIN[hit]) + "§7）");
    //     return;
    // }

    // ④ 累积曝光（存 customData，跨会话保留）
    // ⚠ 2026-10-29 修复：`map[ekey] = exp` 必须在写回判断之外。
    //    v4 原稿把它关在 `if (needWrite)` 里 —— 未写回的 tick 中 map 根本没更新，
    //    下一 tick 又从 customData 读回旧值，于是 exp 恒为 1，永远到不了 20 的倍数，
    //    也就永远进不了写回分支 → 死锁（整条星核链路停摆）。
    //    现改回每 tick 写回（与 v3 一致）：先保证玩法正确，再谈降频。
    //    若日后要节流，只能「先 map[ekey] = exp，再决定是否 ctrl.customData = data」，
    //    且必须先实测确认 customData.asMap() 返回的是活引用 —— 副本语义下依然会死锁。
    // [性能补丁 2026-11] 曝光每 tick +1 并整棵写回 = 每 tick 1 读 + 1 写 + markDirty。
    //   改成 EXP_BATCH tick 一批：一次 +EXP_BATCH、写回一次，观测速率不变，深转降 80%。
    //   遮挡/未对准的判定粒度随之变成 0.25 秒（玩家无感）；+EXP_BATCH 必须在写回之前，
    //   且每批都要写回 —— 与上面那段"死锁"注释的结论一致。
    val ekey = "exp_" + hit;
    var exp  = (isNull(map[ekey]) ? 0 : map[ekey].asInt()) + EXP_BATCH;
    val need = T_MAG[hit] * 3000;
    if (exp >= need) {
        exp -= need;
        val skey = "stock_" + hit;
        map[skey] = (isNull(map[skey]) ? 0 : map[skey].asInt()) + 1;
    }
    map[ekey] = exp;
    ctrl.customData = data;
})
.setThreadName("§3深空巡天")
.setMaxThreads(1)
.build();
counter += 1;

// ===================== 频段 0：外星坐标（旧行为，喂给星核汲取平台）=====================
RecipeBuilder.newBuilder("lx_sksdwyj" + counter, MACHINE, 12000)
.requireResearch("Research_SKSDWYJ")
.requireComputationPoint(4.0F)
.addEnergyPerTickInput(40960)
.addItemOutput(<contenttweaker:zw6>)
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val fr = isNull(map["freq"]) ? -1 : map["freq"].asInt();
    if (fr != 0) { event.setFailed("§7当前不在坐标模式（频段需为 §e0§7）"); }
})
.addFactoryPreTickHandler(function(event as FactoryRecipeTickEvent) {
    val ctrl = event.controller;
    // [性能补丁 2026-11] refreshAntennaOpen 内部每次调用都要读一次 customData，
    //   这里按 1 秒节流（缓存代数仍由 400 tick 驱动，真扫时机不变）。
    if (ctrl.ticksExisted % 20 != 0) { return; }
    // 20 秒最多重扫一次；其余 tick 读缓存（代数由 ticksExisted 驱动）
    if (!refreshAntennaOpen(ctrl)) {
        event.setFailed(false, "§c天线被遮挡，深空信号中断");
    }
})
.setThreadName("§3深空巡天")
.setMaxThreads(1)
.addRecipeTooltip("§7频段 §e0 §7· 全景坐标扫描")
.addRecipeTooltip("§7产出：§b外星坐标")
.build();
counter += 1;

// ===================== 线程 §4深空测绘：累积 -> 并行取出 =====================
//每源一条：preCheck 检查 stock_n，把它当并行数；start 一次扣光；静态产出 × 并行数。
//数值想调，只改每块里的物品与 tooltip。
RecipeBuilder.newBuilder("lx_sksdwyj_out0", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_0"]) ? 0 : map["stock_0"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_0"] = map["stock_0"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item208>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b近地信标")
.build();

RecipeBuilder.newBuilder("lx_sksdwyj_out1", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_1"]) ? 0 : map["stock_1"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_1"] = map["stock_1"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item207>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b熔狱信标")
.build();

RecipeBuilder.newBuilder("lx_sksdwyj_out2", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_2"]) ? 0 : map["stock_2"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_2"] = map["stock_2"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item206>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b穹末信标")
.build();

RecipeBuilder.newBuilder("lx_sksdwyj_out3", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_3"]) ? 0 : map["stock_3"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_3"] = map["stock_3"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item205>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b暮光信标")
.build();

RecipeBuilder.newBuilder("lx_sksdwyj_out4", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_4"]) ? 0 : map["stock_4"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_4"] = map["stock_4"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item204>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b精灵信标")
.build();

RecipeBuilder.newBuilder("lx_sksdwyj_out5", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_5"]) ? 0 : map["stock_5"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_5"] = map["stock_5"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item203>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b堙虚信标")
.build();

RecipeBuilder.newBuilder("lx_sksdwyj_out6", MACHINE, 200)
.requireResearch("Research_SKSDWYJ")
.addPreCheckHandler(function(event as RecipeCheckEvent) {
    val map = event.controller.customData.asMap();
    val s = isNull(map["stock_6"]) ? 0 : map["stock_6"].asInt();
    if (s <= 0) { event.setFailed("§7暂无待兑现的星核"); }
    else { verxParallel.syncRecipeLimit(event.activeRecipe, s); }
})
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) {
    val ctrl = event.controller;
    val data = ctrl.customData;
    val map = data.asMap();
    val bx = event.factoryRecipeThread.activeRecipe.parallelism;
    map["stock_6"] = map["stock_6"].asInt() - 1 * bx;
    ctrl.customData = data;
})
.addItemOutput(<contenttweaker:item202>)
.setThreadName("§4深空测绘").setMaxThreads(1)
.addRecipeTooltip("§7观测：§b须弥信标")
.build();

// ===================== 无尽催化剂加速升级 =====================
// 每消耗 1 个无尽催化剂（avaritia:resource:5），整机永久 +50% 速度；
// 累计上限 +800%（即 9 倍速），与加速火把独立叠加。
// 加速值存控制器自定义 NBT，挖掉控制器也会随掉落物保留（配合 mmce_controller_nbt 附属）。
function sksdAccel(ctrl as IMachineController) as int {
    val map = ctrl.customData.asMap();
    if (isNull(map["sksdAccel"])) { return 0; }
    return map["sksdAccel"].asInt();
}

function addSksdAccel(ctrl as IMachineController, gain as int) as void {
    val data = ctrl.customData;
    val map = data.asMap();
    var cur = 0;
    if (!isNull(map["sksdAccel"])) { cur = map["sksdAccel"].asInt(); }
    if (cur >= 800) { return; }
    var next = cur + gain;
    if (next > 800) { next = 800; }
    map["sksdAccel"] = next;
    ctrl.customData = data;
}

function checkSksdCap(event as RecipeCheckEvent) as void {
    if (sksdAccel(event.controller) >= 800) {
        event.setFailed("§c深空射电望远镜加速已达上限 800%。");
    }
}

function applySksdSpeed(ctrl as IMachineController) as void {
    val accel = sksdAccel(ctrl);
    if (accel <= 0) { return; }
    var dirty = false;
    val data = ctrl.customData;
    val map = data.asMap();
    for ar in ctrl.activeRecipeList {
        if (isNull(ar)) { continue; }
        if (ar.tick != 1) { continue; }
        var tt = ar.totalTick;
        if (tt <= 1) { continue; }
        // 幂等保护：/ct reload 重复注册本事件时，第二次不会对同一配方再缩一次
        val key = "sksd_tt_" + ar.registryName;
        val last = isNull(map[key]) ? -1 : map[key].asInt();
        if (last == tt) { continue; }
        var scaled = tt * 100 / (100 + accel);
        if (scaled < 1) { scaled = 1; }
        ar.totalTick = scaled;
        map[key] = scaled;
        dirty = true;
    }
    if (dirty) { ctrl.customData = data; }
}

RecipeBuilder.newBuilder("lx_sksdwyj_catalyst_speed_1", MACHINE, 1)
.addItemInput(<avaritia:resource:5>)
.setParallelized(false)
.setMaxThreads(1)
.addRecipeTooltip("§6加速升级：§7消耗 §d无尽催化剂 §7×1，整机永久加速 §a+50%§7（上限 §e800%§7）")
.addRecipeTooltip("§7每台最多 §e16 §7个，合计 §e+800%§7（9 倍速）")
.addPreCheckHandler(function(event as RecipeCheckEvent) { checkSksdCap(event); })
.addStartHandler(function(event as RecipeStartEvent) { addSksdAccel(event.controller, 50); })
.addFactoryStartHandler(function(event as FactoryRecipeStartEvent) { addSksdAccel(event.controller, 50); })
.build();

MMEvents.onMachinePostTick(MACHINE, function(event as MachineTickEvent) {
    val ctrl = event.controller;
    if (ctrl.world.remote || !ctrl.isWorking) {
        return;
    }
    applySksdSpeed(ctrl);
});
