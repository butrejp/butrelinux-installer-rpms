Name:           fisherman
Version:        0.2.0
Release:        1%{?dist}
Summary:        Bootc installation backend
License:        GPL-3.0-only
URL:            https://github.com/tuna-os/fisherman

Source0:        installer-src.tar.gz

BuildRequires:  golang >= 1.22

Requires:       podman
Requires:       skopeo
Requires:       util-linux
Requires:       dosfstools
Requires:       e2fsprogs
Requires:       xfsprogs
Requires:       cryptsetup

%description
Fisherman is the command-line installation backend used by
the TunaOS graphical installers. It prepares disks, creates
filesystems, configures encryption, and installs bootc images.

This package provides the CLI backend only. It does not
install the optional fisherman daemon or systemd units.

%prep
%setup -q -n installer

%build
pushd fisherman/fisherman

go build \
    -trimpath \
    -buildvcs=false \
    -ldflags="-s -w -X main.version=%{version}" \
    -o %{_builddir}/fisherman \
    ./cmd/fisherman

popd

%install
install -Dpm0755 %{_builddir}/fisherman \
    %{buildroot}%{_prefix}/local/bin/fisherman

install -d %{buildroot}%{_datadir}/fisherman/data
install -pm0644 fisherman/data/images.json \
    %{buildroot}%{_datadir}/fisherman/data/images.json

install -d %{buildroot}%{_datadir}/fisherman/data/images
cp -a fisherman/data/images/. \
    %{buildroot}%{_datadir}/fisherman/data/images/

%check
%{buildroot}%{_prefix}/local/bin/fisherman version

%files
%license fisherman/LICENSE
%doc fisherman/README.md
%{_prefix}/local/bin/fisherman
%{_datadir}/fisherman/data/images.json
%{_datadir}/fisherman/data/images/

%changelog
* Thu Dec 04 2026 ButreLinux Maintainers
- Initial ButreLinux RPM packaging
