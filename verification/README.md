# 有限域契约验证

- 实现提交 `98d4c414ac2707f80bc8a01fa8d04c6f8aa864ef`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按点分名称选择单父环境，沿祖先链由根向子覆盖，保存层序与原行号。检测重名、未知环境、所选继承环和同层冲突。整次成功后才替换旧快照。未激活环境不校验内部字段，不支持多重继承或文件监听。
- [独立判据及枚举](model.k) 生成 128 个观察值，期望为真的有 80 个，为假的有 48 个。
- 输入边界为三个环境所有字段存在子集、四个选择及四种父环境，按独立优先级判断最终值、来源、缺失和循环。端到端另测三层覆盖、重复键定位、旧快照保留及空层切换。
- 契约文件 SHA-256 为 `01ad434431ee7b878a8bc016d3289425459d2e97abadc086990a57aaf470ba1d`。

## 结果

```text
states: 255 generated, 128 distinct, 0 left on queue, depth 2
actions (times enabled): Done=127 Evaluate=127
VERDICT: PASS
states: 257 generated, 129 distinct, 0 left on queue, depth 2
actions (times enabled): Done=128 Evaluate=128
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `entry.layer = layer;` 改为 `entry.layer = layer + 1;` 后，第 16 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
