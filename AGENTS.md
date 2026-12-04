# Sudu — 数独 AI 教练

Flutter（Web + Android）数独应用 + 教练引擎：技巧级提示、个人薄弱点画像、定向出题。

## 当前状态

- 2026-12-04：仓库初始化完成，尚无运行代码。
- 本机工具链：Node 已装；**Flutter SDK / Dart SDK 未安装**，Android SDK 未安装。动手写 Flutter 代码前先确认这三项。
- 规划见 [`README.md`](README.md)，术语见 [`GLOSSARY.md`](GLOSSARY.md)，决策见 [`docs/adr/`](docs/adr/)。

## 计划结构

```
app/                     Flutter 客户端（web + android 同一代码库）
packages/sudu_engine/    纯 Dart 引擎：盘面、生成、技巧阶梯、评级、提示
docs/agents/             agent 配置（issue tracker / triage / domain）
docs/adr/                架构决策记录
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
- 动工前先读 `GLOSSARY.md` 和相关 ADR；若产出与 ADR 冲突，显式指出而不是悄悄绕过。

## 常用命令

工具链安装后补全。预期：

```bash
dart test                                   # packages/sudu_engine
flutter test                                # app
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
