# 技巧清单 v1（已冻结）

- 版本：**v1**，冻结于 2026-12-05
- 范围：经典 9×9 数独（不含变体、不含杀手/锯齿等）
- 机器可读源：[`technique-catalog.v1.json`](technique-catalog.v1.json)（数值以 JSON 为准）
- 校验：`dart tools/verify_catalog.dart`（校验 JSON 不变量，并比对本文表格）

## 两级刻度

| 刻度 | 含义 |
| --- | --- |
| `level`（1–8） | 技巧阶梯的一档，用于 UI 分档与提示顺序；同一档内允许不同 `weight`。 |
| `weight`（0–10） | 连续难度权重，参与题目评级（见 [`rating-rubric.md`](rating-rubric.md)）。同一档内的细微差别由它表达。 |

## 清单

`v1` 列：✅ = 第一版实现；— = 已有 ID 与定义，留到后续版本实现。

| Level | ID | 中文 | English | Weight | v1 | 一句话规则 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `full_house` | 满屋 | Full House | 0.8 | ✅ | 单元已有 8 格数字时，填最后一格。 |
| 1 | `hidden_single` | 隐性唯一数 | Hidden Single | 1.0 | ✅ | 某数字在一个单元里只剩一个可放位置。 |
| 1 | `naked_single` | 唯一余数 | Naked Single | 1.2 | ✅ | 某格只剩一个候选。 |
| 2 | `pointing` | 宫区锁定 | Pointing | 2.0 | ✅ | 宫内某数字的候选全在同一行/列，排除该行/列在宫外的该数字。 |
| 2 | `claiming` | 行列锁定 | Claiming | 2.0 | ✅ | 行/列内某数字的候选全在同一宫，排除该宫在行/列外的该数字。 |
| 3 | `naked_pair` | 显性数对 | Naked Pair | 3.0 | ✅ | 同单元两格候选完全相同且只有两个，排除同单元其他格的这两数。 |
| 3 | `hidden_pair` | 隐性数对 | Hidden Pair | 3.2 | ✅ | 同单元两数字只出现在同两格，排除这两格的其他候选。 |
| 3 | `naked_triple` | 显性三数组 | Naked Triple | 3.4 | ✅ | 同单元三格候选并集恰为三个数字，排除同单元其他格这三数。 |
| 3 | `hidden_triple` | 隐性三数组 | Hidden Triple | 3.6 | ✅ | 同单元三数字只出现在同三格，排除这三格的其他候选。 |
| 4 | `naked_quad` | 显性四数组 | Naked Quad | 4.0 | — | 同单元四格候选并集恰为四个数字，排除同单元其他格这四数。 |
| 4 | `hidden_quad` | 隐性四数组 | Hidden Quad | 4.2 | — | 同单元四数字只出现在同四格，排除这四格的其他候选。 |
| 4 | `x_wing` | X-Wing | X-Wing | 4.4 | ✅ | 数字 d 在两行各恰两候选且同处两列；从这两列其他格删 d。 |
| 4 | `skyscraper` | 天桥 | Skyscraper | 4.6 | ✅ | 两行各只有两个 d 候选，一端同列（基座）；从同时看见两个塔顶的格删 d。 |
| 4 | `two_string_kite` | 双线风筝 | Two-String Kite | 4.6 | ✅ | 一行与一列各只有两个 d 候选，一端同宫；从同时看见两个自由端的格删 d。 |
| 4 | `bug_plus_one` | BUG+1 | BUG+1 | 4.6 | — | 除一格三候选外其余未定格均双候选；填只出现一次的候选（依赖唯一解）。 |
| 4 | `empty_rectangle` | 空矩形 | Empty Rectangle | 4.8 | — | 某宫 d 候选只占一行与一列（空矩形），配合强链删数。 |
| 4 | `unique_rectangle` | 唯一矩形 | Unique Rectangle | 4.8 | ✅ | 两行两列四格形成 ab/ab/ab/abc 模式，据唯一解删 c（v1 先实现 Type 1/2）。 |
| 5 | `swordfish` | 剑鱼 | Swordfish | 5.0 | ✅ | d 在三行每行 2–3 候选且并集列数为 3；从这三列其他格删 d。 |
| 5 | `xy_wing` | XY-Wing | XY-Wing | 5.2 | ✅ | pivot {x,y} 与两 pincer {x,z}/{y,z} 互见；从同时看见两 pincer 的格删 z。 |
| 5 | `jellyfish` | 水母 | Jellyfish | 5.4 | — | d 在四行每行 2–4 候选且并集列数为 4；从四列其他格删 d。 |
| 5 | `w_wing` | W-Wing | W-Wing | 5.6 | — | 两个相同双值格 {x,y} 由 x 的强链相连；从同时看见两格的格删 y。 |
| 5 | `xyz_wing` | XYZ-Wing | XYZ-Wing | 5.8 | ✅ | pivot {x,y,z} 与两 pincer {x,z}/{y,z} 互见；从同时看见三格的格删 z。 |
| 6 | `x_chain` | 单数链 | X-Chain | 6.4 | — | 单数字 d 的强弱链交替，两端为强链端；从同时看见两端的格删 d。 |
| 7 | `xy_chain` | 双值链 | XY-Chain | 7.0 | — | 双值格链相邻共享候选，首尾同候选 y；从同时看见首尾的格删 y。 |
| 7 | `aic` | 交替推理链 | AIC | 7.4 | — | 任意候选的强弱交替链（含 group node），首尾同候选且为强链端时删数/填数。 |
| 8 | `forcing_chain` | 强制链 | Forcing Chain | 8.4 | — | 对某双值格两候选分别假设，两分支同结论；据此填数或删数。 |
| 8 | `guess` | 试数 | Guess | 10.0 | — | 无逻辑步可用时假设填数；不计入掌握度，只标记题目需试数。 |

