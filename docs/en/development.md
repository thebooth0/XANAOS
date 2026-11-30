# Development

[← Documentation](README.md) · [Français](../developpement.md)

## Repository layout

| Path | Contents |
|---|---|
| [`packages/`](../../packages/) | The `xanaos-*` Debian packages, each as its installed file tree plus a `DEBIAN/` directory |
| [`live/`](../../live/) | [live-build](https://salsa.debian.org/live-team/live-build) configuration of the ISO (`auto/config`, package lists, hooks, boot menus) |
| [`scripts/`](../../scripts/) | Package and ISO builds, checks, publishing |
| [`site/`](../../site/) | Static pages (`web/`), anonymous statistics server (`stats/`), deployment ([`DEPLOIEMENT.md`](../../site/DEPLOIEMENT.md)) |
| [`docs/`](..) | This documentation and its screenshots (`images/`, Git LFS) |
| [`VERSION`](../../VERSION) | System version (ISO, `/usr/share/xanaos/version`); each package has its own |

### Packages

| Package | Purpose |
|---|---|
| `xanaos-branding` | os-release (dpkg diversion), Plymouth, SDDM, dynamic wallpaper, GRUB name |
| `xanaos-desktop` | Plasma/KWin/KRunner defaults, Firefox ESR, first-login account setup, XANA; applications are *Recommends* |
| `xanaos-gaming` | `xanaos-mode`, `xanaos-games`, `xanaos-gaming-setup`, `xanaos-gpu-setup`, `xanaos-games-disk`, GameMode, Flathub, Flatpak updates |
| `xanaos-tuning` | zram, sysctl, udev, GRUB entries, `xanaos-diag`, `xanaos-audio-lowlatency` |
| `xanaos-infra` | Administration and virtualization tools, `xanaos-infra-setup` |
| `xanaos-installer` | Calamares and its XanaOS modules; Live only, removed from the installed system |
| `xanaos-archive-keyring` | XanaOS APT repository and its signing key |
| `xanaos-telemetry` | Anonymous statistics, off by default |

Each package file lives in `packages/<package>/` at the path where it will be
installed (for example `packages/xanaos-gaming/usr/bin/xanaos-mode`). The
`DEBIAN/` directory holds `control` (without `Version` or `Installed-Size`,
added at build time), `conffiles` and maintainer scripts. The package version
is the one of the first entry of its changelog,
`packages/<package>/usr/share/doc/<package>/changelog` (Debian format). The
“Automatically added by dh_…” sections of those scripts come from debhelper
and are kept as is.

## Building

Builds run on **Debian 13** (bare metal, VM or privileged container), amd64,
with a `sudo`-enabled account. Plan for 30 GiB of free space and a stable
Internet connection.

```bash
sudo apt install live-build debootstrap xorriso squashfs-tools \
    dosfstools mtools git git-lfs shellcheck gitleaks
git clone https://git.xanaos.org/The_booth/XanaOS.git
cd XanaOS
git lfs install && git lfs pull
make hooks
```

| Command | Effect |
|---|---|
| `make check` | Checks script syntax and package consistency |
| `make packages` | Builds the `.deb` files into `out/packages/` (no root needed) |
| `make iso` | Builds the packages, then the ISO into `out/` (asks for `sudo`) |
| `make iso-arm64` | Same for the 64-bit ARM ISO |
| `make clean` | Removes `build/` and `out/packages/` (ISOs are kept) |
| `make test` | Statistics server tests |
| `make hooks` | Installs the local personal-data check that runs before each `git push` |
| `make check-publication` | Checks the whole history (what `git.xanaos.org` and GitHub receive) |

The output is named like `out/XanaOS-0.2.0-dev2-20261128-2146-amd64.iso`,
next to its `.sha256` file.

### 64-bit ARM ISO (experimental)

The arm64 ISO boots with **UEFI only**: ARM virtual machines, UEFI servers and
boards, ARM laptops supported by the Debian kernel. On an x86 PC, the build
emulates the ARM CPU with qemu-user (plan for 1 to 3 hours):

```bash
sudo apt install qemu-user-static
make iso-arm64
```

Limits: see [Gaming](gaming.md#on-arm). Everything else (Plasma, game mode,
tuning, infrastructure, APT updates) is the same, since the `xanaos-*` packages
are architecture-independent.

### Testing a package without rebuilding the ISO

```bash
make packages
sudo apt install ./out/packages/xanaos-gaming_*_all.deb
```

## Testing in a virtual machine

```bash
sudo apt install virt-manager qemu-system-x86 ovmf
scripts/test-vm.sh out/XanaOS-…-amd64.iso   # Live, then installation (UEFI, Secure Boot, TPM 2.0)
scripts/test-vm.sh                          # boots the installed system
```

For an arm64 ISO the script creates an ARM “virt” machine (packages
`qemu-system-arm qemu-efi-aarch64`), emulated and therefore slow on an x86 PC.
Useful options: `--bios` (BIOS boot), `--no-sb` (UEFI without Secure Boot),
`--new` (blank disk). The full checklist is in [`TESTS.md`](../../TESTS.md)
(French).

## Publishing

### A package update

Packages are served by the Debian registry of `git.xanaos.org`, which keeps
every published version. As in Debian, **each package has its own
version**: fixing one application does not need a new XanaOS release.

1. For each changed package, add a version to its changelog:

   ```bash
   make bump PKG=xanaos-desktop MSG="Add Force Quit"
   ```

   The version goes from `0.2.0~dev2` to `0.2.0~dev2+1`, then `+2`…
   (`V=0.3.0` to choose one). A system only installs a higher version.
2. `make publish-dry-run`: builds, compares with the repository, uploads
   nothing.
3. `make publish`: checks, tests, then uploads **only** the packages whose
   version is new. A published package whose content changed without a new
   version is refused, with the `make bump` command to run.
4. Commit and push.

[`VERSION`](../../VERSION) is the system version: it only changes for a new
ISO (for example `0.2.0~dev3`). It is shipped by `xanaos-branding` in
`/usr/share/xanaos/version`, which must then be published again
(`make bump PKG=xanaos-branding …`).

Credentials come from Git’s credential store, or `GITEA_USER`/`GITEA_TOKEN`
(a token with `write:package`).

### An ISO

```bash
SITE_SERVEUR=root@xanaos-web make publish-iso ISO=out/XanaOS-….iso
```

The script uploads the ISO and its checksum, then adds the version at the top
of `site/web/releases.json`, to be committed afterwards.

## Contributing

- The main repository is `git.xanaos.org`; GitHub is a read-only mirror.
- Commit messages are written in English, short and scoped:
  `desktop: add XanaOS logo to new panels`.
- The server rejects any push containing personal files or data
  (`scripts/check-publication.py`); `make hooks` installs the same check
  locally.
- Media (`*.png`, `*.webp`, `*.mp4`…) go through Git LFS: install `git-lfs`
  before your first `git add`.
- Issues and discussions are welcome in English or French.
