# k-storage-segment

K0675 · 可轮转记录段 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

可轮转日志段记录读取器，校验记录头魔数、长度边界与载荷校验和，绝不把损坏记录当作有效数据返回。

## 架构与安装

根门面 [`storage_segment.k`](storage_segment.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import storage_segment;`：

```sh
k add kense-labs/k-storage-segment --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](storage_segment.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：偏移 0..2、魔数有效 0..1、校验和有效 0..1 与截断状态 0..1 共 24 组段读取。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
