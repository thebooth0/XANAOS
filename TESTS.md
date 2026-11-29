# Tests de version XanaOS

Liste à dérouler **avant chaque publication d'ISO**. Copier la section
« Campagne » en bas du fichier (ou dans le ticket de version), cocher au fur
et à mesure, et noter tout écart dans la colonne *Remarques* ou dans un ticket.

- `[ ]` à faire · `[x]` réussi · `[-]` non applicable · `[!]` échec (ticket ouvert)
- **VM** : `scripts/test-vm.sh --new out/XanaOS-…-amd64.iso` (UEFI + Secure Boot
  + TPM 2.0, 8 Gio, 40 Gio de disque). `--no-sb` : UEFI sans Secure Boot ;
  `--bios` : BIOS. Relancer sans ISO pour démarrer le système installé.
- **Machine réelle** : au moins un PC avec GPU NVIDIA et un avec AMD ou Intel
  avant une version publique.
- Clavier : la VM transmet les touches physiques ; avec un clavier AZERTY, le
  Live et le système installé doivent être en AZERTY **sans réglage manuel**.

---

## 0. Construction

- [ ] `make check` passe (ShellCheck, cohérence des paquets)
- [ ] `make iso` termine sans erreur ; taille de l'ISO cohérente avec la précédente
- [ ] `sha256sum -c out/…iso.sha256` OK
- [ ] Paquets indispensables présents dans le Live
      (`grep -E '^(grub2-common|grub-efi-amd64-bin|grub-efi-amd64-signed|shim-signed|efibootmgr|console-setup|kbd|cryptsetup)\b' <iso>/live/filesystem.packages`)
- [ ] Différence de `live/filesystem.packages` avec l'ISO précédente relue
      (paquets disparus = régression probable)
- [ ] `.deb` de l'installateur présents dans le SquashFS : `/usr/share/xanaos/installer/debs/`
      (`grub-efi-amd64`, `grub-pc`, `cryptsetup-initramfs`)
- [ ] Les corrections de la version sont bien dans l'ISO (vérifier un fichier modifié dans le SquashFS)

## 1. Démarrage de l'ISO

- [ ] UEFI **avec Secure Boot** : menu GRUB XanaOS affiché (fond, logo)
- [ ] UEFI sans Secure Boot (`--no-sb`)
- [ ] BIOS (`--bios`) : menu syslinux XanaOS
- [ ] Clé USB sur machine réelle (`dd` ou Ventoy)
- [ ] Entrée « mode sans échec » démarre jusqu'au bureau
- [ ] Menu « Utilitaires… » : vérification d'intégrité du support OK
- [ ] Textes du menu en français (actuellement : compte à rebours en anglais)
- [ ] Plymouth « Code Lyoko » visible pendant le chargement

## 2. Session Live

- [ ] Bureau Plasma (Wayland) affiché sans connexion, en français, clavier AZERTY
- [ ] Fond dynamique « XANA Supercalculateur » animé, valeurs CPU/RAM/réseau à jour
- [ ] Calamares se lance tout seul ; icône « Installer XanaOS » sur le bureau
- [ ] Réseau : Ethernet automatique ; Wi-Fi configurable depuis la barre
- [ ] Son (PipeWire) : un son de test sort
- [ ] Firefox ESR s'ouvre, extensions intégrées présentes
- [ ] **Pas de verrouillage d'écran ni de mise en veille** pendant 30 min d'inactivité
      (installation longue laissée sans surveillance) ; l'écran peut s'éteindre,
      il se rallume à la souris sur le bureau, sans mot de passe
- [ ] **Session qui se termine** : `loginctl terminate-session <n°>` (ou se déconnecter)
      → la session Live se rouvre seule, sans écran de connexion SDDM
- [ ] `cat /etc/os-release` : `ID=debian`, `VERSION_ID="13"`, `VARIANT_ID=xanaos`, `NAME="XanaOS"`

## 3. Installation (Calamares)

