#!/usr/bin/env bash

set -e

# set VERSION_CODENAME based on /etc/os-release
source /etc/os-release

VERSION="4.9.2"
REV="1"
ARCH="amd64"

DIST=$VERSION_CODENAME
# DIST="resolute"
# DIST="trixie"

if [ -z "$DIST" ]; then
    echo "Failed to detect distro name"
    exit 1
fi

echo "Building version ${VERSION} for ${DIST}"

LDIR="$(
    cd "$(dirname "$0")"
    pwd -P
)"
DS_DIR="dsnote_${VERSION}-${REV}+${DIST}_${ARCH}"
DS_DEB="${DS_DIR}/DEBIAN"
DS_DOC="${DS_DIR}/usr/share/doc/dsnote"
SOURCEDIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILDDIR="$(cd "$(dirname "$0")" && pwd)/build"

mkdir -p "$BUILDDIR" && cd "$BUILDDIR"

CMAKE="-DCMAKE_BUILD_TYPE=Release \
       -DCMAKE_INSTALL_PREFIX=/usr \
       -DBUILD_VOSK=OFF \
       -DDOWNLOAD_VOSK=ON \
       -DBUILD_WHISPERCPP_VULKAN=ON \
       -DBUILD_RUBBERBAND=OFF \
       -DBUILD_TAGLIB=OFF \
       -DBUILD_XZ=OFF \
       -DBUILD_LIBARCHIVE=OFF \
       -DBUILD_PCRE2=OFF \
       -Wno-dev"

# Build for CUDA if needed packages are found
# Building for the 'native' CUDA architecture means that a binary will be compiled
# only for the currently installed NVIDIA GPU. To support multiple NVIDIA GPU architectures,
# insert a list of architectures into CMAKE_CUDA_ARCHITECTURES, or remove
# CMAKE_CUDA_ARCHITECTURES completely to compile with support for a wide range of GPUs.
dpkg -s nvidia-cuda-dev &> /dev/null && CUDA1=true || CUDA1=false
dpkg -s nvidia-cuda-toolkit &> /dev/null && CUDA2=true || CUDA2=false
$CUDA1 && $CUDA2 && HAS_CUDA=true || HAS_CUDA=false
if [[ $HAS_CUDA = true ]]; then
    CMAKE+=" -DBUILD_WHISPERCPP_CUBLAS=ON -DCMAKE_CUDA_ARCHITECTURES=native"
    export NVCC_APPEND_FLAGS="-std=c++17 -Wno-deprecated-gpu-targets"
fi

TEST_BUILD=false
# Disable bergamot and RHVoice (shorter build time - for test only)
$TEST_BUILD && CMAKE+=" -DBUILD_BERGAMOT=OFF -DBUILD_RHVOICE=OFF -DBUILD_RHVOICE_MODULE=OFF"

cmake "$SOURCEDIR" $CMAKE

# Determine number of jobs in make: ~2 GB per job for C++ compilation
mem_jobs=$(free -k | awk '/^Mem:/{print int($2/(2*1024*1024))}')
cpu_jobs=$(nproc)
make_jobs=$(( mem_jobs < cpu_jobs ? mem_jobs : cpu_jobs ))
echo "Using ${make_jobs} jobs for building"

make -j${make_jobs}

mkdir -p "$DS_DEB"

make DESTDIR="$DS_DIR" install

cp -av "${LDIR}/debian/control" "$DS_DEB"
cp -av "${LDIR}/debian/postinst" "$DS_DEB"

cp -av "${LDIR}/debian/changelog" changelog.Debian
gzip --best -n changelog.Debian
mkdir -p "$DS_DOC"
mv changelog.Debian.gz "$DS_DOC"

cp -av "${LDIR}/debian/copyright" "$DS_DOC"

dpkg-deb --root-owner-group --build "$DS_DIR"

mv "${DS_DIR}.deb" "${LDIR}/"
