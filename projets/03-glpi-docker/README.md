# Projet 3 : gestion de parc GLPI avec Docker

[← Retour au portfolio](../../README.md)

<img src="assets/glpi-logo.webp" alt="Logo GLPI" width="220">

## Contexte

| | |
|---|---|
| **École** | MyDigitalSchool, BTS SIO 1re année |
| **Période** | Octobre 2025 |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Déploiement des conteneurs, création des machines virtuelles, installation des agents et tests |

## Objectif

Déployer GLPI dans des conteneurs Docker et faire remonter automatiquement l'inventaire de deux machines virtuelles Ubuntu.

## Environnement technique

- Mac Apple Silicon (ARM64)
- Docker Desktop : un conteneur GLPI et un conteneur MariaDB 10.11
- VMware Fusion : deux VM Ubuntu Server 24.04 ARM64
- Agent GLPI 1.5 sur chaque VM

```
Mac Apple Silicon
├── Docker Desktop
│   ├── glpi_app (GLPI, port 8080)
│   └── glpi_db  (MariaDB)
└── VMware Fusion (réseau en mode pont)
    ├── vm1 (agent GLPI)
    └── vm2 (agent GLPI)
```

## Ce que j'ai réalisé

1. **Création des deux VM** Ubuntu Server avec le réseau en mode pont, puis mise à jour du système.
2. **Écriture du [docker-compose.yml](docker/docker-compose.yml)** : GLPI, MariaDB, un réseau dédié et des volumes pour garder les données.
3. **Démarrage des conteneurs** et installation de GLPI depuis le navigateur.
4. **Installation de l'agent GLPI** sur chaque VM et configuration de l'adresse du serveur.
5. **Envoi de l'inventaire** avec `glpi-agent --force` et vérification dans GLPI.

### Lancer le projet

Les mots de passe ne sont pas dans le dépôt. Ils sont lus dans un fichier `.env` à créer à partir du modèle [.env.example](docker/.env.example).

```bash
cd docker
cp .env.example .env    # puis remplacer les valeurs
docker compose up -d
```

GLPI est ensuite accessible sur http://127.0.0.1:8080.

## Tests et preuves

**Les deux conteneurs sont démarrés**

![Démarrage des conteneurs](docs/screenshots/docker-compose-up.png)

**Les deux VM remontent dans l'inventaire GLPI**

![Inventaire GLPI](docs/screenshots/glpi-inventaire-vm.png)

Procédure complète : [guide d'installation (PDF)](docs/Guide-GLPI-Docker-Apple-Silicon.pdf)

## Compétences mobilisées

- **Gérer le patrimoine informatique** : recensement automatique des machines et de leurs caractéristiques dans GLPI.
- **Mettre à disposition des utilisateurs un service informatique** : déploiement de GLPI et vérification de son fonctionnement.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Le Mac est en ARM64 alors que l'image GLPI utilisée est en AMD64. Docker affiche un avertissement de plateforme, visible sur la première capture. | Ajout de `platform: linux/amd64` sur le service GLPI pour forcer l'émulation. |
| Les VM doivent pouvoir joindre le serveur GLPI qui tourne sur le Mac. | Réseau des VM en mode pont et port 8080 ouvert sur toutes les interfaces du Mac. |
| Les mots de passe étaient écrits en clair dans le docker-compose. | Déplacement dans un fichier `.env` ignoré par Git. Docker refuse de démarrer si une valeur manque. |
