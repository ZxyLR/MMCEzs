#loader avaritiaitem
 
import mods.avaritiaitem.AvaritiaItemBuilder;
import mods.avaritiaitem.ItemPrimer;

//物品注册名(必须全小写, 且用下划线分隔单词)；最大单组数量；物品模型type名(必须全局唯一，推荐和物品注册名相同)。
//
//===========================================================================================
// AvaritiaItemBuilder 完整 API（已对照 [AVA特效]AvaritiaItem-1.0.0-beta 字节码逐条核实）
//
// 注册名会被模组 toLowerCase 处理，所以写小写即可。
// 下面所有方法都返回 ItemPrimer，可以任意链式搭配；只有 create() 没有返回值，用来收尾。
//===========================================================================================
//
//AvaritiaItemBuilder.registerItem("data_card", 64, "data_card")
//    // 通过以下方式添加的特效可自由搭配, 自己决定哪个特效需要, 哪个不需要
//
//    // ---------- 光环 ----------
//    //.shouldDrawHalo(true) // 是否显示光环
//    //.haloSize(8) // 显示光环时必填 光环大小(1-16)
//    //.haloColour("808080") // 显示光环时选填 光环颜色 为十六进制颜色 ， 如果设置了光环图片 请不要调用此方法
//    //.haloTextures("halo_image") // 显示光环时选填 光环自定义图片, 只需输入名称不需要后缀, 透明度需要自己使用图片编辑器修改, 如果不设置此项将显示原版无尽的光环 同样需要放到 ./minecraft/resources/avaritiaitem/textures/items 文件夹内
//    // ★ 本版本【没有】 haloOpacity，写 .haloOpacity(100) 会直接报错。光环透明度只能改图片本身。
//
//    // ---------- 宇宙背景 ----------
//    //.shouldDrawCosmic(true) // 是否渲染宇宙背景
//    //.mask("data_card_mask") // 上方为true时必填 渲染宇宙背景区域的图片,放置位置同上方光环图片, 必须完全覆盖原图且不需要显示的区域使用全黑像素覆盖(#000000), 需要显示区域使用灰色覆盖(即图片编辑器的颜色选择器中rgb色盘的最左边一列的颜色)
//    //.maskOpacity(1.0f) // 宇宙背景透明度 推荐值 1.0f
//
//    // ---------- 其它 ----------
//    //.shouldDrawPulse(true) // 是否显示脉冲特效(即无尽催化剂的抖动效果)
//    //.colorfulName(true) // 是否为物品名称添加炫彩动态效果
//    //.addTooltip("§a这是第一条tooltip") // 添加物品 tooltip
//    //.addTooltip("这是第二条tooltip", true) // 添加物品 tooltip 同时设置为炫彩效果
//    //.create();
//
//    // ---------- 不能用链式调用的 ----------
//    // 注册名 / 最大堆叠 / type 只能通过 registerItem 的三个参数设置，
//    // 没有 .name() / .maxStackSize() / .type() 这种链式写法（模组没把它们暴露给 ZenScript）。
//
//===========================================================================================
// ★ 配套文件（少一个物品就会显示紫黑格 / 名字变成原始 key）：
//   1) resources/avaritiaitem/textures/items/<type>.png   ← 贴图，必须小写 .png
//   2) resources/avaritiaitem/lang/zh_cn.lang             ← item.avaritiaitem.<注册名>.name=中文名
//   3) resources/avaritiaitem/cc_blockstates/<type>.json  ← 游戏首次加载时由模组自动生成，不用手写
//===========================================================================================
//
	
AvaritiaItemBuilder.registerItem("lx_a1", 64, "lx_a1")
.shouldDrawHalo(false)
.shouldDrawCosmic(false)
.shouldDrawPulse(true) // 是否显示脉冲特效(即无尽催化剂的抖动效果)
.colorfulName(true) // 是否为物品名称添加炫彩动态效果
.addTooltip("§a洗尽执念") // 添加物品 tooltip
.create();
AvaritiaItemBuilder.registerItem("wxbs_a1", 64, "wxbs_a1")
.shouldDrawHalo(false)
.shouldDrawCosmic(false)
.shouldDrawPulse(true) // 是否显示脉冲特效(即无尽催化剂的抖动效果)
.colorfulName(true) // 是否为物品名称添加炫彩动态效果
.addTooltip("§a圆润澄澈") // 添加物品 tooltip
.create();
AvaritiaItemBuilder.registerItem("wxsj_a1", 64, "wxsj_a1")
.shouldDrawHalo(false)
.shouldDrawCosmic(false)
.shouldDrawPulse(true) // 是否显示脉冲特效(即无尽催化剂的抖动效果)
.colorfulName(true) // 是否为物品名称添加炫彩动态效果
.addTooltip("§a万物杂质皆被涤尽") // 添加物品 tooltip
.create();
AvaritiaItemBuilder.registerItem("wxsj_a2", 64, "wxsj_a2")
.shouldDrawHalo(false)
.shouldDrawCosmic(false)
.shouldDrawPulse(true) // 是否显示脉冲特效(即无尽催化剂的抖动效果)
.colorfulName(true) // 是否为物品名称添加炫彩动态效果
.addTooltip("§a一切物质都会被时序侵蚀") // 添加物品 tooltip
.create();
AvaritiaItemBuilder.registerItem("zw_a1", 64, "zw_a1")
.shouldDrawHalo(false)
.shouldDrawCosmic(false)
.shouldDrawPulse(true) // 是否显示脉冲特效(即无尽催化剂的抖动效果)
.colorfulName(true) // 是否为物品名称添加炫彩动态效果
.addTooltip("§a流转时序，重塑光阴，于轮回之中窥见岁月的本源。") // 添加物品 tooltip
.create();