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



## Vérification et tests du mécanisme

Après l'installation, plusieurs vérifications permettent de s'assurer que le mécanisme de surveillance fonctionne correctement.

### 1. Vérification de l'état des services

La première étape consiste à vérifier que le service de surveillance et le serveur web Nginx sont actifs.

```bash
systemctl status surveillance-nginx --no-pager
systemctl status nginx --no-pager
```

Les deux services doivent être actifs avant de commencer les tests.

### 2. Vérification de la réponse HTTP

Une requête HTTP permet de vérifier que le serveur Nginx répond correctement.

```bash
curl -I http://localhost
```

Une réponse HTTP valide, comme `200 OK`, indique que le serveur répond à la requête.

### 3. Consultation du journal de surveillance

Le journal permet de suivre les événements enregistrés par le mécanisme.

```bash
sudo tail -f /var/log/surveillance-nginx.log
```

Il permet notamment d'observer les contrôles effectués, les anomalies détectées et les tentatives de relance.

### 4. Test de détection et de relance automatique

Ce test consiste à provoquer volontairement un arrêt du service Nginx afin de vérifier la réaction du mécanisme.

Dans un premier terminal, afficher le journal de surveillance :

```bash
tail -f /var/log/surveillance-nginx.log
```

Dans un second terminal, arrêter le service Nginx :

```bash
sudo systemctl stop nginx
```

Le mécanisme doit détecter l'indisponibilité du service et tenter de le relancer automatiquement.

Le retour du service peut ensuite être vérifié avec les commandes suivantes :

```bash
systemctl is-active nginx
curl -I http://localhost
```

Le test est considéré comme réussi lorsque le service Nginx est de nouveau actif et que le contrôle HTTP confirme son retour.

### 5. Vérification des événements enregistrés

Après le test, consulter les dernières lignes du journal :

```bash
tail -n 20 /var/log/surveillance-nginx.log
```

Les événements permettent de retracer le déroulement du test, depuis la détection de l'anomalie jusqu'à la vérification du retour du service.

Les résultats des essais et les mesures temporelles obtenues sont présentés dans le mémoire de fin d'études.

