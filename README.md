# ButreLinux Installer RPMs

Native RPM packaging for the TunaOS KDE installer frontend and
Fisherman backend, targeting CentOS Stream 10 x86_64.

## Packages

| Package | Contents |
|---|---|
| fisherman | Native Fisherman CLI backend and image catalog |
| tuna-installer-kde | KDE Plasma installer frontend, desktop entry, icon, metainfo and translations |

The Fisherman daemon is intentionally not packaged in this initial version.
No systemd units or Polkit rules are installed.

## Upstream sources

The source revisions are pinned in `sources/upstream.env`.

- Installer: https://github.com/tuna-os/installer
- Fisherman: https://github.com/tuna-os/fisherman

Fisherman is built from the revision pinned by the installer's Git submodule.
Do not independently update that submodule when changing the installer pin.

## Build environment

Target:
- CentOS Stream 10
- x86_64
- EPEL 10 enabled

Install the build tools and dependencies:

```bash
sudo dnf install -y \
    git tar gzip rpm-build \
    golang cmake ninja-build gcc-c++ \
    qt6-qtbase-devel \
    qt6-qtdeclarative-devel \
    qt6-qttools-devel \
    createrepo_c
```

Enable EPEL 10 and its required repositories before installing the KDE
Frameworks packages used by the frontend.

## Build

Fetch the pinned sources:

```bash
./scripts/fetch-sources.sh
```

Build both RPMs:

```bash
./scripts/build-rpms.sh
```

Build output:

```text
_rpmbuild/RPMS/x86_64/
_rpmbuild/SRPMS/
```

Generate the local DNF repository:

```bash
./scripts/make-repo.sh
```

Repository output:

```text
repo/el10/x86_64/
```

## Testing

Before publishing, test on a clean CentOS Stream 10 x86_64 environment
with EPEL enabled.

At minimum:
- Install both RPMs with DNF.
- Verify `fisherman version`.
- Verify `fisherman images`.
- Launch `tuna-installer-kde` in a Plasma session.
- Verify the frontend can run `fisherman probe --json`.
- Exercise a non-destructive validation flow.
- Confirm the package dependency closure is satisfied.

Do not test disk installation against a machine containing data that
must be preserved.

## Repository publishing

The `repo/` directory is intended to be published as a static DNF
repository, initially through GitHub Pages.

The initial repository-generation script does not sign packages or
metadata. Production publishing must add RPM signing and repository
metadata signing, publish the public key, and enable DNF signature
verification.

## Scope boundaries

- No Flatpak packaging.
- No fisherman daemon.
- No systemd service or socket units.
- No downstream source patches in the initial build.
- No offline OCI image cache.
- No automatic writes to the ButreLinux ISO repository.
