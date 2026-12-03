#priority -1000

import mods.modularmachinery.MMEvents;
import mods.modularmachinery.ControllerGUIRenderEvent;

// ============================================================================
// 《科技之境 - VerX》全服公共 GUI 总控脚本
// 职责：
//   1. 为没有自定义 GUI 的模块化机械注册统一 VerX 科技风 HUD
// 注意：本文件注册 MMEvents.onControllerGUIRender，故不使用 reloadable 加载器，
//       避免重载时重复注册事件导致 HUD 内容叠加。
// ============================================================================

// 公共 HUD 注册器：所有参数均为形参，回调闭包只捕获形参，保证 1.12.2 ZenScript 合法。
function registerPublicGui(machineId as string, title as string, supportsTorch as bool, hasFactory as bool) as void {
    MMEvents.onControllerGUIRender(machineId, function(event as ControllerGUIRenderEvent) {
        event.extraInfo = verxParallel.appendHud(verxLib.buildPublicHud(title, event.controller, supportsTorch, hasFactory), event.controller, machineId);
    });
}

// ============================================================================
// 公共科技风 HUD（仅覆盖 hasCustomGUI == false 的机器，共 79 台）
// ============================================================================

// ---- 根目录 ----
registerPublicGui("alloy_furnace", "Alloy Smelter", true, false);
registerPublicGui("assembly_line", "Assembly Line", true, false);
registerPublicGui("iron_centrifuge", "Iron Reinforced Centrifuge", true, false);
registerPublicGui("pcb", "PCB设备", true, false);
registerPublicGui("transformer", "Power Transformer", true, false);
registerPublicGui("zzlt", "中子凝流矩阵", true, true);
registerPublicGui("XLDY", "修罗地狱模拟器", true, true);
registerPublicGui("tudoumolifengche", "土豆§b魔力风车", true, false);
registerPublicGui("kun", "坤", true, false);
registerPublicGui("jichu", "魔力洗矿机", true, false);
registerPublicGui("FHXCNS", "复合型聚能式离心机", true, true);
registerPublicGui("HECHENG", "奇点合成矩阵", true, false);
// registerPublicGui("lx_arcane_orb", "奥秘法球·虹晶天穹", false, false);  // 已迁至 verx_mmceme_gui_events.zs 多视图交互 HUD
registerPublicGui("tuzai", "屠宰砧板", true, true);
registerPublicGui("dcfdj", "强化§9地磁发电塔", true, false);
registerPublicGui("HXRLC", "恒星熔炼场", true, false);
registerPublicGui("zhandou", "战斗模拟器", true, true);
registerPublicGui("xhwzyh", "星辉物质液化器", true, true);
registerPublicGui("xhjhjt", "星辉聚合祭坛", true, false);
registerPublicGui("jxkj", "机械框架压印机", true, false);
registerPublicGui("mzlt", "梦蒸馏塔", true, false);
registerPublicGui("zwnjjt", "植物凝聚祭坛", true, false);
registerPublicGui("zwwzzh", "植物物质转换器", true, false);
registerPublicGui("zwjlm", "植物精灵门", true, false);
registerPublicGui("zwfwjt", "植物符文祭坛", true, false);
registerPublicGui("xkj", "洗矿机", true, false);
registerPublicGui("hyjhc", "海洋精华池", true, false);
registerPublicGui("wencha", "温§c差§b发电器", true, false);
registerPublicGui("bootes_ritual", "牧夫座§r§5仪式构建器", true, false);
registerPublicGui("ysj", "猪猪压缩机", true, false);
registerPublicGui("zqs", "知瑾树", true, false);
registerPublicGui("fzj", "矿元再生炉", true, true);
registerPublicGui("shudao", "聚合输导装置", true, false);
registerPublicGui("zlt", "致密型蒸馏塔[弃用]", true, false);
registerPublicGui("TWGJDJT", "通往§6古§e今§r的§a祭坛", true, true);
registerPublicGui("mlyhq", "魔力液化器", true, true);
registerPublicGui("mofayishi", "魔法仪式", true, true);

