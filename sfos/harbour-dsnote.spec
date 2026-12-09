Name:       harbour-dsnote

# >> macros
%define __provides_exclude_from ^%{_datadir}/.*$
%define __requires_exclude ^libstt.*|libkenlm.*|libtensorflowlite.*|libtflitedelegates.*|libopenblas.*|libwhisper*|libggml*|libparakeet*|libbergamota*|libvosk.*|libonnxruntime.*|libRHVoice*|libaprilasr.*|libgomp.*$
%define _unpackaged_files_terminate_build 0

%if "%{getenv:SFOS_HARBOUR}" != "" && "%{getenv:SFOS_HARBOUR}" != "0"
%global sfos_harbour %{getenv:SFOS_HARBOUR}
%endif
# << macros

Summary:        Speech Note
Version:        4.9.1
Release:        1
Group:          Qt/Qt
License:        LICENSE
URL:            https://github.com/mkiol/dsnote
Source0:        %{name}-%{version}.tar.bz2
Requires:       sailfishsilica-qt5 >= 0.10.9
Requires:       python3-gobject
BuildRequires:  pkgconfig(sailfishapp) >= 1.0.2
BuildRequires:  pkgconfig(Qt5Core)
BuildRequires:  pkgconfig(Qt5Qml)
BuildRequires:  pkgconfig(Qt5Quick)
BuildRequires:  pkgconfig(zlib)
BuildRequires:  pkgconfig(libpulse)
BuildRequires:  pkgconfig(libxml-2.0)
BuildRequires:  desktop-file-utils
BuildRequires:  curl
BuildRequires:  cmake
BuildRequires:  autoconf
BuildRequires:  automake
BuildRequires:  libtool
BuildRequires:  m4
BuildRequires:  patch
BuildRequires:  python3-pip
BuildRequires:  python3-devel
BuildRequires:  git
BuildRequires:  boost-devel
BuildRequires:  meson
BuildRequires:  patchelf
BuildRequires:  libgomp

%description
Speech Note let you take, read and translate notes in multiple languages.
It uses Speech to Text, Text to Speech and Machine Translation to do so.
Text and voice processing take place entirely offline, locally on your computer,
without using a network connection. Your privacy is always respected.
No data is sent to the Internet.

%prep
%setup -q -n %{name}-%{version}

# >> setup
# << setup

%build
# >> build pre
%{?sfos_harbour:echo Building for Harbour}
# << build pre
%cmake .
make %{?_smp_mflags}

# >> build post
# << build post

%install
rm -rf %{buildroot}
# >> install pre
# << install pre
%make_install

desktop-file-install --delete-original \
  --dir %{buildroot}%{_datadir}/applications \
   %{buildroot}%{_datadir}/applications/*.desktop

%{!?sfos_harbour:%post}
%{!?sfos_harbour:systemctl-user stop %{name}.service >/dev/null 2>&1 || :}
%{!?sfos_harbour:systemctl-user daemon-reload >/dev/null 2>&1 || :}

%{!?sfos_harbour:%preun}
%{!?sfos_harbour:systemctl-user stop %{name}.service >/dev/null 2>&1 || :}
%{!?sfos_harbour:systemctl-user daemon-reload >/dev/null 2>&1 || :}

%files
%defattr(-,root,root,-)
%{_bindir}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
%{!?sfos_harbour:%{_datadir}/dbus-1/services/org.mkiol.Speech.service}
%{!?sfos_harbour:%{_datadir}/dbus-1/services/org.mkiol.dsnote.service}
%{!?sfos_harbour:%{_userunitdir}/%{name}.service}
%{!?sfos_harbour:/etc/sailjail/permissions/*.permission}
# >> files
# << files
