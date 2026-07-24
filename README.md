# Termux-proot

在 Termux 中通过 proot 运行 Linux 发行版（如 Alpine）的启动脚本。

## 使用

```bash
./start.sh [发行版名称] [shell]
```

- `发行版名称` — rootfs 目录名（默认: `alpine`）
- `shell` — 指定登录 shell（默认自动检测）

### 示例

```bash
./start.sh alpine
./start.sh alpine /bin/ash
./start.sh ubuntu /bin/bash
```

## 前置依赖

- [Termux](https://termux.com/)
- [proot](https://github.com/termux/proot)（脚本会自动安装）

## 目录结构

- `start.sh` — 启动脚本
- `README.md` — 本文件
- `alpine/` — Alpine rootfs（示例）