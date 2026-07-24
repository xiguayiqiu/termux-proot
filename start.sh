#!/data/data/com.termux/files/usr/bin/bash

unset LD_PRELOAD

# ================= 默认配置 =================
ROOTFS="${1:-alpine}"
SHELL="${2:-}"
HOME_DIR="/root"

# proot 路径
PROOT="/data/data/com.termux/files/usr/bin/proot"

# ================= 环境检查与安装 =================
if [ ! -x "$PROOT" ]; then
  echo "检测到 proot 未安装，正在自动安装..."
  pkg update -y && pkg install -y proot
  if [ ! -x "$PROOT" ]; then
    echo "错误: proot 安装失败，请手动运行 'pkg install proot' 安装"
    exit 1
  fi
  echo "proot 安装完成"
fi

# ================= Rootfs 检查 =================
ROOTFS_PATH="$HOME/$ROOTFS"
if [ ! -d "$ROOTFS_PATH" ]; then
  echo "错误: rootfs 目录 '$ROOTFS_PATH' 不存在"
  exit 1
fi

# ================= 自动检测 Shell =================
detect_shell() {
  local rootfs="$1"
  for shell in /bin/bash /bin/zsh /bin/ash /bin/sh; do
    if [ -e "$rootfs$shell" ] && [ -x "$rootfs$shell" ]; then
      echo "$shell"
      return 0
    fi
  done
  echo "/bin/sh"
}

if [ -z "$SHELL" ]; then
  SHELL=$(detect_shell "$ROOTFS_PATH")
fi

if [ ! -e "$ROOTFS_PATH$SHELL" ] || [ ! -x "$ROOTFS_PATH$SHELL" ]; then
  echo "警告: 指定的 shell '$SHELL' 不存在或不可执行，尝试使用 /bin/sh"
  if [ -e "$ROOTFS_PATH/bin/sh" ] && [ -x "$ROOTFS_PATH/bin/sh" ]; then
    SHELL="/bin/sh"
  else
    echo "错误: 无法找到可用的 shell"
    exit 1
  fi
fi

# ================= 自动检测发行版名称 =================
detect_distro() {
  local rootfs="$1"
  if [ -f "$rootfs/etc/os-release" ]; then
    grep -E "^PRETTY_NAME=" "$rootfs/etc/os-release" 2>/dev/null | cut -d'"' -f2
  elif [ -f "$rootfs/etc/issue" ]; then
    head -n1 "$rootfs/etc/issue" | sed 's/\\n.*//'
  else
    basename "$rootfs"
  fi
}

DISTRO_NAME=$(detect_distro "$ROOTFS_PATH")

# ================= 临时目录处理 =================
SYSTEM_TMP="$ROOTFS_PATH/tmp"
mkdir -p "$SYSTEM_TMP"
chmod 1777 "$SYSTEM_TMP" 2>/dev/null

# ================= 启动提示 =================
echo "启动 $DISTRO_NAME ($ROOTFS) 使用 shell: $SHELL..."

# ================= 启动 Proot =================
exec "$PROOT" \
  -r "$ROOTFS_PATH" \
  -b /dev \
  -b /proc \
  -b /sys \
  -b /tmp \
  -b /etc/resolv.conf
-b "$SYSTEM_TMP:/tmp" \
  -w "$HOME_DIR" \
  --kill-on-exit \
  -0 \
  --sysvipc \
  /usr/bin/env \
  PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
  HOME="$HOME_DIR" \
  TERM=xterm-256color \
  LANG=C.UTF-8 \
  TMPDIR="$SYSTEM_TMP" \
  "$SHELL" -l
