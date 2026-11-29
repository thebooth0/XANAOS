# XanaOS

*English · [Français](README.fr.md)*

XanaOS is an experimental, community Linux distribution based on
**Debian 13 “trixie”** and KDE Plasma. It pairs Debian’s stability with
latency and performance tuning inspired by CachyOS, and splits daily use into
two desktops: a **Work** desktop and a **Gaming** desktop.

> Since version 0.2, XanaOS is no longer based on CachyOS/Arch Linux. The
> former 0.1 release (archiso, Limine) remains available in the Git history
> (commit `c6316f2` and earlier).

Website: <https://xanaos.org> · Main repository: <https://git.xanaos.org/The_booth/XanaOS>
(mirrored to [GitHub](https://github.com/thebooth0/XANAOS)).

## Features

- KDE Plasma (Wayland) Live session, installation with Calamares;
- LUKS2 encryption with TRIM, ext4 by default or Btrfs, GRUB with Secure Boot
  (signed Debian shim);
- **two Plasma activities**, “Work” and “Gaming”, and a **game mode**
  (`xanaos-mode`): “performance” power profile, optional pausing of chosen
  applications, automatic switch when GameMode starts a game;
- isolated, optional gaming layer: Steam, Heroic, Lutris, ProtonPlus
  (Proton-CachyOS, GE-Proton), MangoHud, Gamescope via Flatpak, NVIDIA driver
  matched to the GPU, dedicated `/games` disk;
- documented, reversible low-level tuning (zstd zram, write-back limits,
  I/O scheduler, `preempt=full`, `vm.max_map_count`, low-latency audio) — see
  [`TUNING.md`](packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md) (French);
- XanaOS identity: os-release, “Code Lyoko LUKS” Plymouth theme,
  KDE-Story-Blue SDDM theme, “XANA Supercomputer” dynamic wallpaper
  (KSystemStats), Live boot menus;
- Firefox ESR with bundled extensions and sponsored content disabled;
- optional download of the [XANA](https://git.joycraft.fr/The_booth/XANA)
  voice assistant on first login;
- optional infrastructure tools (Podman, Ansible, libvirt/QEMU, virt-manager;
  Docker CE, OpenTofu and kubectl on demand);
- signed APT repository: installed systems receive `xanaos-*` updates through
  Discover or `apt upgrade`;
- anonymous statistics, **off until an administrator explicitly allows them**.

The system and its documentation are in French first; the website is
available in six languages.

## Repository layout

| Path | Contents |
|---|---|
| [`packages/`](packages/) | The `xanaos-*` Debian packages, each as its installed file tree plus a `DEBIAN/` directory |
| [`live/`](live/) | [live-build](https://salsa.debian.org/live-team/live-build) configuration of the ISO (`auto/config`, package lists, hooks, boot menus) |
| [`scripts/`](scripts/) | Package and ISO builds, checks, publishing |
| [`site/`](site/) | Anonymous statistics server (`stats/`), static pages (`web/`), LXC deployment ([`site/DEPLOIEMENT.md`](site/DEPLOIEMENT.md)) |
| [`VERSION`](VERSION) | Package and ISO version |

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
| `xanaos-telemetry` | Anonymous statistics, opt-in only |

Each package file lives in `packages/<package>/` at the path where it will be
installed (for example `packages/xanaos-gaming/usr/bin/xanaos-mode`). The
`DEBIAN/` directory holds `control` (without `Version` or `Installed-Size`,
added at build time), `conffiles` and maintainer scripts. The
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
| `make iso-arm64` | Same for the 64-bit ARM ISO (see below) |
| `make clean` | Removes `build/` and `out/packages/` (ISOs are kept) |
| `make test` | Statistics server tests |
| `make hooks` | Installs the local personal-data check that runs before each `git push` |
| `make check-publication` | Checks the whole history (what `git.xanaos.org` and GitHub receive) |

The output is named like `out/XanaOS-0.2.0-dev2-20261128-2146-amd64.iso`,
next to its `.sha256` file.

### 64-bit ARM ISO (experimental)

The arm64 ISO boots with **UEFI only** (no BIOS): ARM virtual machines, UEFI
servers and boards, ARM laptops supported by the Debian kernel. Raspberry Pi
boards do not boot an ISO without added UEFI firmware.

On an x86 PC, the build emulates the ARM CPU with qemu-user (plan for 1 to
3 hours):

```bash
sudo apt install qemu-user-static
make iso-arm64
```

Limits on ARM: Steam, Heroic, Lutris, Bottles, Discord, Sober and OBS are
x86_64-only on Flathub and are not offered; no desktop NVIDIA driver (Mesa
only); no x86 AppImages in `xanaos-online-setup`. Everything else (Plasma,
game mode, tuning, infrastructure, APT updates) is the same, since the
`xanaos-*` packages are architecture-independent.

### Testing a package without rebuilding the ISO

```bash
make packages
sudo apt install ./out/packages/xanaos-gaming_*_all.deb
```

## Publishing an update

Packages are served by the Debian registry of `git.xanaos.org`; installed
systems receive them through Discover or `sudo apt upgrade`.

1. Bump [`VERSION`](VERSION) (for example `0.2.0~dev2` → `0.2.0~dev3`): a
   system only installs a higher version, and the registry refuses to replace
   a published one.
2. `make publish-dry-run`: builds and checks without uploading anything.
3. `make publish`: checks, tests, then uploads every package.
4. Commit and push.

Credentials come from Git’s credential store, or `GITEA_USER`/`GITEA_TOKEN`
(a token with `write:package`). Systems installed from the 0.2.0~dev1 ISO must
add the repository once: see <https://xanaos.org/mises-a-jour.php>.

## Testing in a virtual machine

```bash
sudo apt install virt-manager qemu-system-x86 ovmf
```

Create a VM with at least 4 CPUs, 8 GiB of memory and a 50 GiB disk. Test BIOS
and UEFI boot separately. Remove the ISO before rebooting into the installed
system.

`scripts/test-vm.sh` starts a test VM directly (UEFI + Secure Boot, TPM 2.0).
For an arm64 ISO it creates an ARM “virt” machine (packages
`qemu-system-arm qemu-efi-aarch64`); on an x86 PC it is emulated, hence slow:

```bash
scripts/test-vm.sh out/XanaOS-…-arm64.iso      # Live, then installation
scripts/test-vm.sh --arm64                     # boots the installed system
```

## After installation

On the first Plasma login, each account is set up (`xanaos-firstboot`): XANA
wallpaper, optional XANA assistant, recommended NVIDIA driver and gaming
layer, then a single question about anonymous statistics (no answer means
they stay off). The user guide is installed in `/usr/share/doc/xanaos/README.md`
and linked as `Documents/Guide XanaOS.md`.

| Command | Use |
|---|---|
| `xanaos-mode game` / `work` / `toggle` | Game mode, back to the Work desktop, toggle |
| `xanaos-games` | Gaming layer GUI |
| `sudo xanaos-gaming-setup list` | Available and installed gaming software |
| `sudo xanaos-gpu-setup` | Recommended graphics driver |
| `xanaos-diag` | Effective state of the XanaOS tuning |
| `xanaos-xana-setup` | Download, install or launch XANA |
| `xanaos-telemetry status` / `preview` | Statistics status, exact data that would be sent |
| `sudo xanaos-telemetry enable` / `disable` | Allow sending / stop and erase the data already sent |

## Project status

XanaOS is in development (0.2.0~dev2). Always try the image in a virtual
machine before using it on real hardware.

## Contributing

- The main repository is `git.xanaos.org`; GitHub is a read-only mirror.
- Commit messages are written in English, short and scoped:
  `desktop: add XanaOS logo to new panels`.
- The server rejects any push containing personal files or data
  (`scripts/check-publication.py`); run `make hooks` to get the same check
  locally.
- French is welcome in issues and discussions.

## License

XanaOS is distributed under the AGPL-3.0-or-later license (see
[`COPYING`](COPYING)). Third-party components keep their own licenses: see
[`THIRD_PARTY_CREDITS.md`](THIRD_PARTY_CREDITS.md).

Fan project inspired by Code Lyoko, not affiliated with the rights holders of
the series.
