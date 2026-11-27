#!/bin/bash
set -e
UTILISATEUR=\({SUDO_USER:-\)USER}
sudo cp scripts/surveillance.sh /usr/local/bin/surveillance.sh
sudo chmod 755 /usr/local/bin/surveillance.sh
sudo touch /var/log/surveillance-nginx.log
sudo chown "UTILISATEUR":"UTILISATEUR" /var/log/surveillance-nginx.log
echo "\$UTILISATEUR ALL=(ALL) NOPASSWD: /bin/systemctl restart nginx" | sudo tee /etc/sudoers.d/surveillance-nginx > /dev/null
sudo chmod 440 /etc/sudoers.d/surveillance-nginx
sudo sed "s/User=red/User=\$UTILISATEUR/" systemd/surveillance-nginx.service | sudo tee /etc/systemd/system/surveillance-nginx.service > /dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now surveillance-nginx.service
echo "Installation terminée avec succès."
