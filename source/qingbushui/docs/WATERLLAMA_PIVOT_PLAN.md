# Waterllama 体验对标 — 分阶段规划

> 分支：`feat/waterllama-experience-pivot`  
> 领域词：仓库根 `CONTEXT.md`  
> ADR：`docs/adr/0001-waterllama-experience-pivot.md`

## 目标

把轻补水做成「干净、卡通角色、全页动效」的补水习惯产品：机制与动效气质对标 Waterllama，IP 与视觉自有。

## 信息架构

- 底栏：**Today | Progress**（中置加水）
- 设置：齿轮 → `/settings`
- 挑战 / 角色图鉴 / 小知识：浮层或子路由，不占底栏
- 首页唯一主操作：加水；角色灌满是反馈
- 解锁：达标养主角色；挑战解锁新角色

## 阶段

### P0（本分支主线）

- [x] 去广告（断开 AdMob 运行时）
- [x] 彻底移除 AdMob SDK / 清单密钥 / 隐私与上架文案中的广告声明
- [x] 2 Tab 主壳 + 设置路由
- [x] Today：主角色灌满反馈 + 微交互
- [x] Progress：图表 + 连续达标
- [x] 日终回顾基础版（达标时首次打开）
- [x] 挑战框架 + 4 挑战；角色 1 主 + 4 可解锁（进度写入 Store）
- [x] 饮品扩到约 20
- [x] Insights → 小知识入口（设置内）
- [x] 动效验收清单（逐路由）起步

### P1

- [x] 角色灌满关键态（`CharacterMotionPhase`；CustomPaint，可换 Rive/Lottie）
- [x] 自定义饮品、日历日志
- [x] iOS Home Widget（`QingWaterWidget` + App Group 同步）
- [x] Premium 钩子 UI（本地预览开关，无正式 IAP）
- [x] 内容管道加料（Tips 9→12：运动补水 / 换季护肤 / 压力饮水）

### P2

- [x] Apple Health / Health Connect 写入同步（手表经健康 App 可见）
- [x] 完整日终/月回顾（日终弹层 + Progress 日历月概览）
- [x] 智能提醒（进度感知文案 + 记录后重排）
- [x] 多语言扩展（中 / 英 / 日；设置页循环切换）
- [x] 正式 IAP（终身非消耗型 `com.nightelf.qingbushui.premium.lifetime`）
- [x] 独立 watchOS 伴侣（进度展示 + 快捷加水 + 表盘 complication + WatchConnectivity；见 `docs/APPLE_WATCH.md`）

## 明确不做

- Waterllama 羊驼 IP / 像素抄屏
- iMessage Stickers
- P0 广告、P0 追 140/150 内容量
- 修改 `source/src` 万年历模板

## 验收口径

- 每个路由：进入转场 + 主 CTA 按压反馈 + ≥1 处内容动效；弱机可降级
- `flutter test` 全通过
- P0 主路径：加水 → 角色灌满可见 → Progress 可查 → 设置可达
