# 竞品扫描：数独 + AI 教练

日期：2026-12-04。数据来自 GitHub API（星数、许可、最后推送时间为抓取时刻），会随时间变化。

## 结论先行

1. **Flutter 侧的“游戏”已经成熟**：`einsitang/sudoku-flutter`（191★，Apache-2.0）与 `VarunS2002/Flutter-Sudoku`（99★，GPL-3.0）证明单代码库可行，但它们停在游戏层，卡住只能看答案。
2. **技巧引擎的权威实现仍是 Java 的 Sudoku Explainer 系**：`SudokuMonster/SukakuExplainer`（111★，LGPL-2.1）提供技巧链与 SE 评级，是社区公认参照；Dart 侧没有等价库，**技巧阶梯要自研**。
3. **“提示讲技巧”已有小项目验证方向**：`conteit/sudoku-coach`、`frozenmango8/sudoku-coach` 都是 2026 年的 PWA/TS 项目，0★，只做“下一步技巧提示”，没有画像与定向出题。
4. **“按历史自适应”有人做，但停在难度**：`mariaob1201/sudoku`（Python + JS）按个人历史调整难度和提示，没有技巧级薄弱点。
5. **Jev 已被用于数独**：`jevplay-games/jev-sudoku-analytics`（Typedoku，MIT）用 Jev 做 AI 对手 + 事件级 analytics workbench，证明决策 API 接入可行；但它做的是竞速，不是教练。

**空白点 = 技巧阶梯提示 × 能力画像 × 定向出题 × Web+Android 单代码库 × 低成本决策 API。** 目前没有项目同时覆盖这五项。

## 对照表

| 项目 | 栈 / 语言 | ★ | 许可 | 它做了什么 | 它没做什么（我们的切入点） |
| --- | --- | --- | --- | --- | --- |
| [einsitang/sudoku-flutter](https://github.com/einsitang/sudoku-flutter) | Dart / Flutter | 191 | Apache-2.0 | 完整 Flutter 数独，后期加入 YOLOv8 拍照识别解题 | 提示偏“给答案”，无技巧画像与定向出题 |
| [VarunS2002/Flutter-Sudoku](https://github.com/VarunS2002/Flutter-Sudoku) | Dart / Flutter | 99 | GPL-3.0 | 成熟游戏本体、四档难度、笔记与提示 | 无教练层；GPL 传染性，代码不便直接借用 |
| [SudokuMonster/SukakuExplainer](https://github.com/SudokuMonster/SukakuExplainer) | Java | 111 | LGPL-2.1 | Sudoku Explainer 分支：技巧链、SE 评级、变体 | 桌面 Java；无移动端、无学习画像 |
| [jkomoros/sudoku](https://github.com/jkomoros/sudoku) | Go | 8 | Apache-2.0 | 求解、生成、难度评级，附真实解题数据校准难度的工具 | 无 UI 教练层；Go 生态与 Flutter 不通 |
| [kingofrainiscrazy952/sudoku-grid-atlas](https://github.com/kingofrainiscrazy952/sudoku-grid-atlas) | HTML | 53 | 未声明 | 训练器：可解 / 歧义 / 不可解盘面的全景练习 | 无个性化，无技巧画像 |
| [conteit/sudoku-coach](https://github.com/conteit/sudoku-coach) | TypeScript | 0 | Apache-2.0 | PWA，提示解释技巧而非直接给数字，离线优先 | 无画像、无定向生成、无移动端封装 |
| [frozenmango8/sudoku-coach](https://github.com/frozenmango8/sudoku-coach) | TypeScript | 0 | MIT | 浏览器内“下一逻辑步”提示 | 同上；仅单页 |
| [jevplay-games/jev-sudoku-analytics](https://github.com/jevplay-games/jev-sudoku-analytics)（Typedoku） | JS / Cloudflare Worker | 0 | MIT | 与 Jev 同题竞速；服务端时钟；事件级 analytics workbench | 竞速玩法，不是教学；无技巧掌握度模型 |
| [netomi/sudoku-trainer](https://github.com/netomi/sudoku-trainer) | Kotlin | 4 | GPL-2.0 | 求解器 + 训练器 | 2020 年老项目，无 AI/画像 |
| [HubertBertling/sudokuTrainer](https://github.com/HubertBertling/sudokuTrainer) | JavaScript | 2 | 未声明 | 经典数独全主题练习概览 | 无 AI、无个性化 |
| [TerminalDZ/sudoku-lib](https://github.com/TerminalDZ/sudoku-lib) | Python / React | 2 | 未声明 | AI 求解器 + REST API + 响应式前端 | 提示是“上下文建议”，无技巧归因 |

## 关于“俄罗斯方块式的 AI 建议”

俄罗斯方块 AI 的推荐落点之所以有用，是因为它把“当前局面 → 可执行动作 → 后果”压成一次即时决策，并给出备选。

数独的等价物不是“答案”，而是：

- **当前盘面**下有哪些可用技巧（按难度从低到高）；
- 每个技巧**指向哪个单元 / 哪组候选**；
- 执行后**删掉哪些候选、填入哪个数**；
- 以及“如果你不想用高阶技巧，还有哪条更长但更基础的路径”。

这正是 Hint Ladder 要解决的问题，也是现有 App 普遍缺失的一层。

## 许可注意

- `SukakuExplainer` 是 LGPL-2.1：可参考其技巧定义与评级思路，**不直接移植代码**到 MIT 项目。
- `VarunS2002/Flutter-Sudoku` 是 GPL-3.0：同样只做行为参考。
- `einsitang/sudoku-flutter` 是 Apache-2.0：若要复用其 UI 组件，保留 NOTICE 即可。
