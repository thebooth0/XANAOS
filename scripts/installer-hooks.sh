#!/bin/sh
# Installe le hook pre-push local : vérifie l'absence de données personnelles
# avant chaque « git push » (le serveur git.xanaos.org fait la même vérification).
set -e
racine="$(git rev-parse --show-toplevel)"
hook="$(git rev-parse --git-path hooks)/pre-push"
cat > "$hook" <<HOOK
#!/bin/sh
# Hook XanaOS : vérification de publication, puis Git LFS. Les deux lisent la
# liste des références sur l'entrée standard : elle est conservée pour les deux.
refs="\$(cat)"
printf '%s\n' "\$refs" | python3 -I "$racine/scripts/verifier-publication.py" --pre-push "\$@" || exit 1
if command -v git-lfs >/dev/null 2>&1; then
  printf '%s\n' "\$refs" | git lfs pre-push "\$@"
fi
HOOK
chmod +x "$hook"
echo "Hook installé : $hook"
echo "Identifiants personnels à interdire (un par ligne) : ~/.config/xanaos/identifiants-publication"
