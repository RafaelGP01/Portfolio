# Projet 2 : infrastructure Active Directory et pfSense (MARTINS CIE)

[← Retour au portfolio](../../README.md)

## Contexte

| | |
|---|---|
| **École** | MyDigitalSchool, BTS SIO 1re année |
| **Période** | Septembre à décembre 2025 |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Conception, installation des serveurs, gestion des droits, tests et documentation |

MARTINS CIE est une entreprise fictive en pleine croissance. Elle n'a pas de serveur central : les comptes sont locaux à chaque poste, les fichiers sont dispersés et le parc n'est pas inventorié.

## Objectif

Mettre en place un système d'information complet avec des comptes centralisés, des partages de fichiers protégés selon le rôle de chacun, un pare-feu et un outil de gestion de parc.

## Environnement technique

VMware Workstation, réseau local `192.168.20.0/24`, domaine `martinscie.lan`.

| Machine | Système | Adresse IP | Rôle |
|---|---|---|---|
| ROUTEUR01 | pfSense | 192.168.20.254 | Pare-feu et routeur |
| DC01 | Windows Server 2022 | 192.168.20.1 | AD DS, DNS, DHCP, DFS, partages |
| PARC01 | Debian 12 | 192.168.20.2 | GLPI et FusionInventory |
| PC01 et PC02 | Windows 11 Pro | DHCP (.50 à .250) | Postes clients |

![Schéma de l'infrastructure](docs/diagrams/Infra.png)

> Le rôle DHCP est présent sur ROUTEUR01 et sur DC01 avec la même plage. Sur les captures des postes, c'est DC01 qui délivre les adresses.

## Ce que j'ai réalisé

1. **Pare-feu pfSense** : création de la VM avec deux cartes réseau (WAN et LAN) puis configuration de l'adresse du LAN.
2. **Contrôleur de domaine** : installation de Windows Server 2022, IP fixe, rôles AD DS et DNS, création de la forêt `martinscie.lan`.
3. **Utilisateurs et groupes** : un groupe par rôle (Direction, Administration, Secrétariat) et un compte par utilisateur.
4. **Partages et droits NTFS** sur `\\DC01\Partage` selon la matrice demandée :

   | Dossier | PDG | Administrateur | Secrétaire |
   |---|---|---|---|
   | PDG | Lecture et écriture | Lecture | Lecture |
   | Admin | Lecture | Lecture et écriture | Aucun accès |
   | Secrétaire | Lecture | Lecture | Lecture et écriture |

5. **Gestion de parc** : installation de GLPI sur Debian (Apache, MariaDB, PHP), ajout de FusionInventory et liaison avec l'annuaire Active Directory.
6. **Postes clients** : jonction au domaine et installation des applications demandées.

## Tests et preuves

| Test | Résultat attendu |
|---|---|
| Ping du routeur, de DC01 et de PARC01 | Réponse |
| Résolution de `dc01` et `google.com` | Réponse du DNS |
| Connexion avec un compte du domaine | Ouverture de session |
| Écriture de la secrétaire dans son dossier | Autorisée |
| Accès de la secrétaire au dossier Admin | Refusé |
| Connexion de GLPI à l'annuaire | Comptes importés |

**La secrétaire n'a pas accès au dossier Admin**

![Accès refusé au dossier Admin](docs/screenshots/acces-admin-refuse-secretaire.png)

**Droits NTFS du PDG sur le dossier Admin (lecture seule)**

![Droits NTFS](docs/screenshots/droits-ntfs-admin.png)

**Comptes Active Directory importés dans GLPI**

![Comptes LDAP dans GLPI](docs/screenshots/glpi-annuaire-ldap.png)

Documents complets :
- [Rapport du projet (PDF)](docs/reports/Rapport-U5.pdf)
- [Procédure d'installation de pfSense (PDF)](docs/reports/Documentation-pfSense.pdf)
- [Schéma modifiable (draw.io)](docs/diagrams/Infra.drawio)

## Compétences mobilisées

- **Gérer le patrimoine informatique** : inventaire du parc avec GLPI, mise en place et vérification des niveaux d'habilitation sur les partages.
- **Travailler en mode projet** : analyse du besoin et du cahier des charges, planification, recette et documentation.
- **Mettre à disposition des utilisateurs un service informatique** : déploiement des services et tests d'acceptation depuis les postes clients.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Configuration de pfSense, qui doit séparer Internet et le réseau local. | Deux cartes réseau sur la VM, une pour le WAN et une pour le LAN, puis adresse du LAN définie depuis la console. |
| Donner des droits différents aux trois rôles sur les mêmes partages. | Un partage racine unique et les droits précis réglés en NTFS sur chaque sous-dossier, puis vérifiés avec chaque compte. |
| Faire fonctionner GLPI avec les agents et les comptes du domaine. | Ajout du plugin FusionInventory puis liaison LDAP entre GLPI et DC01. |
