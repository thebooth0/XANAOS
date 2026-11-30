# First steps

[← Documentation](README.md) · [Français](../premiers-pas.md)

![XanaOS desktop with the dynamic “XANA Supercomputer” wallpaper](../images/desktop.webp)

## First login

On the first Plasma login, XanaOS finishes setting up your account
(`xanaos-firstboot`). Each account answers separately:

1. the dynamic **XANA Supercomputer** wallpaper is applied: its panels show
   live CPU, memory, disk and network usage;
2. XanaOS offers to download the [XANA](#xana) voice assistant;
3. if an NVIDIA card is detected, the recommended driver is offered (see
   [Gaming](gaming.md#graphics-driver));
4. the gaming layer is offered (Steam, ProtonPlus, MangoHud, Gamescope);
5. a single question asks about anonymous statistics: with no answer they stay
   off (see [Privacy](privacy.md)).

![First login: XANA offer](../images/first-login.webp)

![Single question about anonymous statistics](../images/telemetry.webp)

Declining causes no error; everything can be done later with the commands
below.

## Two desktops: Work and Gaming

XanaOS creates two **Plasma activities**: “Work” (*Travail*) and “Gaming”
(*Jeu*). Each has its own windows and widgets. **Game mode** switches between
them:

| In game mode | Back in Work mode |
|---|---|
| “performance” power profile | previous power profile |
| chosen applications paused (none by default) | applications resumed |
| “Gaming” activity | “Work” activity |

Game mode turns on by itself when GameMode starts a game, and off when the game
closes. You can also drive it:

```bash
xanaos-mode game      # enter game mode
xanaos-mode work      # back to the Work desktop
xanaos-mode toggle    # either one (“Game mode” button)
xanaos-mode status    # current mode and paused applications
```

![XanaOS Games: gaming software and game mode settings](../images/games.webp)

Applications to pause are chosen in **XanaOS Games** (`xanaos-games`) or in
`~/.config/xanaos/mode-jeu.conf`. A paused application uses no CPU, but does
nothing at all: a Discord call drops, a download stops.

## XANA

XANA is a local, free-software voice assistant. Three choices are offered:

- **Don’t install**: nothing is downloaded;
- **Keep only**: the repository is copied to `Documents/XANA`, without the
  models;
- **Install and launch**: full installation (several gigabytes), then launch.

To change your mind: `xanaos-xana-setup`, or **Installer ou lancer XANA** in
the applications menu.

## Where are my files

| Contents | Location |
|---|---|
| Installed guide | `Documents/Guide XanaOS.md` |
| XANA | `Documents/XANA/` |
| Downloaded AppImages | `Documents/Appimages/` |
| Wallpapers | `Pictures/`, `Videos/Live_Wallpaper/` |
| Game mode settings | `~/.config/xanaos/mode-jeu.conf` |

Folder names follow your language (XDG user directories). To reapply the
XanaOS settings to your account (without reinstalling):

```bash
xanaos-user-setup --force
```

## Useful commands

| Command | Use |
|---|---|
| `xanaos-games` | Gaming layer and game mode GUI |
| `xanaos-force-quit` | Force a frozen application to close (Ctrl+Alt+Esc: click the window) |
| `xanaos-mode game` / `work` / `toggle` | Game mode |
| `sudo xanaos-gaming-setup list` | Available and installed gaming software |
| `xanaos-gpu-setup --detect` | Graphics card and recommended driver |
| `xanaos-diag` | Effective state of the XanaOS tuning |
| `xanaos-audio-lowlatency on` / `off` / `status` | Low-latency audio |
| `xanaos-xana-setup` | Install or launch XANA |
| `xanaos-telemetry status` | Anonymous statistics status |
| `sudo xanaos-infra-setup` | Docker CE, OpenTofu, kubectl (official repositories) |

The former French command names (`xanaos-jeux`, `xanaos-mode jeu`…) still work.
