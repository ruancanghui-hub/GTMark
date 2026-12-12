# 动效验收清单（P0）

规则：每个路由须有 **进入感** + **主 CTA 按压反馈** + **≥1 处内容动效**；弱机可降级。

| 路由 / 表面 | 进入 | 主 CTA | 内容动效 | 状态 |
|-------------|------|--------|----------|------|
| Today | 列表淡入 | 中置加水 / 快捷杯 `_PressableScale` | 角色灌满状态机 `QwCharacterFill`（sip/celebrate/弱机降级） | P1 |
| Progress | Tab 切换 | — | 图表绘制 + 连续达标条 | P0 |
| Drink select | push | 网格项按压缩放 | — | 既有 |
| Slide drink | push | 确认按钮 | 液面滑动 | 既有 |
| Challenges sheet | sheet | 卡片按压 | — | P0 |
| Collection sheet | sheet | — | 主角色灌满 | P0 |
| Settings | push | ListTile | — | P0 |
| Tips（小知识） | push | 卡片 | — | P0 |
| Day recap | dialog | Got it | dialog 出现 | P0 基础 |

P1：关键节点状态机已落地（`character_motion.dart` + CustomPaint）。`.riv` / Lottie 资产到位后，按同一 `CharacterMotionPhase` 换后端即可。