// ---- add ----
registerPublicGui("Neutron_activator", "光质子§6注能器", true, false);
registerPublicGui("engineering_inscriber", "工程压印器", true, false);
registerPublicGui("HXRLCMK2", "恒星熔炼场MK2", true, false);
registerPublicGui("numerical_control_machine", "数控锻压机床", true, false);
registerPublicGui("Power Evaporation Plant", "电力蒸馏塔", false, true);
// registerPublicGui("MKMEK", "模块化数字组装机", true, false); // 已迁至 模块化数字组装机.zs 自定义并行 HUD
registerPublicGui("yhqd_hcj", "永恒奇点合成机", true, false);
registerPublicGui("jyrl", "经验电力熔炉", true, false);

// ---- Nova_Core ----
registerPublicGui("extendable_calculator_subsystem_l4", "ECO - §bC4 §9可扩展计算子系统", false, false);
registerPublicGui("extendable_calculator_subsystem_l6", "ECO - §6C6 §9可扩展计算子系统", false, false);
registerPublicGui("extendable_calculator_subsystem_l9", "ECO - §5C9 §9可扩展计算子系统", false, false);
registerPublicGui("extendable_digital_storage_subsystem_l4", "ECO - §bL4 §9可扩展存储子系统", false, false);
registerPublicGui("extendable_digital_storage_subsystem_l6", "ECO - §6L6 §9可扩展存储子系统", false, false);
registerPublicGui("extendable_digital_storage_subsystem_l9", "ECO - §5L9 §9可扩展存储子系统", false, false);
registerPublicGui("extendable_fabricator_subsystem_l4", "ECO - §bF4 §e可扩展合成子系统", false, false);
registerPublicGui("extendable_fabricator_subsystem_l6", "ECO - §bF6 §e可扩展合成子系统", false, false);
registerPublicGui("extendable_fabricator_subsystem_l9", "ECO - §bF9 §e可扩展合成子系统", false, false);

// ---- 模块化建筑 ----
// registerPublicGui("lx_dragonsoul_furnace", "[§c龙魂工程§8]§7龙魂熔炉", false, true);  // 已迁至 龙魂熔炉.zs 专属龙炎 HUD
registerPublicGui("lx_dragonvein_hub", "[§d龙脉工程§8]§7四相龙脉枢纽", false, true);
// registerPublicGui("lx_zzzs", "机械星辉圣殿", false, true);  // 已迁至 verx_mmceme_gui_events.zs 多视图交互 HUD
// registerPublicGui("lx_jbfyd", "磁约束聚变反应堆", false, true);  // 已迁至 磁约束聚变反应堆.zs 定制遥测 HUD
registerPublicGui("hypernet_terminal", "HyperNet §5科技网络终端", true, true);
registerPublicGui("lx_xhjqpt", "星核汲取平台", true, true);
registerPublicGui("lx_jxxm", "机械星门", true, true);
registerPublicGui("jhalloy_furnace", "匠魂炉", true, true);
registerPublicGui("uuwz", "终极物质再造机", true, true);
// registerPublicGui("lx_cqyjs", "苍穹研究所", true, true);  // 已迁至 verx_mmceme_gui_events.zs 多视图交互 HUD
registerPublicGui("lx_yjc", "高新科研场", true, true);

// ---- 科技核心 ----
registerPublicGui("gongye_antimatter", "[§f工业§r]大型反物质聚合器", false, false);
registerPublicGui("gongye_dimensional_collector", "[§f工业§r]大型维度气体收集阵列", false, false);
registerPublicGui("shengchanhua", "[§a植魔§r]机械化生产花", false, false);
registerPublicGui("matter_unpacker", "[§f工业§r]物质球拆解机", false, false);
// registerPublicGui("modular_tower", "[§c终§6极§r]§b通量能源存储高塔", false, false);  // 已迁至 科技核心_通量能源存储高塔.zs 定制单滑块 9 档 HUD

// ---- 辅助搭建 ----
registerPublicGui("as_wcjt", "五彩祭坛搭建", true, false);
registerPublicGui("as_gmjt", "共鸣祭坛搭建", true, false);
registerPublicGui("as_ysjz", "四对一祭坛搭建", true, false);
registerPublicGui("as_thjt", "天辉祭坛搭建", true, false);
registerPublicGui("as_jnsj", "强效聚能水晶搭建", true, false);
registerPublicGui("as_jhq", "星能聚合器搭建", true, false);
registerPublicGui("as_xhjt", "星辉祭坛搭建", true, false);
registerPublicGui("XMFYSLBDJ", "血魔法仪式留白搭建器", true, false);