Faire **au moins le scénario A** à chaque version, les autres en rotation.

| Scénario | Firmware | Disque | Chiffrement | FS | Jeux | Réseau |
|---|---|---|---|---|---|---|
| A | UEFI + SB | effacer | LUKS2 | ext4 | Steam + Heroic | oui |
| B | UEFI | effacer | non | Btrfs | aucun | **non** |
| C | BIOS | effacer | LUKS2 | ext4 | aucun | oui |
| D | UEFI | manuel, à côté d'un autre OS | non | ext4 | tous | oui |

Pour chaque scénario :

- [ ] Bienvenue : langue français, lien « Support de XanaOS »
- [ ] Emplacement : Europe/Paris, langue et formats français (France)
- [ ] Clavier : French / Défaut présélectionné ; la zone de test tape en AZERTY
- [ ] Partitions : EFI 512 Mio + `xanaos-boot` 1 Gio + `xanaos-root` ; LUKS2 si coché
- [ ] Utilisateurs : nom → identifiant proposé, nom d'ordinateur `xanaos`,
      option « mot de passe fort » qui refuse un mot de passe faible
- [ ] Jeux : Steam et Heroic cochés par défaut
- [ ] Résumé cohérent avec les choix
- [ ] Installation **terminée sans erreur**
      (en cas d'échec : `sudo cat /root/.cache/calamares/session.log`)
- [ ] Durée notée : ____ min
- [ ] Sans réseau (scénario B) : installation complète, jeux simplement ignorés
- [ ] Le Live n'a pas été modifié pendant l'installation (bureau toujours utilisable)

## 4. Premier démarrage du système installé

- [ ] GRUB : entrée « XanaOS », entrée « XanaOS — secours » présente
- [ ] Secure Boot : le système démarre avec SB actif (`mokutil --sb-state`)
- [ ] Invite de phrase LUKS **en AZERTY** (tester une phrase avec a, q, z, w, m et des chiffres)
- [ ] Plymouth XanaOS pendant le démarrage
- [ ] SDDM thème KDE-Story-Blue, compte créé listé, clavier AZERTY
- [ ] Session Plasma Wayland ouverte
- [ ] `xanaos-installer` et Calamares absents du système installé
- [ ] `/etc/apt/sources.list.d/debian.sources` : main contrib non-free non-free-firmware
- [ ] `sudo apt update && sudo apt full-upgrade` sans erreur
- [ ] `systemctl --failed` : aucun service en échec
- [ ] `journalctl -b -p err` relu (pas d'erreur XanaOS)

## 5. Premier lancement de session (xanaos-firstboot)

- [ ] Fond dynamique appliqué sur tous les écrans
- [ ] Activités Plasma « Travail » et « Jeu » créées
- [ ] Proposition d'installer l'assistant XANA (oui / plus tard)
- [ ] GPU NVIDIA récent : **proposition du pilote NVIDIA affichée**
- [ ] Marqueurs créés dans `~/.local/state/xanaos/` (plasma, activities, xana, gpu-offer)
- [ ] Deuxième connexion : aucune question reposée

## 6. Bureau et réglages XanaOS

- [ ] **Session vide** : ouvrir des applications, redémarrer → rien n'est rouvert
- [ ] KRunner, raccourcis clavier XanaOS (`/etc/xdg/kglobalshortcutsrc`)
- [ ] Firefox ESR : extensions, contenu sponsorisé désactivé
- [ ] fastfetch : logo XANA, ligne OS « XanaOS 0.2 (Debian 13 trixie) »
- [ ] Centre d'information KDE : nom et logo XanaOS
- [ ] **Nouveau panneau** (clic droit sur le bureau → Ajouter un panneau →
      Panneau par défaut) : le menu porte le logo XanaOS ; idem en ajoutant
      les widgets Lanceur d'applications, Menu d'applications et Tableau de
      bord des applications
- [ ] Configuration du système → Thème global : « XanaOS » sélectionné
- [ ] Mise en veille / reprise (machine réelle)
- [ ] Extinction et redémarrage propres (pas d'attente de 90 s)
- [ ] Plasma stable : pas de plantage de plasmashell sur une journée d'usage
      (`coredumpctl list plasmashell`)

## 7. Pilotes graphiques

- [ ] `xanaos-gpu-setup --detect` (en utilisateur : `/usr/sbin/xanaos-gpu-setup --detect`)
- [ ] NVIDIA Turing+ : `sudo xanaos-gpu-setup --install` → redémarrage → `nvidia-smi` OK,
      Plasma Wayland OK, `/etc/modprobe.d/xanaos-nvidia.conf` présent
- [ ] NVIDIA + Secure Boot : clé MOK proposée et inscrite, module chargé
- [ ] Mise en veille avec NVIDIA : reprise sans écran noir
- [ ] AMD/Intel : `--mesa-backports` puis `--mesa-stable` (retour arrière)
- [ ] Extension Flatpak GL NVIDIA installée au démarrage suivant

## 8. Couche jeu

- [ ] `xanaos-gaming-setup list` / `plan steam` / `status`
- [ ] `xanaos-games` : menu, installation d'un logiciel, réglages du mode jeu
- [ ] Steam et Heroic (installés par Calamares) se lancent
- [ ] Un jeu Proton se lance (Steam) ; MangoHud et Gamescope fonctionnent
- [ ] `xanaos-mode game` → profil performance, activité « Jeu », applis en pause ;
      `xanaos-mode work` → retour à l'état précédent
- [ ] Bascule automatique avec GameMode au lancement d'un jeu
- [ ] `xanaos-games-disk` sur un second disque (VM : ajouter un disque) : `/games` monté au démarrage
- [ ] Timers Flatpak actifs (`systemctl list-timers 'xanaos-*'`)

## 9. Réglages bas niveau (xanaos-tuning)

- [ ] `xanaos-diag` (et `sudo xanaos-diag`) : tout au vert
- [ ] zram zstd actif (`zramctl`), `vm.max_map_count` appliqué
- [ ] Ordonnanceur d'E/S et écriture différée conformes à `packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md`
- [ ] `preempt=full` sur la ligne de commande du noyau
- [ ] TRIM : `discard` dans `/etc/crypttab`, `fstrim.timer` actif
- [ ] `xanaos-audio-lowlatency` : activer / désactiver, son correct

## 10. Infrastructure (xanaos-infra)

- [ ] Podman : `podman run --rm docker.io/library/debian:trixie true`
- [ ] libvirt / virt-manager : création d'une VM
- [ ] `sudo xanaos-infra-setup docker` : dépôt ajouté, empreinte de clé vérifiée
- [ ] `sudo xanaos-infra-setup opentofu kubectl`

## 11. Compatibilité avec les scripts d'installation tiers

Dans le système installé ou dans un conteneur avec l'`os-release` de la version
(`podman run` d'une Debian 13 où l'on copie `/usr/lib/os-release`).

- [ ] Claude CLI : `curl -fsSL https://claude.ai/install.sh | bash`
- [ ] Brave : `curl -fsS https://dl.brave.com/install.sh | sh`
- [ ] Docker : `curl -fsSL https://get.docker.com | sh` (dépôt `debian trixie` choisi)
- [ ] Tailscale : `curl -fsSL https://tailscale.com/install.sh | sh`
- [ ] NodeSource : `curl -fsSL https://deb.nodesource.com/setup_22.x | bash`
- [ ] `lsb_release -a` : Debian / 13 / trixie, description XanaOS

## 12. Applications tierces courantes

- [ ] KeePassXC avec Secret Service : `org.freedesktop.secrets` fourni par KeePassXC
      (nécessite `apiEnabled=false` dans `~/.config/kwalletrc`)
- [ ] Mise à niveau d'une installation de la version précédente (paquets `xanaos-*`
      mis à jour par apt, conffiles sans question inattendue)

## 13. Mises à jour (dépôt APT XanaOS)

- [ ] Système installé : `/etc/apt/sources.list.d/xanaos.sources` présent,
      `sudo apt update` sans erreur ni avertissement de signature
- [ ] Session Live : pas de `xanaos.sources` (dépôt non activé)
- [ ] Poste installé en 0.2.0~dev1 : procédure de `mises-a-jour.html`, puis
      `sudo apt upgrade` installe `xanaos-archive-keyring` et la nouvelle version
- [ ] Discover signale les mises à jour XanaOS après une publication
- [ ] Fonds d'écran d'anime retirés : rien à copier dans Images/ et Vidéos/ au premier démarrage

## 14. Statistiques anonymes (xanaos-telemetry)

- [ ] Premier démarrage, compte administrateur : une seule question
- [ ] **Fermer la fenêtre (croix ou Échap)** : `xanaos-telemetry status` → désactivé,
      question non reposée à la connexion suivante
- [ ] « Voir les données » : affiche le JSON, puis revient à la question
- [ ] « Autoriser » : mot de passe demandé, `etat` → activé, premier envoi dans
      `journalctl -u xanaos-telemetry`
- [ ] Compte non administrateur : aucune question
- [ ] Session Live : aucune question, `sudo xanaos-telemetry enable` refusé
- [ ] Menu « Statistiques anonymes XanaOS » : activer, désactiver, aperçu
- [ ] `sudo xanaos-telemetry disable` : données effacées du serveur
      (`DELETE` 204), identifiant local supprimé
- [ ] Sans réseau : l'envoi échoue sans erreur visible, réessayé la semaine suivante

## 15. ARM 64 bits (ISO arm64)

- [ ] `make iso-arm64` termine sans erreur (sur PC x86 : `qemu-user-static`)
- [ ] `scripts/test-vm.sh out/XanaOS-…-arm64.iso` : menu GRUB XanaOS, Secure Boot
      actif (`mokutil --sb-state`)
- [ ] Session Live : Plasma, français, AZERTY, Calamares démarre
- [ ] Installation (LUKS2, ext4) : `grub-efi-arm64` posé, `\EFI\debian\shimaa64.efi`
- [ ] Système installé : entrées GRUB « XanaOS » et « XanaOS — secours » (noyau `-arm64`)
- [ ] `xanaos-gaming-setup list` : Steam, Heroic, Lutris… absents, note x86_64 affichée
- [ ] Jeux XanaOS : installation de Prism Launcher ou RetroArch
- [ ] `xanaos-gpu-setup --detect` : aucun pilote NVIDIA proposé
- [ ] `xanaos-mode game` / `work`, `xanaos-diag`, `sudo apt upgrade` depuis le dépôt XanaOS

---

## Campagnes

### 0.2.0~dev2 (préparation ARM) — 29/11/2026 — sans ISO (pas de sudo)

| Test | Résultat | Remarques |
|---|---|---|
| Paquets de l'ISO disponibles en arm64 | ✅ | Index Debian trixie arm64 : seuls `gamescope` et `torbrowser-launcher` (recommandés, ignorés par apt) manquent |
| Résolution apt complète de l'ISO en arm64 | ✅ | `apt-get install -s` dans une racine isolée arm64 : 2 238 paquets, aucune erreur ; noyau 6.12 arm64, Calamares, Plasma, Firefox ESR, shim et GRUB signés |
| `lb config` arm64 | ✅ | `--architectures arm64 --bootloaders grub-efi` + qemu ; s'arrête faute de `qemu-user-static` sur la machine (attendu) |
| `lb config` amd64 inchangé | ✅ | `syslinux grub-efi`, sans qemu |
| `xanaos-gaming-setup` simulé ARM | ✅ | Catalogue filtré ; `plan steam polymc retroarch` ignore Steam ; `plan steam discord` refusé (code 1) |
| `xanaos-gpu-setup` simulé ARM | ✅ | GPU NVIDIA : aucun pilote proposé, `--needs-driver` → 1 |
| GRUB `09_xanaos_debian` sur amd64 | ✅ | Pas de régression |
| ISO, démarrage et installation arm64 | ⏳ | À faire : `make iso-arm64` puis `scripts/test-vm.sh` (section 15) |

### 0.2.0~dev1 — 25/11/2026 — VM QEMU (UEFI + Secure Boot, TPM 2.0)

ISO testée : `XanaOS-0.2.0-dev1-20261124-2120-amd64.iso` (contient les corrections
firstboot GPU, session vide, os-release).

| Test | Résultat | Remarques |
|---|---|---|
| 1. Démarrage UEFI + Secure Boot | ✅ | Menu GRUB XanaOS ; compte à rebours en anglais |
| 2. Session Live, Calamares automatique | ✅ | Français, AZERTY, fond dynamique |
| 3. Scénario A (LUKS2, ext4, Steam + Heroic) | ❌ | Échec à `xanaos-bootloader-config` : `grub-efi-amd64` dépend de `grub2-common` et `grub-efi-amd64-bin`, absents du Live |
| 3. Aperçu du clavier dans Calamares | ⚠️ | Touches sans lettres |
| 3. Résumé | ⚠️ | Choix des jeux absent ; ligne « Set flags on… » non traduite ; bouton « Continuer Retour » |
| 2. Pas de verrouillage dans le Live | ❌ | Ce n'était pas un verrouillage : la session Plasma s'est terminée et SDDM a demandé le mot de passe de `liveuser` (autologin sans `Relogin`). Fin de session non reproduite en 2 essais (~1 h, écran éteint compris) |

### 0.2.0~dev1 — 25/11/2026 — après corrections — VM QEMU (UEFI + Secure Boot, TPM 2.0)

ISO testée : `XanaOS-0.2.0-dev1-20261125-1649-amd64.iso` (paquets GRUB/shim/console
ajoutés au Live, reconnexion automatique de la session Live).

| Test | Résultat | Remarques |
|---|---|---|
| 0. Paquets indispensables dans le Live | ✅ | 7/7 |
| 2. Déconnexion de la session Live | ✅ | Session rouverte seule, pas d'écran SDDM (`loginctl terminate-session` n'est pas un test valable : il tue sddm-helper) |
| 2. 10 min d'inactivité dans le Live | ✅ | Écran éteint, pas de verrouillage |
| 2. Fond dynamique du Live | ⚠️ | Ligne OS : « Debian GNU/Linux 13 (trixie) » (correct sur le système installé) |
| 3. Scénario A (LUKS2, ext4, Steam + Heroic) | ✅ | 20 min 30 s, dont ~17 min de Flatpak (1,7 Gio) |
| 4. Secure Boot sur le système installé | ✅ | `SecureBoot enabled`, shim `\EFI\debian\shimx64.efi` |
| 4. Invite LUKS en AZERTY | ✅ | Phrase `azqw2026m` acceptée |
| 4. GRUB | ⚠️ | Entrées en double : « XanaOS » + « XanaOS GNU/Linux » et ses options avancées ; entrée UEFI nommée « debian » |
| 4. `/etc/crypttab` | ⚠️ | `luks,discard` OK ; en-tête de commentaire qui parle de mkinitcpio (modèle Calamares Arch) |
| 4. Paquets et fichiers du Live retirés | ✅ | xanaos-installer, calamares, live-* purgés |
| 4. `systemctl --failed` | ✅ | Aucun |
| 5. Premier lancement | ✅ | Fond, activités, XANA, étape GPU (marqueur `gpu-offer-complete`) ; rien de reposé à la 2e connexion |
| 6. Session vide | ✅ | Konsole et Dolphin ouverts, redémarrage via Plasma : rien de rouvert |
| 8. Flatpaks | ✅ | Steam, Heroic, ProtonPlus, MangoHud et Gamescope (VulkanLayer) |
| 9. zram, `preempt=full` | ✅ | zram zstd 3,9 Gio |
