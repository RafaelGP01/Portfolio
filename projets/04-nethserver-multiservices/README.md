# Projet 4 : serveur multi-services NethServer

[← Retour au portfolio](../../README.md)

## Contexte

| | |
|---|---|
| **École** | MyDigitalSchool, BTS SIO 1re année |
| **Période** | Janvier à février 2026 |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Installation du serveur, configuration du réseau et des services, documentation |

## Objectif

Mettre en place une infrastructure simple et facile à reproduire, où un seul serveur Linux regroupe les services dont une petite entreprise a besoin.

## Environnement technique

| Machine | Système | Adresse IP | Rôle |
|---|---|---|---|
| Routeur | pfSense 2.8 | 192.168.5.254 | Pare-feu, routage, DHCP (.50 à .100) |
| Serveur | NethServer 7.9 | 192.168.5.10 | Serveur principal |
| Client | Windows 11 Pro | DHCP | Poste de test et d'administration |

Les machines sont virtualisées avec VMware. L'administration se fait avec PuTTY (SSH) et l'interface web de NethServer.

![Schéma de l'infrastructure](docs/diagrams/infra.png)

> Les captures du rapport ont été prises pendant l'installation, quand le serveur était encore en 192.168.0.50. Le tableau ci-dessus donne le plan d'adressage cible.

## Ce que j'ai réalisé

1. **Création des machines virtuelles** pour le serveur et le client.
2. **Configuration de pfSense** : WAN en DHCP, LAN en 192.168.5.254 et serveur DHCP pour les clients.
3. **Installation de NethServer 7.9** avec une adresse IP fixe et mise à jour du système.
4. **Administration à distance** en SSH avec PuTTY et par l'interface web sur le port 9090.
5. **Contrôleur de domaine** `martinscie.lan` et création des utilisateurs, avec un compte administrateur et un compte sans droits d'administration.
6. **Base de données MariaDB** : installation, démarrage automatique et sécurisation avec `mysql_secure_installation`.
7. **Services applicatifs** : GLPI, Nextcloud et Zabbix.

## Tests et preuves

- Ping du client vers pfSense et vers NethServer
- Accès Internet depuis le client
- Connexion SSH au serveur
- Accès à l'interface web de NethServer

**Tableau de bord de NethServer**

![Tableau de bord NethServer](docs/screenshots/nethserver-tableau-de-bord.png)

Procédure complète avec les captures : [documentation de l'infrastructure (PDF)](docs/Documentation-infra-NethServer.pdf)

## Compétences mobilisées

- **Gérer le patrimoine informatique** : création des comptes avec des niveaux d'habilitation différents et mise en place de GLPI.
- **Mettre à disposition des utilisateurs un service informatique** : déploiement des services et tests depuis le poste client.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Le serveur n'a pas d'interface graphique. | Administration depuis le poste client en SSH avec PuTTY et par l'interface web sur le port 9090. |
| Sur NethServer, le contrôleur de domaine a besoin de sa propre adresse IP, différente de celle du serveur. | Une adresse libre du réseau lui est réservée en plus de celle du serveur. |
