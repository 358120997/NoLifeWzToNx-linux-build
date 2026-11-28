#!/bin/bash
# build_linux.sh - 编译 NoLifeWzToNx (Linux x86_64)
set -e

echo "=== 检查依赖 ==="
if ! command -v g++ >/dev/null 2>&1; then
  echo "缺少 g++，尝试安装 build-essential..."
  sudo apt-get update -y
  sudo apt-get install -y build-essential liblz4-dev zlib1g-dev
fi
if ! command -v g++ >/dev/null 2>&1; then
  echo "无法安装 g++，退出"
  exit 1
fi

echo "=== 编译 libsquish（DXT 纹理解压）==="
mkdir -p build
SQUISH_DIR="includes/libsquish"
SQUISH_OBJS=()
for f in "$SQUISH_DIR"/*.cpp; do
  obj="build/$(basename "${f%.cpp}").o"
  g++ -O2 -fPIC -c "$f" -o "$obj" -I"$SQUISH_DIR"
  SQUISH_OBJS+=("$obj")
done
echo "libsquish 编译完成，共 ${#SQUISH_OBJS[@]} 个对象文件"

echo "=== 编译主程序 ==="
g++ -O2 -std=c++17 \
  -DLZ4_DISABLE_DEPRECATE_WARNINGS \
  -DNL_NO_CODECVT \
  -Iincludes/libsquish \
  -Iincludes/lz4_v1_8_2_win64/include \
  -Iincludes/zlib/include \
  Keys.cpp NoLifeWzToNx.cpp \
  "${SQUISH_OBJS[@]}" \
  -llz4 -lz \
  -o build/NoLifeWzToNx

echo "=== 编译完成 ==="
ls -la build/NoLifeWzToNx
file build/NoLifeWzToNx || true

