# Réglages bas niveau de XanaOS (`xanaos-tuning`)

Chaque réglage est dans son propre fichier, commenté, et peut être retiré
indépendamment. Rien ici n'affaiblit la sécurité par défaut : aucune
atténuation (`mitigations=`) n'est désactivée, aucun module de sécurité n'est
retiré. `xanaos-diag` affiche l'état effectif de chaque réglage.

| Réglage | Fichier | Défaut Debian 13 | XanaOS |
|---|---|---|---|
| Swap compressé | `/etc/systemd/zram-generator.conf` | min(RAM/2, 4 Gio), lz4 | min(RAM/2, 16 Gio), zstd |
| Agressivité du swap | `/etc/sysctl.d/60-xanaos-zram.conf` | `vm.swappiness=60`, `vm.page-cluster=3` | 180, 0 |
| Écriture différée | `/etc/sysctl.d/61-xanaos-writeback.conf` | 10 % / 20 % | 5 % / 10 % |
| Zones mmap | `/etc/sysctl.d/62-xanaos-gaming.conf` | 65530 | 2147483642 |
| Ordonnanceur d'E/S | `/etc/udev/rules.d/60-xanaos-ioscheduler.rules` | none (NVMe), mq-deadline (SATA) | idem, figé ; bfq pour HDD |
| Préemption | `/etc/default/grub.d/61-xanaos-preempt.cfg` | voluntary (6.12) | `preempt=full` |
| Entrée GRUB | `/etc/default/grub.d/60-xanaos-boot.cfg`, `/etc/grub.d/09_xanaos_debian` | noyau le plus récent | noyau Debian stable + entrée de secours |
| Profil d'énergie | power-profiles-daemon + `/etc/gamemode.ini` | — | « performance » pendant un jeu |
| Audio | `xanaos-audio-lowlatency on` | quantum 1024 | 256 (facultatif) |
| TRIM | `fstrim.timer`, `discard` dans `/etc/crypttab` | timer actif | idem + discard LUKS |

## Mesurer avant / après

Toujours comparer **avec et sans** le réglage, sur la même charge.

```bash
# Latence d'ordonnancement (rt-tests), pendant une charge CPU + E/S
sudo stress-ng --cpu "$(nproc)" --io 4 --timeout 6m &
sudo cyclictest -m -S -p90 -i200 -D 5m -q     # comparer la colonne « Max »

# Gel disque : pression E/S pendant une grosse copie
watch -n1 cat /proc/pressure/io
grep -E 'Dirty|Writeback' /proc/meminfo

# Latence disque sous écriture massive (fio)
fio --name=lat --filename=/var/tmp/fio.test --size=8G --rw=randrw \
    --rwmixread=70 --bs=4k --iodepth=16 --direct=1 --runtime=120 \
    --time_based --ioengine=io_uring --group_reporting

# zram
zramctl ; swapon --show ; vmstat 1

# Jeux : temps de trame (MangoHud) — activer l'enregistrement avec Maj+F2
MANGOHUD_CONFIG=log_duration=120,output_folder=$HOME mangohud %command%
```

## Détails et justification

### zram (`systemd-zram-generator`)

Le swap compressé en RAM évite d'écrire sur le SSD et coûte quelques
microsecondes par page. zstd offre un meilleur taux de compression que lz4
(défaut du noyau Debian) pour un coût CPU modeste sur un Ryzen 3800X. Avec
48 Gio, 16 Gio de zram occupent au plus ~5 Gio de RAM réelle une fois pleins.
Pas de swap disque par défaut : **l'hibernation n'est pas prise en charge**.

`vm.swappiness=180` suit la règle de la documentation du noyau pour un swap
en mémoire (`x + r·x = 200`, `r` ≈ 10 entre zram et SSD). `vm.page-cluster=0`
supprime la lecture anticipée, inutile sans temps de recherche.

Non retenus : `vm.watermark_boost_factor=0` et `vm.watermark_scale_factor=125`
(souvent copiés depuis Pop!_OS) — aucun gain démontrable sur 48 Gio de RAM,
effet de bord sur la fragmentation (pages énormes).

