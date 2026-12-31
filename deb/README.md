### Build dependencies on Ubuntu

```bash
# Then install all build dependencies
sudo apt install \
    appstream autoconf build-essential \
    cmake extra-cmake-modules \
    git libboost-all-dev libpulse-dev libwayland-dev libxinerama-dev \
    libxkbcommon-x11-dev libxtst-dev linguist-qt6 ninja-build \
    ocl-icd-opencl-dev patchelf libtool libtool-bin automake \
    python3-dev qt6-base-dev qt6-declarative-dev qt6-multimedia-dev \
    qt6-tools-dev qml6-module-qtquick qml6-module-qtquick-window \
    qml6-module-qtquick-controls qml6-module-qtquick-dialogs \
    qml6-module-qtquick-layouts qml6-module-qtqml-workerscript \
    qml6-module-qtquick-templates qt6-l10n-tools qt6-base-dev-tools \
    libnoise-dev librubberband-dev libtag-dev meson \
    zlib1g-dev libarchive-dev liblzma-dev libpcre2-dev libshaderc-dev \
    glslc libxkbcommon-dev libxkbcommon-x11-dev
```

**Note:** The makedeb.sh script now builds most dependencies statically (libfmt, libopenblas, etc.) to ensure compatibility across different Ubuntu versions.

For NVIDIA CUDA:

```bash
sudo apt install nvidia-cuda-dev nvidia-cuda-toolkit nvidia-cudnn
```

For AMD, there is now built-in support for Vulkan that should work out of the box with all GPUs.

Finally, run:

```bash
./makedeb.sh
```

Then install the .deb file created in the deb directory:

```bash
sudo dpkg -i dsnote_*_amd64.deb
sudo apt-get install -f  # Install any missing dependencies
```

PS: Support for CUDA acceleration is experimental and may break. The build is tested on Ubuntu 26.04 only, but may work with older versions (if it does not work, try removing the CUDA packages, if you added them, and build again). But the generated .deb probably will not install due to the required dependencies, you can try running the program with:

```bash
cd dsnote-'version'/build   # replace 'version' with the actual version number
LD_LIBRARY_PATH=./external/lib ./dsnote 
```
