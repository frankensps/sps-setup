#!/usr/bin/env bash
# Installation du banc SPS sous Windows, dans WSL (Ubuntu 22.04 ou plus récent).
# À lancer dans le terminal Ubuntu. On peut le relancer autant de fois que nécessaire : chaque
# étape déjà faite est sautée. Deux étapes demandent de redémarrer WSL ; le script le dit et
# s'arrête, il suffit alors de le relancer.
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/frankensps/sps-setup/main/installer_wsl.sh)
set -euo pipefail

DOSSIER="$HOME/Documents/SPS"
ORGA="frankensps"

etape() { printf '\n\033[1;34m== %s\033[0m\n' "$*"; }
ok()    { printf '   \033[32m✓ %s\033[0m\n' "$*"; }
stop()  { printf '\n\033[1;33m%s\033[0m\n' "$*"; exit 0; }
echec() { printf '\n\033[1;31m%s\033[0m\n' "$*"; exit 1; }
redemarrer() {
  stop "$1
Dans PowerShell (Windows), tapez :   wsl --shutdown
puis rouvrez Ubuntu et relancez la même commande :
  bash <(curl -fsSL https://raw.githubusercontent.com/frankensps/sps-setup/main/installer_wsl.sh)"
}

etape "Vérifications"
grep -qi microsoft /proc/version || echec "Ce script est prévu pour WSL (Ubuntu sous Windows)."
case "$PWD" in /mnt/*) echec "Lancez-le depuis le dossier Ubuntu (cd ~), pas depuis un disque Windows (/mnt/c…).";; esac
# shellcheck disable=SC1091
ok "WSL, $(. /etc/os-release; echo "$PRETTY_NAME")"

etape "systemd (nécessaire pour démarrer Docker)"
if [ "$(ps -p 1 -o comm=)" = systemd ]; then
  ok "actif"
else
  if ! grep -q '^systemd *= *true' /etc/wsl.conf 2>/dev/null; then
    printf '[boot]\nsystemd=true\n' | sudo tee -a /etc/wsl.conf >/dev/null
  fi
  redemarrer "systemd vient d'être activé : WSL doit redémarrer."
fi

etape "Outils (git, make, gh)"
sudo apt-get update -qq
sudo apt-get install -y -qq git make gh curl ca-certificates >/dev/null
ok "installés"

etape "Docker"
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sudo sh
fi
sudo systemctl enable --now docker >/dev/null 2>&1
if ! grep -qw docker <<< "$(id -nG "$USER")"; then
  sudo usermod -aG docker "$USER"
  redemarrer "Vous venez d'être ajouté au groupe docker : WSL doit redémarrer."
fi
docker info >/dev/null 2>&1 || redemarrer "Docker ne répond pas encore."
ok "$(docker --version)"

etape "Compte GitHub"
if ! gh auth status -h github.com >/dev/null 2>&1; then
  echo "   Connectez-vous avec un compte membre de l'organisation $ORGA (code à recopier dans le navigateur)."
  gh auth login -h github.com -p https -w
fi
gh auth setup-git -h github.com
ok "connecté : $(gh api user -q .login)"

etape "Dépôts dans $DOSSIER"
mkdir -p "$DOSSIER"
for depot in sps-banc sps-firmware; do
  if [ -d "$DOSSIER/$depot/.git" ]; then
    git -C "$DOSSIER/$depot" pull -q --ff-only && ok "$depot mis à jour ($(git -C "$DOSSIER/$depot" branch --show-current))"
  else
    gh repo clone "$ORGA/$depot" "$DOSSIER/$depot" -- -q && ok "$depot cloné ($(git -C "$DOSSIER/$depot" branch --show-current))"
  fi
done

etape "Identité Git (pour commiter depuis ce PC)"
if [ -z "$(git config --global user.email || true)" ]; then
  login=$(gh api user -q .login); id=$(gh api user -q .id)
  read -r -p "   Nom à afficher dans les commits [$login] : " nom
  git config --global user.name "${nom:-$login}"
  git config --global user.email "$id+$login@users.noreply.github.com"
fi
ok "$(git config --global user.name) <$(git config --global user.email)>"

etape "Construction et lancement du simulateur"
cd "$DOSSIER/sps-banc"
make image
make build
make sim

printf '\n\033[1;32m%s\033[0m %s\n' "C'est prêt." "Ouvrez http://localhost:8765 dans le navigateur Windows."
printf 'Ensuite, depuis %s : make sim, make sim-stop, make scenarios… (make help pour la liste).\n' "$DOSSIER/sps-banc"
