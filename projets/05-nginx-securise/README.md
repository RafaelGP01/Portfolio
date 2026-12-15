# Projet 5 : serveur web Nginx sécurisé

[← Retour au portfolio](../../README.md)

## Contexte

| | |
|---|---|
| **École** | MyDigitalSchool, BTS SIO 1re année |
| **Période** | Janvier à mars 2026 |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Installation du système, sécurisation, déploiement du serveur web et tests |

## Objectif

Installer un serveur web Nginx sous Debian en limitant les accès : un système minimal, un compte d'administration dédié et un pare-feu qui bloque tout ce qui n'est pas autorisé.

## Environnement technique

- Debian 13 ARM64 sans interface graphique, dans VMware Fusion
- Nginx 1.26, OpenSSH, UFW
- Poste client macOS
- Réseau local `192.168.1.0/24`, serveur en `192.168.1.211`

![Schéma de l'infrastructure](docs/diagrams/Infra_schema.png)

## Ce que j'ai réalisé

1. **Installation de Debian 13** sans environnement graphique pour réduire la surface d'attaque.
2. **Préparation du système** : mises à jour, paquets utiles et compte `rafael` ajouté au groupe sudo ([system_base.conf](security/system_base.conf)).
3. **Adresse IP fixe** dans `/etc/network/interfaces`, avec la box `192.168.1.254` comme passerelle.
4. **Accès SSH** avec un compte non root ([ssh.conf](security/ssh.conf)).
5. **Pare-feu UFW** : tout le trafic entrant est refusé par défaut et le SSH est limité au réseau local. Le port 80 doit être ouvert pour le site web ([ufw.conf](security/services/ufw.conf)).
6. **Serveur web Nginx** installé et lancé automatiquement au démarrage ([nginx.conf](security/services/nginx.conf)).

> Les fichiers du dossier `security` sont mes notes de commandes commentées, pas des fichiers de configuration à copier sur un serveur.

## Tests et preuves

**Règles du pare-feu : entrée refusée par défaut, SSH autorisé depuis le réseau local seulement**

![Règles UFW](docs/screenshots/ufw-regles.png)

**Depuis un autre réseau (partage de connexion 5G), la connexion SSH n'aboutit pas**

![SSH hors du réseau local](docs/screenshots/ssh-refuse-hors-lan.png)

**Page d'accueil de Nginx affichée depuis le poste client**

![Page d'accueil Nginx](docs/screenshots/nginx-page-accueil.png)

> Deux erreurs sont visibles sur les captures : la passerelle est en `192.168.1.0` (l'adresse du réseau) et il n'y a pas de règle UFW pour le port 80. La capture de Nginx a été prise avant le passage en adresse IP fixe. Les notes et le PDF donnent les bonnes valeurs, les captures sont à refaire.

Procédure complète avec toutes les captures : [documentation (PDF)](docs/Documentation-Debian-UFW-Nginx.pdf)

## Compétences mobilisées

- **Gérer le patrimoine informatique** : gestion des habilitations avec un compte dédié et sudo.
- **Mettre à disposition des utilisateurs un service informatique** : déploiement du serveur web et tests de fonctionnement.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Les commandes d'administration étaient introuvables en root car `/usr/sbin` n'était pas dans le PATH. | Export du PATH, puis ajout dans `/root/.bashrc` pour le rendre permanent. |
| En lançant `sudo nginx`, erreur `bind() to 0.0.0.0:80 failed (Address already in use)`. | Le service était déjà démarré par l'installation. Je l'ai vérifié avec `systemctl status nginx`. |
| Vérifier que le SSH est bien limité au réseau local. | Test depuis le réseau local, puis depuis une connexion 5G. |

## Améliorations possibles

- HTTPS avec un certificat TLS
- Connexion SSH par clé et désactivation du compte root en SSH
- Fail2Ban contre les tentatives de connexion répétées
