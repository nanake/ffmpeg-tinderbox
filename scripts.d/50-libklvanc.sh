#!/bin/bash

KLVANC_REPO="https://github.com/stoth68000/libklvanc.git"
KLVANC_COMMIT="8fa916b6a57905177b69168bd969b664a89fd724"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    git-mini-clone "$KLVANC_REPO" "$KLVANC_COMMIT" klvanc
    cd klvanc

    sed -i "/subdir('tools')/d" meson.build

    mkdir build && cd build

    local myconf=(
        --prefix="$FFBUILD_PREFIX"
        --buildtype=release
        -Ddefault_library=static
    )

    if [[ $TARGET == win* ]]; then
        myconf+=(
            --cross-file=/cross.meson
        )
    else
        echo "Unknown target"
        return -1
    fi

    meson setup "${myconf[@]}" ..
    ninja -j"$(nproc)"
    ninja install
}

ffbuild_configure() {
    echo --enable-libklvanc
}

ffbuild_unconfigure() {
    echo --disable-libklvanc
}
