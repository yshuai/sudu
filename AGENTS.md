# Sudu — 数独 AI 教练

Flutter（Web + Android）数独应用 + 教练引擎：技巧级提示、个人薄弱点画像、定向出题。

## 当前状态

- 2026-12-05：仓库、技巧清单 v1 与方法论 v0.1 已就绪，尚无引擎代码。
- 本机工具链：Node、Dart SDK 3.14.2 已装；**Flutter SDK 未安装**，Android SDK 未安装。动手写 Flutter 代码前先确认这两项。
- 规划见 [`README.md`](README.md)，术语见 [`GLOSSARY.md`](GLOSSARY.md)，技巧清单见 [`docs/design/`](docs/design/)，决策见 [`docs/adr/`](docs/adr/)。

## 计划结构

```
app/                     Flutter 客户端（web + android 同一代码库）
packages/sudu_engine/    纯 Dart 引擎：盘面、生成、技巧阶梯、评级、提示
docs/agents/             agent 配置（issue tracker / triage / domain）
docs/adr/                架构决策记录
docs/design/             技巧清单与评级口径（v1 已冻结）
docs/methodology/        通用方法论：内核、闭环、策略、迁移
docs/research/           调研笔记
```

## 工程规则

- 引擎逻辑只放纯 Dart 包，能在 `dart test` 里跑；Flutter 层只做 UI 与平台适配。
- 提示必须“先讲技巧、再讲位置”，不直接给答案；任何提示都要能追溯到一条具体推理。
- 合法性、唯一解、难度评级、下一步提示由确定性代码判定，**不交给 LLM**。
- AI 只做结构化判断（技巧归类、薄弱点评分、提示层级）与可选文案；失败时必须回退到本地规则与模板。
- API key 只放在服务端代理，客户端永不内嵌。
- 成本护栏：单用户单日 AI 调用上限、按状态哈希缓存、无 key 时全功能可用（本地模式）。
- 术语使用 `GLOSSARY.md` 的定义，不自行发明同义词。
- 技巧清单 v1 已冻结（`docs/design/technique-catalog.v1.json`）：改 `level` / `weight` 必须新增 ADR，改清单后跑 `dart tools/verify_catalog.dart`。
- 方法论文档与数独实例分离：内核概念写 `docs/methodology/`，数独实现写 `docs/design/`；不要把「宫 / 候选数 / 技巧」写进内核文档。
- 动工前先读 `GLOSSARY.md` 和相关 ADR；若产出与 ADR 冲突，显式指出而不是悄悄绕过。

## 常用命令

```bash
dart tools/verify_catalog.dart               # 校验技巧清单（当前可用）
dart test                                   # packages/sudu_engine（尚未创建）
flutter test                                # app（尚未创建）
flutter run -d chrome                       # web 调试
flutter build apk --release                 # android
```

## Agent skills

### Issue tracker

Issues and specs live as GitHub issues in `yshuai/sudu`; use the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical labels, unchanged: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` at the repo root plus `docs/adr/`. See `docs/agents/domain.md`.
