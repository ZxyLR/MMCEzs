#priority 100
#loader crafttweaker reloadable

import novaeng.hypernet.RegistryHyperNet;
import novaeng.hypernet.research.ResearchCognitionData;

// ---------------------------------------------------------- ⑧ 精灵魔力回路回环（高新科研下游 · 魔法与算力结合）
RegistryHyperNet.addResearchCognitionData(
    ResearchCognitionData.create(
        "Research_MLHLHH",
        "§b精灵回路重构",
        <modularmachinery:mlhlhh_controller>,        // 解锁物品：控制器（非集成）
        6.9,
        28 * 1000,                                   // 需要研究点 28000
        500.0,                                       // 最低算力 500 TFLoPS
        [
            "§4§l「精灵魔力回路 · 网络重构」",
            "",
            "§a复杂的魔法回路已经不是正常研究可以解决的了,必须借助强大的计算机网络才可以进行重构,",
            "§a魔法与科技进行结合,进行周密的计算。",
            "",
            "§6§l接入方式：",
            "§b手持 §e<HyperNet 网络密钥卡> §b对准 §e精灵魔力回路回环集成控制器 §b右键。",
            "§b当屏幕提示 §a[写入成功] §b时，代表该机组已并入你的 HyperNet 网络。",
            "",
            "§6§l网络开销：",
            "§b·最低算力要求：§b500.0 T FloPS",
            "§b·需要研究点：§928,000",
        ],
        [
            "§2强大的计算机网路经过长时间计算已经彻底重构了神秘的精灵回路,现在可以像制作芯片一样雕刻魔法物品了",
            "§2解锁 §5精灵魔力回路回环控制器 §2的制造与 HyperNet 接入资格",
            "",
        ],
        [
            "Research_GXKY"
        ]
    )
);

// ---------------------------------------------------------- ⑨ 超频舱（等级0）
RegistryHyperNet.addResearchCognitionData(
    ResearchCognitionData.create(
        "Research_MLHLHH_OC0",
        "§b超频舱研究",
        <mmce_complement:overclock_hatch>,
        7.2,
        30 * 1000,
        666.0,
        [
            "§4§l「超频舱 · 等级 0」",
            "",
            "§a复杂的魔法回路已经完全被攻克,现在可以借助强大的计算机网络进行升级,",
            "§a在魔法环境下进行科技的研制,或许真的可以出现奇迹。",
            "",
            "§6§l网络开销：",
            "§b·最低算力要求：§b666.0 T FloPS",
            "§b·需要研究点：§930,000",
        ],
        [
            "§2强大的计算机网路经过长时间计算初步研制出了试用的道具,具体如何,拭目以待",
            "§2解锁 §5超频舱（等级0）§2的制造",
            "",
        ],
        [
            "Research_MLHLHH"
        ]
    )
);

// ---------------------------------------------------------- ⑩ 超频舱（等级1）
RegistryHyperNet.addResearchCognitionData(
    ResearchCognitionData.create(
        "Research_MLHLHH_OC1",
        "§b超频舱 · 进阶研究",
        <mmce_complement:overclock_hatch:1>,
        7.7,
        36 * 1000,
        800.0,
        [
            "§4§l「超频舱 · 等级 1」",
            "",
            "§a对超频仓进行进一步研究,或许还能更上一层。",
            "",
            "§6§l网络开销：",
            "§b·最低算力要求：§b800.0 T FloPS",
            "§b·需要研究点：§936,000",
        ],
        [
            "§2研制成功,计算机网络的强大远超想象之中",
            "§2解锁 §5超频舱（等级1）§2的制造",
            "",
        ],
        [
            "Research_MLHLHH_OC0"        // 前置改为超频舱0
        ]
    )
);

// ---------------------------------------------------------- ⑪ 超频舱（等级2）
RegistryHyperNet.addResearchCognitionData(
    ResearchCognitionData.create(
        "Research_MLHLHH_OC2",
        "§b超频舱 · 极限研究",
        <mmce_complement:overclock_hatch:2>,
        7.7,
        36 * 1000,
        1024.0,
        [
            "§4§l「超频舱 · 等级 2」",
            "",
            "§a更强大的超频仓,正是我们需要的。",
            "",
            "§6§l网络开销：",
            "§b·最低算力要求：§b1024.0 T FloPS",
            "§b·需要研究点：§936,000",
        ],
        [
            "§2虽然研制出来了,但是似乎很不稳定,以目前的技术来说,再往下一步,非常艰难",
            "§2解锁 §5超频舱（等级2）§2的制造",
            "",
        ],
        [
            "Research_MLHLHH_OC1"        // 前置改为超频舱1
        ]
    )
);