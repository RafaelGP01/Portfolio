# Projet E5 : système d'information d'Aegis Capital

[← Retour au portfolio](../../README.md)

## Contexte

| | |
|---|---|
| **École** | EFREI, BTS SIO 2e année, cours « Support et Management des SI » |
| **Période** | Depuis septembre 2026, projet en cours |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Analyse du besoin, architecture réseau, configuration des équipements et conception de la base de données |

Aegis Capital est une société de gestion d'actifs fictive de 25 salariés, agréée AMF. Ses informations sont dispersées entre des tableurs, des e-mails et des fichiers locaux, sans système centralisé ni assez sécurisé pour des données financières.

## Objectif

Concevoir un système d'information qui centralise l'activité, protège les données financières et permet de superviser l'infrastructure. Il doit pouvoir accueillir jusqu'à 40 utilisateurs et respecter le RGPD et les obligations de l'AMF.

## Environnement technique

- Cisco Packet Tracer 9.0 pour la maquette
- Routeur Cisco 2911, switch cœur de niveau 3 Cisco 3650, trois switchs Cisco 2960 et un point d'accès Wi-Fi
- dbdiagram.io pour la base de données (MySQL)

| VLAN | Zone | Réseau | Équipements |
|---|---|---|---|
| 10 | Administration | 172.16.10.0/24 | Supervision, sauvegarde, poste d'administration |
| 20 | Serveurs | 172.16.20.0/24 | Active Directory, fichiers, CRM, base de données, GLPI |
| 30 | Postes | 172.16.30.0/24 | Postes en Wi-Fi, adresses en DHCP |
| 40 | DMZ | 172.16.40.0/24 | Site vitrine et espace investisseur |
| 99 | Gestion réseau | 172.16.99.0/24 | Administration des switchs |
| 999 | Parking | aucun | Ports inutilisés, désactivés |

![Architecture réseau d'Aegis Capital](schema/Aegis_Capital_Architecture_Reseau.png)

## Ce que j'ai réalisé

1. **Cahier des charges** : contexte, besoins, contraintes et priorités avec la méthode MoSCoW ([PDF](docs/Cahier-des-charges-Aegis-Capital.pdf)).
2. **Architecture réseau** : découpage en VLAN, plan d'adressage, matrice des flux et choix techniques, regroupés sur le schéma.
3. **Maquette Packet Tracer** avec tous les équipements : [Schema-Cisco-Aegis.pkt](schema/Schema-Cisco-Aegis.pkt).
4. **Configuration des équipements** :

   | Fichier | Contenu |
   |---|---|
   | [Serveurs, postes et Wi-Fi](configuration-reseau/0_Serveurs_postes_wifi_PT.txt) | Adresses IP, DHCP, DNS et Wi-Fi |
   | [AEGIS-CORE-SW01](configuration-reseau/1_AEGIS-CORE-SW01.txt) | Routage inter-VLAN, trunks et ACL |
   | [AEGIS-SW01](configuration-reseau/2_AEGIS-SW01.txt) | Switch de la zone administration |
   | [AEGIS-SW02](configuration-reseau/3_AEGIS-SW02.txt) | Switch de la zone serveurs |
   | [AEGIS-SW03](configuration-reseau/4_AEGIS-SW03.txt) | Switch de la DMZ |
   | [AEGIS-RT01](configuration-reseau/5_AEGIS-RT01.txt) | NAT, publication du site web et filtrage Internet |

5. **Sécurisation du réseau** : SSH réservé au VLAN d'administration, port-security, ports inutilisés coupés, VLAN natif dédié et journaux envoyés vers le serveur de supervision.
6. **Base de données du site** : 15 tables pour les clients, les solutions d'investissement, les placements et les rendez-vous ([code DBML](bdd/schema-bdd-aegis.dbml)). Les mots de passe y sont prévus sous forme de hash, jamais en clair.

![Schéma de la base de données](bdd/schema-bdd-aegis.png)

### Avancement

| Étape | État |
|---|---|
| Cahier des charges | Fait |
| Architecture, plan d'adressage et matrice des flux | Fait |
| Configuration des équipements Cisco | Fait |
| Schéma de la base de données | Fait |
| Application des ACL entre VLAN dans la maquette | Fait |
| Tests des ACL dans Packet Tracer | À faire |
| Déploiement des services (AD, GLPI, sauvegarde) | À faire |
| Tests de restauration et mise en production | À faire |

## Tests et preuves

- La maquette Packet Tracer contient la configuration de chaque équipement.
- Les configurations complètes sont dans [configuration-reseau](configuration-reseau/).
- Le filtrage Internet et la publication du site web sont en place sur AEGIS-RT01.

Les ACL sont appliquées en entrée sur les VLAN 30 (postes) et 40 (DMZ). Il reste à tester les flux autorisés et les flux bloqués dans Packet Tracer. La recette complète sera ajoutée ici.

> Les mots de passe ont été remplacés par des valeurs factices : `<MOT_DE_PASSE_...>` dans les fichiers texte, `CHANGE_ME_ENABLE`, `CHANGE_ME_ADMIN` et `CHANGE_ME_WIFI` dans la maquette. Les adresses `203.0.113.x` sont réservées à la documentation.

## Compétences mobilisées

- **Gérer le patrimoine informatique** : recensement des équipements, des serveurs et des adresses, définition des accès selon les profils.
- **Développer la présence en ligne de l'organisation** : conception de la base de données du site et de l'espace client, hébergement prévu en DMZ.
- **Travailler en mode projet** : cahier des charges, priorisation MoSCoW et suivi de l'avancement.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| La première version de l'ACL des postes bloquait l'authentification Active Directory et l'accès au serveur de fichiers. | Ajout des flux nécessaires vers le contrôleur de domaine (Kerberos, LDAP, SMB, DNS) et vers le serveur de fichiers. |
| L'ACL de la DMZ bloquait aussi l'accès de l'application à sa base de données et l'envoi des journaux. | Ouverture de ces seuls flux. Le reste du réseau interne reste interdit à la DMZ. |
| Les trunks laissaient passer plus de VLAN que nécessaire. | Liste des VLAN autorisés sur chaque trunk, VLAN natif dédié et négociation désactivée. |
