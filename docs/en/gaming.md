# Gaming on XanaOS

[← Documentation](README.md) · [Français](../jeux.md)

The gaming layer is **optional and isolated**: launchers are Flatpaks (from
Flathub), installed only when you ask. Installing a game does not modify the
Debian system.

## Installing gaming software

The easiest way: open **XanaOS Games** (`xanaos-games`) and tick what you want.
From a terminal:

```bash
sudo xanaos-gaming-setup list                       # catalogue and state
sudo xanaos-gaming-setup plan steam heroic          # what would be done, without doing it
sudo xanaos-gaming-setup install steam heroic       # shows the plan, asks, installs
```

Available software: `steam`, `heroic`, `lutris`, `protonplus`,
`protontricks`, `bottles`, `discord`, `sober`, `polymc`, `prism`, `retroarch`,
`obs`.

For Steam, Heroic and Lutris, XanaOS also adds **ProtonPlus** and the
**MangoHud** and **Gamescope** Vulkan layers matching their runtime.

## Proton-CachyOS and GE-Proton

1. Open **ProtonPlus**, pick the launcher (Steam, Heroic or Lutris) and install
   **Proton-CachyOS** or **GE-Proton**.
2. Restart the launcher.
3. In Steam: *game Properties → Compatibility*, tick “Force the use…” and pick
   the installed version.

To enable GameMode (and therefore game mode) and the MangoHud overlay for a
Steam game, add to its launch options:

```text
gamemoderun mangohud %command%
```

## Graphics driver

- **AMD and Intel**: the free Mesa driver is already installed. For a newer
  version (Debian backports): `sudo xanaos-gpu-setup --mesa-backports`; to go
  back: `sudo xanaos-gpu-setup --mesa-stable`.
- **NVIDIA**: XanaOS picks the driver from the card’s generation.

```bash
xanaos-gpu-setup --detect         # what is detected, without changing anything
sudo xanaos-gpu-setup --install   # installs the recommended driver
```

| NVIDIA card | Driver installed |
|---|---|
| Turing and newer (GTX 16xx, RTX) | `nvidia-open`, official NVIDIA repository |
| Maxwell, Pascal, Volta (GTX 9xx, 10xx) | Debian `nvidia-driver` 550 |
| Kepler and older | no maintained driver: the free `nouveau` driver is kept |

Reboot after installing the driver. With Secure Boot, a signing key (MOK) may
have to be enrolled on the next boot.

## A disk dedicated to games

`xanaos-games-disk` prepares a whole disk (or partition) and mounts it on
`/games`, accessible to the Flatpak launchers:

```bash
lsblk                                   # find the right disk
sudo xanaos-games-disk /dev/sdX         # LUKS2 + ext4, unlocked automatically at boot
sudo xanaos-games-disk /dev/sdX --plain # ext4 without encryption
```

> **All data on the chosen disk is erased.**

Automatic unlocking is only offered when the system disk is itself encrypted.
TRIM is enabled (`discard` in `/etc/crypttab`, weekly `fstrim`).

## On ARM

Steam, Heroic, Lutris, Bottles, Discord, Sober and OBS are only published for
x86_64 on Flathub: they are not offered on the arm64 ISO, and there is no
desktop NVIDIA driver. ProtonPlus, Protontricks, PolyMC, Prism and RetroArch
remain available.
