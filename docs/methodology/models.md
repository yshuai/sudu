# 模型：题目、学习者、课程图

配套：[`README.md`](README.md) · [`loop-and-data.md`](loop-and-data.md)

## 1. 题目模型（item model）

一道题不是「难 / 不难」一个标签，而是一组参数：

| 参数 | 含义 | 来源 |
| --- | --- | --- |
| `item_id` / `item_version` | 题目标识与参数版本 | 内容哈希 + 生成器版本 |
| `skills` | 解这道题会涉及的技能集合 | 适配器分析 |
| `required_skills` | 不会就不能独立解出的技能 | 适配器分析（最省力路径） |
| `difficulty_raw` | 适配器口径的难度（数独 0–10） | 技巧路径 / 人工 / 生成器目标 |
| `difficulty_logit` | 校准后的标尺位置 | 先验映射，后用作答数据校准 |
| `discrimination` | 区分度：能力差一点，成功率差多少 | 作答数据校准 |
| `expected_time_s` | 预期耗时 | 先验；用真实时长校准 |
| `first_pass_rate` | 首次独立通过率 | 作答数据累计 |
| `calibration_state` | `prior` / `observed` / `anchor` | 校准流程 |
| `novelty` | 与用户最近做过的题的相似度 | 嵌入 / 技巧集合重叠 |

### 难度从 raw 到 logit

`raw` 是领域可解释的分数（数独的技巧评级），`logit` 是测量用的连续标尺：

```
difficulty_logit = a + b * difficulty_raw      // 初始线性映射，a、b 由 anchor 题估计
p_success        = σ(discrimination * (ability_logit - difficulty_logit))
```

- 没有作答数据时，`difficulty_logit` 只有先验，`calibration_state = prior`。
- 有 30 次以上作答后，进入 `observed`，用下面的更新式微调。
- `anchor` 是固定题（20–30 道，覆盖全难度带），用来把不同批次/不同版本的标尺钉住；anchor 不参与常规更新。

### 题目参数的更新（与能力联合估计，小步长）

一次作答 `o ∈ {0,1}`，预测 `p = σ(ability - difficulty)`：

```
ability_logit    ← ability_logit    + K_a * (o - p)
difficulty_logit ← difficulty_logit - K_i * (o - p)
```

- `K_a` 随作答次数递减（初值约 0.3，下限 0.05）；`K_i` 约为 `K_a / 3`，避免一道题被一次作答带偏。
- 只有在 `calibration_state = observed` 的题上更新难度；`prior` 题只更新能力。
- 同一次作答同时更新人与题会「双重计数」，所以 `K_i` 显著小于 `K_a`；校准目标是长期稳定，不是单次拟合。

## 2. 学习者模型（learner model）

### 2.1 能力 `ability`

- 标尺：logit（`ability_logit`），与 `difficulty_logit` 同尺度。
- 估计：Elo / Glicko 类在线更新；保留 `RD`（不确定度）。
- 对外展示：`ability_p75` = 当前能力下「预测成功率 75%」的难度，即
  `ability_logit - logit(0.75)`，再映射回 0–10 的展示刻度。
- 决策只在 `RD` 足够小（例如 < 0.5 logit）时使用点估计；否则偏向保守（降难度、加题量）。

### 2.2 技巧掌握度 `mastery`

- 单位：每个技能 ID 一个 0–1 估计 + 不确定度。
- v0.1 用 Beta 计数，但**按题目难度加权**，修正「难题做对」和「简单题做错」的含金量：

```
success 权重 w_s = 1 + (1 - p_pred)
fail    权重 w_f = 1 + p_pred
assisted 权重    = 0.5 * w_f
α ← α + w_s        （成功）
β ← β + 0.5*w_f    （用 level ≥ 3 提示后做对）
β ← β + w_f        （失败 / 超时 / 猜测）
mastery = α / (α + β)
```

- 机会只在技能成为 `next_best` 时记（见 [`../design/rating-rubric.md`](../design/rating-rubric.md)）；没有机会不记失败。
- 衰减：按天乘 0.99，下限 0.1。
- 升级方向：技能数据足够后，用 per-skill Elo 替代 Beta（见「未决」）。

### 2.3 保持率 `retention`

- 每个技能（或题型）维护半衰期 `half_life_days`。
- `p_retain(t) = 0.5^(t / half_life_days)`。
- 复习成功 → `half_life *= 1.5`（上限 180 天）；复习失败 → `half_life *= 0.5`（下限 0.5 天）。
- 复习题到期条件：`p_retain < 0.8` 或到期日已到。
- 后续可替换为 FSRS 类调度，但事件契约不变。

### 2.4 提示依赖 `hint dependence`

- 定义：`assisted / (success + assisted + fail)`，按会话/周做滑动窗口。
- 用途：护栏（高于 0.5 降难度）、画像（低于 0.2 视为独立）。
- 不用它直接改 mastery 公式，避免双重惩罚。

## 3. 课程图（curriculum graph）

### 结构

- 节点：技能 ID（如 `x_wing`）+ 元技能（`scanning` / `notation` / `time_management`）。
- 边：前置关系（`A → B` 表示学 B 前应先掌握 A），可带强度 0–1。
- 状态：每个节点 `locked / unlocked / learning / mastered`。

### 门槛（mastery gate）

解锁下一技能需要同时满足：

1. 前置技能的 `mastery ≥ 0.70`；
2. 前置技能至少 5 次机会，且最近 3 次为独立成功（无 level ≥ 3 提示）；
3. 该技能的复习 `retention ≥ 0.80`（若已安排复习）。

不满足则进入 `remediation`：降一档难度、补前置、加提示层数。

### 数独的初始课程图（示例，待数据校准）

```
full_house ─┐
hidden_single ─┼→ pointing ─→ naked_pair ─→ naked_triple ─→ x_wing ─→ swordfish
naked_single ─┘        └→ claiming ─→ hidden_pair ─→ hidden_triple ─→ xy_wing ─→ xyz_wing
                                                           └→ unique_rectangle
x_wing / swordfish / xy_wing ─→ x_chain ─→ xy_chain ─→ aic ─→ forcing_chain
```

- 边是**近似教学顺序**，不是严格逻辑依赖；后续用「不会 A 时 B 的成功率」数据校准边的强度。
- 「由易到难」= 在图上按 topological 推进 + 门槛；不是一条固定线。

## 4. 冷启动与摸底

- 摸底 12–20 题，覆盖 level 1–4；自适应：从中等难度开始，成功升一档，失败降一档。
- 停止条件：能力区间宽度 < 0.8 logit，或题量用尽。
- 输出：`ability_logit`、各技能先验 `mastery`（未测到的技能给 0.5）、`RD`。
- 跳过摸底：`ability = 0`（中位），先验 0.5，第一次会话用「宽采样」策略（见 policy）。

## 5. 明确不建模的东西

- 动机、疲劳、注意力：v0.1 不做潜变量，只用护栏与会话规则约束（见 [`policy-and-eval.md`](policy-and-eval.md)）。
- 长期人格/学习风格：不做，避免伪科学式个性化。
- 「题感」「灵感」：不做，归因到技巧与题目参数。

## 6. 未决

- 能力估计：Elo/Glicko vs IRT 2PL vs 分位法（待 Q7）。
- 课程图来源：手工 DAG vs 数据学习 vs LLM 生成后人工审（待 Q8）。
- 校准数据从哪来：自有用户、公开题库、合成作答（待 Q9 的一部分）。
