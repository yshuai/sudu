# Design

本目录放「引擎要先定死的东西」，与具体代码实现分离：

- [`technique-catalog.md`](technique-catalog.md)：技巧清单 v1（已冻结），27 个 ID，v1 实现 16 个。
- [`technique-catalog.v1.json`](technique-catalog.v1.json)：机器可读源，引擎与测试直接读它。
- [`rating-rubric.md`](rating-rubric.md)：题目评级、技巧掌握度、提示层级、定向出题的算法口径。

改动流程：先改 JSON 与 Markdown，再跑 `dart tools/verify_catalog.dart`；改 `level` / `weight` 需要新 ADR。
