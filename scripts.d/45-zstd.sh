#!/bin/bash

ZSTD_REPO="https://github.com/facebook/zstd.git"
ZSTD_COMMIT="9943ea1f2693dc150750b9b90ab728544431091d"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    git-mini-clone "$ZSTD_REPO" "$ZSTD_COMMIT" zstd
    cd zstd

    mkdir cmbuild && cd cmbuild

     cmake \
        -DCMAKE_TOOLCHAIN_FILE="$FFBUILD_CMAKE_TOOLCHAIN" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$FFBUILD_PREFIX" \
        -DZSTD_BUILD_{CONTRIB,PROGRAMS,SHARED,TESTS}=OFF \
        -DZSTD_BUILD_STATIC=ON \
        -DZSTD_LEGACY_SUPPORT=OFF \
        -GNinja \
        ../build/cmake
    ninja -j"$(nproc)"
    ninja install
}
