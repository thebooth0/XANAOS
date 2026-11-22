# Fonctions communes aux étapes « process » de Calamares (Live → cible).
# Calamares monte la cible sous /tmp/calamares-root-XXXXXX.
target_root() {
    local root
    root="$(findmnt -rno TARGET | grep -E '^/tmp/calamares-root-[^/]+$' | head -1)"
    [ -n "$root" ] || { echo 'Racine cible Calamares introuvable.' >&2; exit 1; }
    printf '%s\n' "$root"
}
live_medium() {
    local p
    for p in /run/live/medium /run/initramfs/live; do
        mountpoint -q "$p" && { printf '%s\n' "$p"; return; }
    done
    echo 'Média Live introuvable.' >&2; exit 1
}
in_target() { chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 "$@"; }
