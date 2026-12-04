Name:           tuna-installer-kde
Version:        0.1.0
Release:        1%{?dist}
Summary:        KDE graphical installer for bootc systems
License:        GPL-3.0-only
URL:            https://github.com/tuna-os/installer

Source0:        installer-src.tar.gz

BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  gcc-c++
BuildRequires:  qt6-qtbase-devel
BuildRequires:  qt6-qtdeclarative-devel
BuildRequires:  qt6-qttools-devel

Requires:       fisherman
Requires:       qt6-qtbase
Requires:       qt6-qtdeclarative
Requires:       kf6-kirigami
Requires:       kf6-kirigami-addons
Requires:       kf6-qqc2-desktop-style
Requires:       breeze-icon-theme

%description
The KDE Plasma graphical installer frontend for bootc-based
systems. Uses the fisherman CLI backend to perform installation.

%prep
%setup -q -n installer

%build
cmake \
    -S frontends/kde \
    -B build-kde \
    -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DTUNA_SHARED_DIR="%{_builddir}/installer/shared" \
    -DBUILD_TESTING=OFF \
    -DBUILD_CAPTURE=OFF \
    -DBUILD_E2E=OFF \
    -DTUNA_TRANSLATIONS=ON

cmake --build build-kde --parallel %{?_smp_build_ncpus}

%install
DESTDIR=%{buildroot} cmake --install build-kde

%files
%license LICENSE.txt
%{_bindir}/tuna-installer-kde
%{_datadir}/applications/org.tunaos.InstallerKde.desktop
%{_datadir}/metainfo/org.tunaos.InstallerKde.metainfo.xml
%{_datadir}/icons/hicolor/scalable/apps/org.tunaos.InstallerKde.svg
%{_datadir}/tuna-installer-kde/translations/*.qm

%changelog
* Thu Dec 04 2026 ButreLinux Maintainers
- Initial ButreLinux RPM packaging
