#!/bin/bash

ANDROID_NDK_HOME=/home/jch/work/android/SDK/ndk-bundle

# 检查 NDK 路径
if [ -z "$ANDROID_NDK_HOME" ]; then
    echo "Error: ANDROID_NDK_HOME is not set."
    echo "Please set it, e.g.: export ANDROID_NDK_HOME=/path/to/your/ndk"
    exit 1
fi

# 默认参数
API_LEVEL=${ANDROID_API:-30}
ARCH=${ANDROID_ARCH:-aarch64}
HOST_TAG="linux-x86_64" # 根据实际系统修改，如果是 macOS 则为 darwin-x86_64

# 根据架构设置编译器前缀
case $ARCH in
    aarch64)
        TARGET="aarch64-linux-android"
        CPU="armv8-a"
        CPU_FAMILY="aarch64"
        ;;
    arm)
        TARGET="armv7a-linux-androideabi"
        CPU="armv7-a"
        CPU_FAMILY="arm"
        ;;
    x86_64)
        TARGET="x86_64-linux-android"
        CPU="x86-64"
        CPU_FAMILY="x86_64"
        ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
    ;;
esac

TOOLCHAIN="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/$HOST_TAG"
CLANG_PREFIX="$TOOLCHAIN/bin/$TARGET$API_LEVEL"

# 生成 Meson 交叉编译文件
cat <<EOF > android_cross.ini
[binaries]
c = '$CLANG_PREFIX-clang'
cpp = '$CLANG_PREFIX-clang++'
ar = '$TOOLCHAIN/bin/llvm-ar'
strip = '$TOOLCHAIN/bin/llvm-strip'
pkgconfig = 'false'

[host_machine]
system = 'android'
cpu_family = '$CPU_FAMILY'
cpu = '$CPU'
endian = 'little'

[properties]
c_args = ['-DD_GNU_SOURCE', '-DANDROID']
cpp_args = ['-DD_GNU_SOURCE', '-DANDROID']
EOF

echo "Generated android_cross.ini"

# 执行 Meson 配置
# 针对 Android 禁用 GUI 和部分不兼容组件
meson setup build-android \
    --cross-file android_cross.ini \
    -Dqv4l2=disabled \
    -Dqvidcap=disabled \
    -Dgconv=disabled \
    -Dlibdvbv5=disabled \
    -Dv4l2-tracer=disabled \
    -Db_staticpic=true \
    --prefix=/data/local/tmp/v4l-utils

echo "Setup complete. Run 'ninja -C build-android' to build."
