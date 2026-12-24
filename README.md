# sps-setup

Installation du banc SPS (simulateur et compilation du firmware de la maquette) sous Windows, dans WSL.

Les dépôts du projet sont privés : il faut un compte GitHub membre de l'organisation **frankensps**.

## Installation

1. Dans **PowerShell** (Windows), si Ubuntu n'est pas encore installé : `wsl --install`, puis redémarrer le PC.
2. Dans le terminal **Ubuntu** :

   ```bash
   bash <(curl -fsSL https://raw.githubusercontent.com/frankensps/sps-setup/main/installer_wsl.sh)
   ```

Le script active systemd, installe git, make, gh et Docker, vous connecte à GitHub, clone
`sps-banc` et `sps-firmware` dans `~/Documents/SPS`, construit le simulateur et le lance :
**http://localhost:8765** dans le navigateur Windows.

Deux fois au premier passage, il demande de redémarrer WSL (`wsl --shutdown` dans PowerShell) :
rouvrez Ubuntu et relancez la même commande. Les étapes déjà faites sont sautées. Relancé plus tard,
il met aussi les dépôts à jour.

La suite (commandes, versions du firmware) est dans le README de `sps-banc`.
