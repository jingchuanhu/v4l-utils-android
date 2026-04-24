#!/usr/bin/env bash
# 简单的 v4l2-ctl smoke test
# 用途：验证系统上是否有 /dev/video* 设备，并用 v4l2-ctl 执行几条常用命令以检测基本功能。

set -u

V4L2CTL_ARG=${1:-}

# 支持传入二进制路径或使用 PATH 中的 v4l2-ctl
if [ -n "$V4L2CTL_ARG" ]; then
    V4L2CTL="$V4L2CTL_ARG"
else
    V4L2CTL="v4l2-ctl"
fi

# 如果传入的是可执行文件路径就用它，否则尝试在 PATH 中查找
if [ -x "$V4L2CTL" ]; then
    :
else
    if command -v "$V4L2CTL" >/dev/null 2>&1; then
        V4L2CTL=$(command -v "$V4L2CTL")
    else
        echo "Error: v4l2-ctl not found. Provide path as first argument or install it in PATH." >&2
        exit 1
    fi
fi

echo "Using v4l2-ctl: $V4L2CTL"

# 查找 /dev/video* 设备
shopt -s nullglob
DEVICES=(/dev/video*)
shopt -u nullglob

if [ ${#DEVICES[@]} -eq 0 ]; then
    echo "No /dev/video* devices found on this system." >&2
    exit 2
fi

echo "Found devices: ${DEVICES[*]}"
FIRST=${DEVICES[0]}

# 1) 版本检查
echo "Running: $V4L2CTL --version"
if ! $V4L2CTL --version >/dev/null 2>&1; then
    echo "Failed to run '$V4L2CTL --version'" >&2
    exit 3
fi

# 2) 列出设备
echo "Running: $V4L2CTL --list-devices"
if ! $V4L2CTL --list-devices; then
    echo "--list-devices failed" >&2
    exit 4
fi

# 3) 列出第一个设备的格式（扩展）
echo "Running: $V4L2CTL -d $FIRST --list-formats-ext"
if ! $V4L2CTL -d "$FIRST" --list-formats-ext; then
    echo "--list-formats-ext failed on $FIRST" >&2
    exit 5
fi

# 4) 列出第一个设备的控件
echo "Running: $V4L2CTL -d $FIRST --list-ctrls"
if ! $V4L2CTL -d "$FIRST" --list-ctrls; then
    echo "--list-ctrls failed on $FIRST" >&2
    exit 6
fi

echo "Smoke test succeeded. Basic v4l2-ctl commands worked on $FIRST"
exit 0
