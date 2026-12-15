# Projet 1 : architecture réseau Cisco

[← Retour au portfolio](../../README.md)

## Contexte

| | |
|---|---|
| **École** | MyDigitalSchool, BTS SIO 1re année |
| **Période** | Novembre 2025 |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Conception du réseau, configuration des équipements et des services |

## Objectif

Concevoir sous Cisco Packet Tracer le réseau d'une petite entreprise avec un VLAN par service. Les postes doivent recevoir leur adresse IP automatiquement et pouvoir joindre les serveurs internes.

## Environnement technique

- Cisco Packet Tracer 8.2
- Switch de niveau 3 Cisco 3650-24PS
- Routeur Cisco ISR4331
- Un serveur DHCP et DNS, un serveur web
- 4 postes clients

### Plan d'adressage

| VLAN | Usage | Réseau | Passerelle |
|---|---|---|---|
| 20 | IT | 192.168.20.0/24 | 192.168.20.254 |
| 21 | Marketing | 192.168.21.0/24 | 192.168.21.254 |
| 22 | Direction | 192.168.22.0/24 | 192.168.22.254 |
| 30 | Serveur web (192.168.30.3) | 192.168.30.0/24 | 192.168.30.254 |
| 31 | Serveur DHCP et DNS (192.168.31.3) | 192.168.31.0/24 | 192.168.31.254 |
| 99 | Invités (prévu) | 192.168.99.0/24 | 192.168.99.254 |

## Ce que j'ai réalisé

1. **Création des VLAN** sur le switch : [vlans.config](topology/switch/multilayer-switch/interfaces/vlans.config)
2. **Affectation des ports** des postes à leur VLAN en mode accès : [access.config](topology/switch/multilayer-switch/interfaces/access.config)
3. **Liaison trunk** entre le switch et le routeur sur le port Gi1/0/24 : [trunk.config](topology/switch/multilayer-switch/interfaces/trunk.config)
4. **Routage inter-VLAN** sur le routeur avec une sous-interface par VLAN (router-on-a-stick) : [subinterfaces.config](topology/routers/router-ent/subinterfaces.config)
5. **Service DHCP** avec une plage d'adresses par VLAN, et le relais DHCP configuré sur chaque sous-interface.
6. **Service web** sur un serveur placé dans son propre VLAN.

## Tests et preuves

- Maquette complète à ouvrir dans Packet Tracer : [topology.pkt](docs/diagrams/topology.pkt)
- Schéma modifiable : [topology.drawio](docs/diagrams/topology.drawio)

![Schéma de la topologie réseau](docs/diagrams/topology.png)

> Sur ce schéma, les étiquettes des deux serveurs internes sont inversées. Le plan d'adressage ci-dessus et la maquette sont corrects : le DHCP et le DNS sont en 192.168.31.3, le serveur web en 192.168.30.3. La partie Internet du schéma n'est pas configurée dans la maquette.

## Compétences mobilisées

- **Gérer le patrimoine informatique** : recensement des équipements et plan d'adressage par service.
- **Mettre à disposition des utilisateurs un service informatique** : déploiement des services DHCP, DNS et web pour les postes.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Le serveur DHCP est dans le VLAN 31 alors que les postes sont dans les VLAN 20, 21 et 22. Les demandes DHCP sont des broadcasts et ne passent pas d'un VLAN à l'autre. | Ajout de `ip helper-address 192.168.31.3` sur chaque sous-interface pour relayer les demandes vers le serveur. |
| Un seul lien physique entre le switch et le routeur pour faire passer tous les VLAN. | Port en mode trunk et une sous-interface par VLAN avec l'encapsulation 802.1Q. |
