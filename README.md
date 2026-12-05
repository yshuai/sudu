# Sudu · 数独 AI 教练

> 一个会讲“为什么”的数独 App：不只告诉你填哪个数，而是指出你该用哪个技巧、你在哪类推理上反复卡住，然后针对性地给你出题。

Flutter 单代码库覆盖 **Web + Android**，核心引擎为纯 Dart，可离线运行；AI 只做“便宜的结构化判断”，不承担规则判定。

## 为什么再做一款数独

现有 App 大致分两类：

- **纯游戏**：题目、计时、排行。卡住只能看答案，或者干脆放弃。
- **纯解题器**：直接给数字，或给一条“答案路径”，学不到技巧。

缺的是中间层：**像俄罗斯方块 AI 推荐落点那样，给出“下一步可用的技巧 + 为什么 + 备选方案”，并把每次卡住变成下一次的练习题。**

竞品扫描见 [`docs/research/2026-12-04-competitive-scan.md`](docs/research/2026-12-04-competitive-scan.md)。

## 三个核心能力

1. **技巧级提示（Hint Ladder）**
   五层递进：技巧名 → 涉及单元 → 关键候选 → 删数/填数 → 完整推理解释。永不直接给答案，任何提示可追溯到一条具体推理。
2. **薄弱点画像（Weak-spot Profile）**
   记录每步耗时、提示层级、删数是否正确、卡住时长，按技巧维度估算掌握度（例如“唯一余数熟练、X-Wing 未掌握”）。
3. **定向出题（Targeted Drill）**
   生成器按“解出该题需要哪些技巧”筛选题目，优先练最弱技巧，配合间隔重复；难度用技巧评级而不是“空格数量”。

## 成本模型

判定、校验、提示、评级全部由本地规则引擎完成，**每次推理 0 成本**。只有“判断/打分/归类”才调用决策 API：

| 用途 | 方案 | 成本 |
| --- | --- | --- |
| 下一步提示、合法性校验、难度评级 | 本地 Dart 技巧引擎 | $0 |
| 技巧归类、薄弱点评分、提示层级选择 | Jev（System One，$0.042/1M 输入，输出免费） | 约 $0.00008/次 |
| 教练文案 | 模板优先；可选便宜 LLM | 可关闭 |

详见 [`docs/research/2026-12-04-ai-cost.md`](docs/research/2026-12-04-ai-cost.md)。

## 路线图

- [x] 仓库、文档与 agent 配置
- [x] 技巧清单与评级口径 v1（[`docs/design/`](docs/design/)）
- [x] 方法论 v0.1：通用内核 + 六段闭环（[`docs/methodology/`](docs/methodology/)）
- [ ] `sudu_engine`：盘面模型、唯一解计数、合法性校验
- [ ] `sudu_engine`：技巧阶梯与难度评级
- [ ] `sudu_engine`：按技巧定向的生成器与分层提示
- [ ] Flutter 骨架：Web + Android 构建通过
- [ ] 盘面交互、候选数、笔记
- [ ] 提示卡片与复盘界面
- [ ] 解题事件埋点与薄弱点画像
- [ ] 定向练习与间隔重复
- [ ] Jev 适配器 + 服务端代理（key 不进客户端）
- [ ] Web 部署与 Android 构建

## 仓库结构

```
app/                     Flutter 客户端（web + android）
packages/sudu_engine/    纯 Dart 引擎（不依赖 Flutter）
docs/agents/             agent 配置
docs/adr/                架构决策
docs/design/             技巧清单与评级口径
docs/methodology/        通用方法论（内核 / 闭环 / 策略 / 迁移）
docs/research/           调研笔记
GLOSSARY.md              领域词汇表
```

## 开发环境

- Dart SDK 3.14.2：已安装（`dart tools/verify_catalog.dart` 可直接跑）。
- Flutter SDK、Android SDK、Chrome：**尚未在本机安装**。
- 引擎包可用 `dart test` 单独测试，不依赖模拟器。

## 许可

MIT，见 [`LICENSE`](LICENSE)。
