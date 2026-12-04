# ADR-0002: Flutter 单代码库 + 纯 Dart 引擎

- 状态：已接受
- 日期：2026-12-04
- 决策者：项目维护者

## 背景

需要 Web 与 Android 同时可用。数独的合法性、唯一解、生成、技巧识别、评级、提示都是纯计算，应该能脱离 UI 与框架做毫秒级单测。

候选方案：

1. Flutter 单代码库（web + android），核心逻辑抽成纯 Dart 包。
2. React Native / uni-app + TypeScript，逻辑与 UI 同栈。
3. 两套原生（Kotlin + Web），共享一份逻辑的移植版本。

## 决策

1. 客户端用 **Flutter 单代码库**，目标平台 `web` 与 `android`（iOS 后续评估）。
2. 核心逻辑放 `packages/sudu_engine`，**纯 Dart、零 Flutter 依赖**；Flutter 层只做渲染、输入与平台能力。
3. 数据本地优先：无账号即可完整游玩；云同步是可选增强。
4. 测试分层：`dart test` 覆盖引擎，`flutter test` 覆盖 widget 与交互。

## 理由

- 一套语言、一套模型，Web 与 Android 共用 UI 和逻辑，维护成本最低。
- 纯 Dart 包可在 CLI/CI 直接跑，不启动模拟器，适合技巧阶梯这种重测试的模块。
- Flutter Web 可部署为静态站点，便于公开演示与分享。

## 后果

- Flutter Web 首包偏大，需要按需加载与资源优化。
- 需要 Dart/Flutter/Android 工具链；当前机器尚未安装。
- 若将来引擎要给脚本或后端复用，纯 Dart 包可直接被 Dart VM 调用。
