# k-config-profile

K0212 · 运行环境切换 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按点分名称选择单父环境，沿祖先链由根向子覆盖，保存层序与原行号。检测重名、未知环境、所选继承环和同层冲突。整次成功后才替换旧快照。未激活环境不校验内部字段，不支持多重继承或文件监听。

## 架构与安装

公开接口与实现位于 [`config_profile.k`](config_profile.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_profile;`：

```sh
k add kense-labs/k-config-profile --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_profile.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个环境所有字段存在子集、四个选择及四种父环境，按独立优先级判断最终值、来源、缺失和循环。端到端另测三层覆盖、重复键定位、旧快照保留及空层切换。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
