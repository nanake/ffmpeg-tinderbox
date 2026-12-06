#!/bin/bash

VULKAN_SHIM_REPO="https://github.com/BtbN/Vulkan-Shim-Loader.git"
VULKAN_SHIM_COMMIT="65b3936528cd92eb4ea3de485d03f858a3850484"

VULKAN_HEADERS_REPO="https://github.com/KhronosGroup/Vulkan-Headers.git"
VULKAN_HEADERS_COMMIT="v1.4.370"
VULKAN_HEADERS_TAGFILTER="v?.*.*"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    git-mini-clone "$VULKAN_SHIM_REPO" "$VULKAN_SHIM_COMMIT" vulkan
    cd vulkan

    git-mini-clone "$VULKAN_HEADERS_REPO" "$VULKAN_HEADERS_COMMIT" Vulkan-Headers
    cd Vulkan-Headers

    mkdir build && cd build

    cmake \
        -DCMAKE_TOOLCHAIN_FILE="$FFBUILD_CMAKE_TOOLCHAIN" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$FFBUILD_PREFIX" \
        -DVULKAN_HEADERS_ENABLE_INSTALL=YES \
        -DVULKAN_HEADERS_ENABLE_{MODULE,TESTS}=NO \
        -GNinja \
        ..
    ninja install

    cd ../..
    mkdir build && cd build

    cmake \
        -DCMAKE_TOOLCHAIN_FILE="$FFBUILD_CMAKE_TOOLCHAIN" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$FFBUILD_PREFIX" \
        -DVULKAN_SHIM_IMPERSONATE=ON \
        -GNinja \
        ..
    ninja "-j$(nproc)"
    ninja install
}

ffbuild_configure() {
    echo --enable-vulkan
}

ffbuild_unconfigure() {
    echo --disable-vulkan
}
