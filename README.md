# Surveillance et Relance Automatique du Serveur Web Nginx sous Linux

**Mémoire de fin d'études — Licence 3 Informatique (Parcours SIR)**  
**Auteur :** RATSIMBAZAFY Rivo Andrianin’Ny Saina  
**Encadreur :** Mr RAKOTOMALALA  
**Année universitaire :** 2026–2027  

## Présentation
Ce dépôt contient les scripts, fichiers de configuration et journaux de test développés dans le cadre du mémoire portant sur la surveillance active et le rétablissement automatique du serveur web **Nginx** sous Linux.

## Structure du dépôt
```text
nginx-surveillance-auto/
├── scripts/
│   └── surveillance.sh                # Script principal de supervision (Systemd + HTTP)
├── systemd/
│   └── surveillance-nginx.service     # Unité de service Systemd (exécution continue)
├── sudoers/
│   └── surveillance-nginx             # Règle de privilèges restreints (visudo)
├── logs/
│   └── exemple-surveillance-nginx.log # Extrait réel du journal lors des tests de panne
├── install.sh                         # Script de déploiement rapide
└── README.md                          # Documentation du projet
```

## Installation rapide
```bash
git clone https://github.com/RedAndrian33/nginx-surveillance-auto.git
cd nginx-surveillance-auto
sudo ./install.sh
```

## Vérification et test de panne
1. **Consulter l'état du service :** `sudo systemctl status surveillance-nginx.service`
2. **Suivre les journaux en temps réel :** `tail -f /var/log/surveillance-nginx.log`
3. **Simuler une panne de Nginx :** `sudo systemctl stop nginx`