统计：**27 个技巧 ID，其中 v1 实现 16 个**（level 1–5）。未实现的 ID 先冻结，避免后续改名与返工。

## 判定规则细节

### basic（基础扫描，level 1）

- `full_house`：对 27 个单元逐一检查，若某单元已填 8 格，剩余格直接填剩余数字。
- `hidden_single`：对每个单元与数字 d，统计 d 的可放位置；恰好 1 个则填。
- `naked_single`：某格候选集大小为 1 则填。

### intersection（交叉排除，level 2）

- `pointing`：对每个宫 B 与数字 d，若 d 在 B 内全部候选位置都落在同一行（或列）L，则从 L 上 B 之外的格删 d。
- `claiming`：对每个行/列 L 与数字 d，若 d 在 L 内全部候选位置都落在同一宫 B，则从 B 内 L 之外的格删 d。

### subset（子集，level 3–4）

- 显性子集（naked pair/triple/quad）：某单元内 n 个格的候选并集大小恰为 n，则同单元其余格不能取这些数字。
- 隐性子集（hidden pair/triple/quad）：某单元内 n 个数字的可放位置并集恰为 n 个格，则这些格不能取其他数字。
- 判定时**显性优先于隐性**（同等 n 下更容易看见），输出顺序按 weight 升序。

### fish（鱼，level 4–5）

- `x_wing`：数字 d 在两行中各恰有两个候选，且都落在相同的两列；从这两列的其余格删 d。行列对称同理。
- `swordfish`：d 在三行中每行的候选列数为 2–3，并集列数恰为 3；从这三列的其余格删 d。
- `jellyfish`：同构，行数/列数为 4。

### single_digit_pattern（单数图案，level 4）

- `skyscraper`：两行各只有两个 d 候选，其中一端共列（基座），两个「塔顶」不同列；从同时看见两个塔顶的格删 d。
- `two_string_kite`：一行与一列各只有两个 d 候选，且行、列各有一端同宫；从同时看见两个自由端的格删 d。
- `empty_rectangle`：某宫内 d 的候选只分布在同一行与同一列（含交点，形成「空矩形」）；配合一条 d 的强链，从同时看见行端与列端的格删 d。

### uniqueness（唯一性，level 4）

- `unique_rectangle`：两行两列四格，三个格候选为 {a,b}，第四格为 {a,b,c}；据「唯一解」假设删去 c（Type 1）。Type 2 为两个 {a,b,c} 相对、两个 {a,b} 同侧，删共同可见格的 c。
- `bug_plus_one`：除一格三候选外，其余未定格全部是双候选，且三候选格内有一个数字只出现一次；填该数字。依赖唯一解假设。

### bivalue（双值链，level 5）

- `xy_wing`：pivot P 候选 {x,y}；两个 pincer P1 {x,z}、P2 {y,z} 都与 P 互见；从同时看见 P1、P2 的格删 z。
- `xyz_wing`：pivot P 候选 {x,y,z}；pincer 同上且都与 P 互见；从同时看见 P、P1、P2 的格删 z。
- `w_wing`：两个候选相同的双值格 {x,y}，由数字 x 的一条强链（共轭对）连接；从同时看见这两个格的格删 y。

### chain（链，level 6–8）

- `x_chain`：单一数字 d 上强弱链交替，起点与终点均为强链端；从同时看见两端的格删 d。
- `xy_chain`：双值格链，相邻格共享一个候选；首尾共享候选 y 时，从同时看见首尾的格删 y。
- `aic`：任意候选上的强弱交替链（含 group node）；首尾为同一候选且为强链端时删数或填数。
- `forcing_chain`：对某双值格的两个候选分别假设，两条分支都推出同一结论，则据此填数或删数。

### fallback（兜底，level 8）

- `guess`：所有技巧都不适用时，存在需要假设的盘面。它不是「技巧」，只用于标记 `requiresGuess`，且题目评级直接封顶 10.0。

## 提示五层（与清单绑定）

| 层级 | 内容 | 例 |
| --- | --- | --- |
| 1 | 技巧名 + 一句话定义 | 「这里可以用 XY-Wing」 |
| 2 | 单元 / 区域高亮 | 高亮涉及的两个 pincer 与 pivot |
| 3 | 关键候选高亮 | 显示要删的 z 出现在哪些格 |
| 4 | 完整动作 | 「r4c7 删 3」或「r4c7 填 5」 |
| 5 | 推理解释 | 链路径与为什么成立 |

规则：默认从 1 开始逐层升级；可跳级；掌握度判定中 **level ≥ 3 记为 assisted**。

## 掌握度信号

每个技巧的「机会」由下一最佳步（`next_best`，见评级口径）触发：

| 结果 | 判定 | 计入 |
| --- | --- | --- |
| success | 90 秒内执行了与 `next_best` 匹配的任一实例，且未用 level ≥ 3 的提示 | α +1 |
| assisted | 先用了 level ≥ 3 提示，再执行正确动作 | β +0.5 |
| fail | 超时、错误填数（含猜测），或跳到 weight 高 2 档以上的技巧 | β +1 |

`mastery = α / (α + β)`，α、β 先验均为 1，按天衰减（0.99/天，下限 0.1）。`mastery < 0.45` 且 `exposure ≥ 5` 判为薄弱点。

## 变更规则

- ID 不可改名、不可复用；删除技巧需新增 ADR。
- `level` / `weight` 调整必须走新 ADR（会改变所有题目的评级）。
- 把某个 `—` 的 ID 升为 ✅（实现）属于小版本，不需要 ADR，但要同时更新本表、JSON 与测试。
