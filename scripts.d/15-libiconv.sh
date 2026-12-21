#!/bin/bash

# https://git.savannah.gnu.org/gitweb/?p=libiconv.git
LIBICONV_REPO="https://github.com/nanake/libiconv.git"
LIBICONV_COMMIT="71d2eed23e94264abb1fff81a2caedff0a6ce170"

GNULIB_REPO="https://github.com/coreutils/gnulib.git"
GNULIB_COMMIT="6a9e2aa0c36f82c8b94dc7f80c2983a8ad326fc7"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    git clone --filter=tree:0 --branch=master --single-branch "$LIBICONV_REPO" libiconv
    cd libiconv
    git checkout "$LIBICONV_COMMIT"

    git-mini-clone "$GNULIB_REPO" "$GNULIB_COMMIT" gnulib

    unset CC CFLAGS

    # remove hardcoded Automake version references
    find . -type f \( \
        -name 'Makefile*' -o \
        -name '*.sh' -o \
        -name '*.mk' \
    \) -exec sed -i \
        -E \
        -e 's/automake-[0-9]+(\.[0-9]+)*/automake/g' \
        -e 's/aclocal-[0-9]+(\.[0-9]+)*/aclocal/g' {} +

    local myconf=(
        --prefix="$FFBUILD_PREFIX"
        --disable-{shared,dependency-tracking}
        --enable-{static,extra-encodings}
        --with-pic
    )

    if [[ $TARGET == win* ]]; then
        myconf+=(
            --host="$FFBUILD_TOOLCHAIN"
        )
    else
        echo "Unknown target"
        return -1
    fi

    ./autogen.sh
    ./configure "${myconf[@]}"
    make -j"$(nproc)"
    make install
}

ffbuild_configure() {
    echo --enable-iconv
}

ffbuild_unconfigure() {
    echo --disable-iconv
}
