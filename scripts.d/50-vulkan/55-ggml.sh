#!/bin/bash

GGML_REPO="https://github.com/ggml-org/ggml.git"
GGML_COMMIT="1b7fc2e968acd728a254926a97e673ce375e0942"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerstage() {
    to_df "RUN --mount=type=bind,src=${SELF},dst=/stage.sh --mount=type=bind,src=patches/ggml,dst=/patches run_stage /stage.sh ${SELF}"
}

ffbuild_dockerbuild() {
    git-mini-clone "$GGML_REPO" "$GGML_COMMIT" ggml
    cd ggml

    for patch in /patches/*.patch; do
        echo "Applying $patch"
        git am "$patch"
    done

    mkdir build && cd build

    # vulkan-shaders-gen requires the host compiler g++ and its libstdc++.a
    # which is not available yet. In fact, vulkan-shaders-gen is a host tool,
    # hence, no need for static linking.
    unset CXXFLAGS LDFLAGS

    cmake \
        -DCMAKE_TOOLCHAIN_FILE="$FFBUILD_CMAKE_TOOLCHAIN" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$FFBUILD_PREFIX" \
        -DBUILD_SHARED_LIBS=OFF \
        -DGGML_{ALL_WARNINGS,BUILD_{EXAMPLES,TESTS},CCACHE,NATIVE}=OFF \
        -DGGML_{AVX,AVX2,BMI2,F16C,FMA,SSE42,STATIC,VULKAN}=ON \
        -DGGML_VULKAN_SHADERC_PREFIX="$FFBUILD_PREFIX" \
        -GNinja \
        ..
    ninja -j"$(nproc)"
    ninja install

    # For some reason, these lack the lib prefix
    shopt -s nullglob
    for libfile in "$FFBUILD_PREFIX"/lib/ggml*.a; do
        ln -sf "$(basename "${libfile}")" "$(dirname "${libfile}")/lib$(basename "${libfile}")"
    done
}
