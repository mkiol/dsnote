
%global debug_package %{nil}
%global source_date_epoch_from_changelog  %{nil}
%global __brp_check_rpaths %{nil}

# provided NAME through environment or default "dsnote"
Name:           %{?NAME}%{!?NAME:dsnote}
# provided VERSION through environment or default "the current date"
Version:        %{?VERSION}%{!?VERSION:%(date +%%Y%%m%%d)}
Release:        1%{?dist}
Summary:        Speech Note: Take, read and translate notes in multiple languages

License:        MPL-2.0
URL:            https://github.com/mkiol/dsnote
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  autoconf
BuildRequires:  automake
BuildRequires:  bison
BuildRequires:  boost-devel
BuildRequires:  cmake
BuildRequires:  git
BuildRequires:  kf6-kdbusaddons-devel
BuildRequires:  libarchive-devel
BuildRequires:  libxdo-devel
BuildRequires:  libXinerama-devel
BuildRequires:  libxkbcommon-x11-devel
BuildRequires:  libXtst-devel
BuildRequires:  libtool
BuildRequires:  wayland-devel
BuildRequires:  meson
BuildRequires:  openblas-devel
BuildRequires:  patchelf
BuildRequires:  pybind11-devel
BuildRequires:  python3-devel
BuildRequires:  python3-pybind11
BuildRequires:  qt6-linguist
BuildRequires:  qt6-qtbase-private-devel
BuildRequires:  qt6-qtmultimedia-devel
BuildRequires:  qt6-qtquickcontrols2-devel
BuildRequires:  qt6-qttools-devel
BuildRequires:  rubberband-devel
BuildRequires:  taglib-devel
BuildRequires:  vulkan-headers
BuildRequires:  glslc
BuildRequires:  xz-devel
Requires:       python3
Requires:       qqc2-breeze-style
Requires:       kf6-qqc2-desktop-style
Requires:       vulkan-loader
Recommends:     ydotool

%description
Speech Note let you take, read and translate notes in multiple languages.
It uses Speech to Text, Text to Speech and Machine Translation to do so.
Text and voice processing take place entirely offline, locally on your computer,
without using a network connection. Your privacy is always respected.
No data is sent to the Internet.


%prep
%autosetup

%build
%cmake \
    -G "Unix Makefiles" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_IMPLICIT_INCLUDE_DIRECTORIES=/usr/include \
    -DWITH_DESKTOP=ON \
    -DBUILD_VOSK=OFF \
    -DDOWNLOAD_VOSK=ON \
    -DBUILD_LIBARCHIVE=OFF \
    -DBUILD_OPENBLAS=OFF \
    -DBUILD_RUBBERBAND=OFF \
    -DBUILD_TAGLIB=OFF \
    -DBUILD_XDO=OFF \
    -DBUILD_WHISPERCPP_VULKAN=ON \
    -DBUILD_PCRE2=OFF \
    -DBUILD_PYBIND11=OFF \
    -DBUILD_XZ=OFF \
    -DWITH_X11_FEATURES=OFF
%cmake_build

%install
rm -rf $RPM_BUILD_ROOT
%cmake_install

%files
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.*
%{_datadir}/metainfo/%{name}.metainfo.xml
%{_datadir}/dbus-1/services/*.service
