# k-realtime-srtp

K0551 · 媒体流保护 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 3711 SRTP 媒体流解保护与 64 包防重放滑窗：验证认证标签并拒绝窗口内重复包与超窗旧包。

## 架构与安装

根门面 [`realtime_srtp.k`](realtime_srtp.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import realtime_srtp;`：

```sh
k add kense-labs/k-realtime-srtp --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](realtime_srtp.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：顺序/乱序/重复/超窗旧包序号、有效与篡改认证标签组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
