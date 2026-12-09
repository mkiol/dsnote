set(rnnoise_source_url "https://github.com/freedv/rnnoise/archive/fc853c0d8520e7d27d3c4347cd599eb4cc0f4387.zip")
set(rnnoise_checksum "7a7ff55f11f4384c78e816f253571e0e663a36790b7d08e8aac7b138f18ffa34")

if(${autoconf_bin} MATCHES "-NOTFOUND$")
   message(FATAL_ERROR "autoconf not found but it is required to build rnnoise")
endif()
if(${automake_bin} MATCHES "-NOTFOUND$")
   message(FATAL_ERROR "automake not found but it is required to build rnnoise")
endif()
if(${libtool_bin} MATCHES "-NOTFOUND$")
   message(FATAL_ERROR "libtool not found but it is required to build rnnoise")
endif()

# adding prefix rnnoise_ to avoid symbol collision with libopus
set(rnnoise_cflags
    "-Dpitch_downsample=rnnoise_pitch_downsample \
    -Dpitch_search=rnnoise_pitch_search \
    -Dremove_doubling=rnnoise_remove_doubling \
    -D_celt_lpc=rnnoise__celt_lpc \
    -Dcelt_iir=rnnoise_celt_iir \
    -D_celt_autocorr=rnnoise__celt_autocorr \
    -Dcompute_gru=rnnoise_compute_gru \
    -Dcompute_dense=rnnoise_compute_dense \
    -fpie")

set(rnnoise_opts --enable-rtcd)

ExternalProject_Add(rnnoise
    SOURCE_DIR ${external_dir}/rnnoise
    BINARY_DIR ${PROJECT_BINARY_DIR}/external/rnnoise
    INSTALL_DIR ${PROJECT_BINARY_DIR}/external
    URL ${rnnoise_source_url}
    URL_HASH SHA256=${rnnoise_checksum}
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
    PATCH_COMMAND patch --batch --unified -p1 --directory=<SOURCE_DIR> -i ${patches_dir}/rnnoise.patch
    CONFIGURE_COMMAND cp -r --no-target-directory <SOURCE_DIR> <BINARY_DIR> && <BINARY_DIR>/autogen.sh &&
        <BINARY_DIR>/configure --prefix=<INSTALL_DIR> --libdir=<INSTALL_DIR>/lib
        --disable-examples --disable-doc --disable-shared --enable-static --with-pic
        CFLAGS=${rnnoise_cflags}
        ${rnnoise_opts}
    BUILD_COMMAND ${MAKE}
    BUILD_ALWAYS False
    INSTALL_COMMAND make DESTDIR=/ install
)

list(APPEND deps_libs "${external_lib_dir}/librnnoise.a")

list(APPEND deps rnnoise)
