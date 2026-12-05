# 闭环与数据契约

配套：[`README.md`](README.md)

## 六段闭环，逐段定义

### 1. Observe（观察）

- 输入：用户在题目上的动作（填数、删候选、笔记、撤销、请求提示、放弃）。
- 处理：以 `attempt` 为单位收集，按 `seq` 追加；客户端本地队列，断网可续传。
- 输出：六类事件（见下）。
- 硬规则：
  - **append-only**：事件只追加，不修改；撤销也是一条事件。
  - **幂等**：每条事件带客户端生成的 `event_id`，重复上报只落一次。
  - **时间**：统一 UTC ISO-8601；同时记录 `client_monotonic_ms` 用于计算间隔。

### 2. Estimate（估计）

- 输入：事件 + 题目参数。
- 处理：更新 `ability`、`mastery`、`retention`、`hint dependence`；保留不确定度。
- 输出：模型快照（带 `model_version`、`estimated_at`、区间）。
- 硬规则：
  - 每个估计都带**置信区间/不确定度**；没有不确定度的点估计不进入策略。
  - 先验显式化：新用户用领域先验，老用户用上次快照 + 衰减。

### 3. Decide（决策）

- 输入：模型快照、课程图、当前会话预算、护栏状态。
- 处理：选择动作 `review` / `learn` / `drill` / `vary` / `rest`，并给出目标成功率与题量。
- 输出：决策记录（`decision_id`、候选动作、打分、被哪些约束否决）。
- 硬规则：
  - **可解释**：每个决策能回放成「为什么选它、为什么不选别的」。
  - **护栏优先**：护栏触发时，决策直接降级（减题量、降难度、结束会话）。

### 4. Prescribe（处方）

- 输入：动作、目标技巧集合、目标成功率、题量、时限。
- 处理：从题库选/生成满足条件的题；不足时降级（放宽 ±0.1 难度、允许相近技巧）。
- 输出：`prescription`：目标、题目列表、每题的预期成功率、完成条件、复盘要求。
- 硬规则：
  - 题目必须携带完整参数（难度、技能集合、版本）。
  - 处方里的题不得超出「目标技巧 + 一档」的难度上限。

### 5. Verify（验证）

- 输入：处方执行过程中的事件。
- 处理：判定每题 success / assisted / fail；计算处方级指标（成功率、提示依赖、耗时）。
- 输出：`outcome`（题目级与处方级）+ 归因草案。
- 硬规则：
  - 成功/失败口径在**开始前**就写进处方，不能事后改。
  - 归因区分：题目太难、技巧没掌握、策略不合适、状态/运气。

### 6. Update（更新）

- 输入：outcome + 旧模型/旧策略。
- 处理：更新模型与策略权重；记录版本与变更原因；必要时回滚。
- 输出：新模型快照、`update_log`。
- 硬规则：
  - 模型/策略更新必须可回滚，且保留旧版本。
  - 一次会话内不基于「本次结果」立刻大改模型；先记账，再批量更新。

## 六类事件契约

`event_contract.version = 1`。字段可增不可改；新增字段必须有默认值。

### `session`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `session_id` | string | 客户端生成，全局唯一 |
| `user_id` | string | 本地匿名 ID；登录后关联 |
| `started_at` / `ended_at` | ISO-8601 | UTC |
| `entry` | enum | `placement` / `review` / `drill` / `free_play` |
| `policy_version` | string | 会话开始时的策略版本 |
| `curriculum_version` | string | 课程图版本 |
| `app_version` / `domain` | string | 客户端与领域标识 |

### `attempt`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `attempt_id` | string | 一次解题 |
| `session_id` | string | |
| `item_id` / `item_version` | string | 题目与参数版本 |
| `started_at` / `ended_at` | ISO-8601 | |
| `duration_ms` | int | 实际用时（不含后台） |
| `outcome` | enum | `solved` / `abandoned` / `failed` |
| `max_hint_level` | int | 0–5，0 表示未用提示 |
| `hints_used` | int | 次数 |
| `guesses` | int | 无逻辑依据的填数次数 |
| `restarts` | int | 重开次数 |

### `move`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `attempt_id` | string | |
| `seq` | int | 从 1 递增 |
| `at` | ISO-8601 | |
| `computer_ms` | int | 相对上一步的间隔 |
| `action` | enum | `place` / `eliminate` / `note` / `undo` |
| `target` | string | 适配器定义的位置标识（数独为 `r4c7`） |
| `value` | string | 填入/删除的值 |
| `correct` | bool? | 确定性判定；`null` 表示不可判定（如笔记） |
| `matched_technique` | string? | 该动作命中的技巧 ID（适配器产出） |
| `source` | enum | `user` / `hint` / `auto` |
| `latency_ms` | int | 从上次有效进展到本步 |

### `hint`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `attempt_id` | string | |
| `level` | int | 1–5 |
| `technique_id` | string? | 提示指向的技巧 |
| `requested_at` / `shown_at` | ISO-8601 | |
| `followed` | bool? | 用户是否按提示执行（可空） |
| `effective` | bool? | 是否帮助推进（可空） |

### `item`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `item_id` | string | 题目标识（内容哈希优先） |
| `item_version` | string | 参数/生成器版本 |
| `domain` | string | 领域标识 |
| `skills` | string[] | 解路径涉及的技能 ID |
| `required_skills` | string[] | 「必须会」的技巧集合 |
| `difficulty_raw` | double | 适配器口径难度（数独为 0–10） |
| `difficulty_logit` | double? | 校准后的标尺位置；未校准为空 |
| `discrimination` | double? | 区分度；未校准为空 |
| `expected_time_s` | int? | 预期耗时 |
| `calibration_state` | enum | `prior` / `observed` / `anchor` |
| `solution_hash` | string | 解/答案哈希，便于校验与去重 |
| `uniqueness` | enum? | `unique` / `multiple` / `none`（领域可选） |

### `outcome`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `attempt_id` | string | |
| `result` | enum | `success` / `assisted` / `fail` |
| `p_success_expected` | double | 做题前模型预测的成功率 |
| `duration_ms` | int | |
| `ability_delta` | double? | 本次对 ability 的更新量 |
| `mastery_deltas` | object? | 按技巧的更新量 |
| `attribution` | enum? | `item_hard` / `skill_gap` / `policy_miss` / `noise` |
| `prescription_id` | string? | 所属处方 |

## 回放不变量

1. 给定事件日志 + 当时版本，能重算出当时的模型快照（允许微小浮点差异）。
2. 每个 `outcome` 都能追溯到对应 `attempt` 与 `item`。
3. 每个 `prescription` 都能追溯到当时的 `decision`。
4. 任何一次模型更新都有 `update_log`（原因、旧值、新值、版本）。
5. 删除用户数据 = 删除事件 + 模型快照 + 处方；不保留派生缓存。

## 隐私边界

- 本地优先：默认不离开设备；同步是显式开启。
- 不采：设备指纹、通讯录、精确位置、键盘级输入。
- 可导出：用户可导出完整事件与模型（JSON），随时迁走。
