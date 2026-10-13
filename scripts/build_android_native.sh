#!/bin/bash
set -e

# Directory setup
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== Building RTAB-Map Native Android 16 KB Aligned Libraries ==="
echo "Root directory: ${ROOT_DIR}"

ANDROID_NDK="${ANDROID_NDK:-/opt/android-sdk/ndk/21.4.7075529}"
PREFIX="${ANDROID_PREFIX:-/opt/android}"
API_LEVEL="${ANDROID_API:-24}"

# Step 1: Build host rtabmap-res_tool
echo "--- Step 1: Building host rtabmap-res_tool ---"
mkdir -p "${ROOT_DIR}/build_host"
cd "${ROOT_DIR}/build_host"
cmake -DANDROID_PREBUILD=ON ..
make -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)
RES_TOOL="${ROOT_DIR}/build_host/bin/rtabmap-res_tool"
if [ ! -f "${RES_TOOL}" ]; then
  RES_TOOL=$(find "${ROOT_DIR}/build_host" -name "rtabmap-res_tool" | head -1)
fi
echo "Found resource tool at: ${RES_TOOL}"

# Step 2: Build RTAB-Map for Android arm64-v8a with 16 KB page-size linker flags
echo "--- Step 2: Building RTAB-Map for Android (arm64-v8a) with 16 KB alignment ---"
mkdir -p "${ROOT_DIR}/build_android/arm64-v8a"
cd "${ROOT_DIR}/build_android/arm64-v8a"

cmake \
  -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK}/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_NDK="${ANDROID_NDK}" \
  -DANDROID_NATIVE_API_LEVEL="${API_LEVEL}" \
  -DBUILD_SHARED_LIBS=OFF \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="${PREFIX}/arm64-v8a" \
  -DCMAKE_FIND_ROOT_PATH="${PREFIX}/arm64-v8a/bin;${PREFIX}/arm64-v8a;${PREFIX}/arm64-v8a/share" \
  -DBUILD_EXAMPLES=OFF \
  -DBUILD_TOOLS=OFF \
  -DWITH_OPENGV=OFF \
  -DOpenCV_DIR="${PREFIX}/arm64-v8a/sdk/native/jni" \
  -DRTABMAP_RES_TOOL="${RES_TOOL}" \
  -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384" \
  -DCMAKE_MODULE_LINKER_FLAGS="-Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384" \
  ../..

make -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4) NativeRTABMap

# Step 3: Find generated libNativeRTABMap.so and copy to app/android/jniLibs
echo "--- Step 3: Copying rebuilt libNativeRTABMap.so ---"
GENERATED_SO=$(find "${ROOT_DIR}/build_android/arm64-v8a" -name "libNativeRTABMap.so" | head -1)
if [ -z "${GENERATED_SO}" ]; then
  echo "Error: libNativeRTABMap.so not found in build directory!"
  exit 1
fi
echo "Generated library: ${GENERATED_SO}"

mkdir -p "${ROOT_DIR}/app/android/jniLibs/arm64-v8a"
cp "${GENERATED_SO}" "${ROOT_DIR}/app/android/jniLibs/arm64-v8a/libNativeRTABMap.so"
echo "Successfully updated ${ROOT_DIR}/app/android/jniLibs/arm64-v8a/libNativeRTABMap.so"
