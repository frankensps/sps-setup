# sps-setup

Installation du banc SPS (simulateur et compilation du firmware de la maquette) sous Windows, dans WSL.

Les dépôts du projet sont privés : il faut un compte GitHub membre de l'organisation **frankensps**.

## Installation

1. Dans **PowerShell** (Windows), si Ubuntu n'est pas encore installé : `wsl --install`, puis redémarrer le PC.
2. Dans le terminal **Ubuntu** :

   ```bash
   cd ~
   git clone https://github.com/frankensps/sps-setup.git
   bash sps-setup/installer_wsl.sh
   ```

   Tout se fait dans Ubuntu : ne pas télécharger ni lancer le script depuis Windows.

Le script active systemd, installe git, make, gh et Docker, vous connecte à GitHub, clone
`sps-banc` et `sps-firmware` dans `~/Documents/SPS`, construit le simulateur et le lance :
**http://localhost:8765** dans le navigateur Windows.

Deux fois au premier passage, il demande de redémarrer WSL (`wsl --shutdown` dans PowerShell) :
rouvrez Ubuntu et relancez `bash ~/sps-setup/installer_wsl.sh`. Les étapes déjà faites sont sautées. Relancé plus tard,
il met aussi les dépôts à jour (`git -C ~/sps-setup pull` d'abord pour la dernière version du script).

La suite (commandes, versions du firmware) est dans le README de `sps-banc`.