Retour arrière : supprimer les fichiers, `sudo sysctl --system`, redémarrer.

### Écriture différée (`vm.dirty_*`)

Voir les commentaires de `61-xanaos-writeback.conf`. Les gels observés sous
CachyOS venaient de limites trop basses (256 Mio) combinées à Btrfs CoW, des
qgroups et LUKS sans TRIM sur un BX500 sans DRAM. Les défauts Debian (20 %)
sont à l'inverse trop hauts sur 48 Gio. 5 %/10 % est un compromis ; si
`/proc/pressure/io` (« full ») dépasse régulièrement 5 % lors de copies,
essayer `vm.dirty_bytes=1073741824` et `vm.dirty_background_bytes=268435456`.

### `vm.max_map_count`

Valeur de SteamOS, Fedora 39+ et Arch. Aucun impact de sécurité : la limite ne
fait que borner le nombre de zones par processus, la mémoire restant comptée.

### Ordonnanceur d'E/S

`none` pour NVMe (le matériel ordonnance), `mq-deadline` pour SSD SATA (borne
la latence des lectures pendant les écritures massives), `bfq` pour disques
rotatifs. Pour NVMe et SATA, ce sont les défauts du noyau Debian : la règle
les fige pour qu'un noyau alternatif (CachyOS) ne les change pas.

### `preempt=full`

Le noyau Debian 6.12 est en `PREEMPT_DYNAMIC`, mode « voluntary » par défaut.
`full` réduit la latence maximale d'ordonnancement (entrées, audio, rendu) au
prix d'un débit brut légèrement inférieur. À valider avec `cyclictest` sur la
machine de référence (le gain attendu porte sur la colonne « Max », pas sur
les FPS moyens). Vérification : `journalctl -k -b | grep 'Dynamic Preempt'`.
Retour arrière : `sudo rm /etc/default/grub.d/61-xanaos-preempt.cfg &&
sudo update-grub`.

### Pilote de fréquence CPU

Le noyau Debian est compilé avec `X86_AMD_PSTATE_DEFAULT_MODE=3` (mode
actif, EPP) : **aucun paramètre n'est ajouté**. Sur Zen 2 (Ryzen 3800X),
amd-pstate n'est utilisé que si le BIOS expose CPPC (« CPPC » ou « CPPC
Preferred Cores » sur *Enabled*). Sinon le noyau reste sur `acpi-cpufreq`.
`xanaos-diag` affiche le pilote actif. Pour forcer l'essai :

```bash
echo 'GRUB_CMDLINE_LINUX_DEFAULT="${GRUB_CMDLINE_LINUX_DEFAULT} amd_pstate=active"' \
  | sudo tee /etc/default/grub.d/62-amd-pstate.cfg && sudo update-grub
```

Retour arrière : supprimer ce fichier et `sudo update-grub`.

power-profiles-daemon gère l'EPP (amd-pstate) ou `platform_profile`.
GameMode (`/etc/gamemode.ini`) passe le gouverneur en « performance » puis
appelle `/usr/libexec/xanaos/gamemode-power`, qui bascule ppd en
« performance » et restaure le profil précédent à la fin du jeu (ordre
vérifié dans les sources de GameMode 1.8.2 : gouverneur, puis scripts).

### PipeWire faible latence

Facultatif et par compte : `xanaos-audio-lowlatency on|off`. Quantum 256
(5,3 ms à 48 kHz) au lieu de 1024, et latence par défaut des clients
PulseAudio à 256/48000. À activer si l'on constate un retard audio en jeu ;
`pw-top` montre le quantum effectif et les erreurs (xruns).

### Non retenus

- `mitigations=off` : gain de quelques pour cent sur certaines charges, perte
  des protections Spectre/Meltdown. Hors périmètre.
- `transparent_hugepage=never` / `madvise` : pas de problème mesuré avec le
  défaut Debian (`always`).
- `split_lock_detect=off` : GameMode désactive déjà l'atténuation des split
  locks pendant le jeu (`disable_splitlock=1`, défaut).
- Changement d'ordonnanceur CPU : sched-ext n'est pas disponible dans le
  noyau Debian 6.12 (voir docs/GAMING.md, noyaux optionnels).
