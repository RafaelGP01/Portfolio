# Projet 7 : infrastructure réseau de la Maison des Ligues (M2L)

[← Retour au portfolio](../../README.md)

## Contexte

| | |
|---|---|
| **École** | EFREI, BTS SIO 2e année, cours d'administration des systèmes et des réseaux |
| **Période** | Septembre à décembre 2026 |
| **Organisation** | Projet de groupe (4 étudiants) |
| **Mon rôle** | Proxmox, pare-feu pfSense, VPN WireGuard, étendue DHCP VoIP, Nextcloud, serveur de base de données et serveur FTP, puis la documentation de ces parties |

La Maison des Ligues (M2L) accueille des ligues sportives. Elle met à leur disposition un réseau, des serveurs partagés (annuaire, DHCP, DNS, gestion de parc, supervision, partage de fichiers, téléphonie) et un accès Internet sécurisé. Chaque ligue a son propre sous-réseau et le cahier des charges prévoit jusqu'à 32 ligues.

## Objectif

Monter l'infrastructure de la M2L sur un hyperviseur en respectant le cahier des charges et le plan d'adressage : un réseau pour la M2L, un réseau pour les ligues, deux DMZ et un pare-feu entre ces zones et Internet.

Les règles de filtrage imposées :
- les réseaux de la M2L et des ligues accèdent à Internet et aux DMZ ;
- depuis Internet on n'atteint que la DMZ (site vitrine et FTP), jamais les réseaux internes ;
- les ligues 10 et 11 et les ligues 11 et 12 communiquent entre elles, mais pas la 10 et la 12 ;
- tout trafic ICMP venant d'Internet est interdit.

## Environnement technique

Proxmox VE, pfSense 2.7.2, Debian 13, Windows Server, domaine `M2L.local`, réseau général `172.16.0.0/16`. Le plan d'adressage du 29/09/2026 sert de référence pour toutes les adresses.

| Zone | Réseau | Serveurs |
|---|---|---|
| VLAN 2 INFORMATIQUE | 172.16.2.224/27 | AD1 et AD2 (AD, DNS, DHCP), Asterisk, GLPI, Zabbix, Nextcloud, WEB1 et WEB2, Grafana |
| VLAN 5 VOIP | 172.16.5.0/24 | téléphones IP |
| VLAN 10, 11 et 12 | 172.16.10.0/24 à 172.16.12.0/24 | postes des ligues Karaté, Athlé et Yoga |
| VLAN 13 et 14 | 172.16.13.0/24 et 172.16.14.0/24 | Wi-Fi invité et permanent |
| VLAN 99 GESTION | 172.16.99.16/28 | accès aux équipements réseau |
| DMZ publique | 192.168.0.0/29 | M2L-FTP (192.168.0.2) |
| DMZ privée | 192.168.1.0/29 | M2L-TFTP (192.168.1.1), M2L-SGBD (192.168.1.2) |
| Interconnexion | 10.10.20.0/29 | pfSense (.1) et routeur LIGUES (.2) |
| VPN (ajout) | 10.10.40.0/28 | clients WireGuard |

![Schéma de l'infrastructure M2L](schema/architecture-reseau-m2l.png)

En bleu sur le schéma : les parties que j'ai réalisées. En gris : celles du reste du groupe.

## Ce que j'ai réalisé

1. **Proxmox** : un bridge par zone reliée au pare-feu (`vmbr2` WAN, `vmbr0` LAN, `vmbr4` DMZ publique, `vmbr3` DMZ privée). Une VM branchée sur une DMZ ne voit que cette DMZ et tout le trafic entre deux zones passe par le pfSense. Création des VM Debian 13 des serveurs.
2. **Pare-feu pfSense** : installation, quatre interfaces (WAN en DHCP, LAN `10.10.20.1/29`, DMZ publique `192.168.0.6/29`, DMZ privée `192.168.1.6/29`), passerelle vers le routeur LIGUES et routes statiques vers `172.16.0.0/16` et `10.10.30.0/29`, alias `M2L_INFRA`, règles LAN et DMZ, NAT du FTP (port 21 et ports passifs 50000 à 50100).
3. **VPN WireGuard** : ce n'était pas demandé, c'est un ajout du groupe. Le tunnel `tun_wg0` en `10.10.40.1/28` sur le port UDP 51820 permet aux administrateurs de joindre l'infrastructure depuis l'extérieur sans exposer les services internes. Le réseau ne chevauche aucun réseau du plan.
4. **DHCP VoIP** : étendue `VLAN5-VOIP` de 172.16.5.1 à 172.16.5.60 sur Windows Server, passerelle 172.16.5.254, DNS des deux AD, domaine `M2L.local`. Le haut du réseau reste libre pour les adresses fixes comme l'impose le cahier des charges.
5. **Nextcloud** : installation manuelle sur M2L-NEXTCLOUD (172.16.2.249) avec Apache, PHP 8.4, MariaDB et Redis. Archive vérifiée par somme de contrôle, données placées dans `/var/nextcloud-data` hors du dossier web, base et utilisateur dédiés. Version installée : Nextcloud Hub 26 (35.0.2).
6. **Serveur de base de données** : M2L-SGBD (192.168.1.2) dans la DMZ privée sous Debian 13 et MariaDB 11.8. Partitionnement qui sépare `/var` et `/srv`, installation sans interface graphique, écoute limitée à l'adresse du serveur. Aucune redirection depuis Internet.
7. **Serveur FTP** : M2L-FTP (192.168.0.2) dans la DMZ publique avec vsftpd 3.0.5. Plage de ports passifs alignée sur le NAT du pfSense, grande partition `/home` pour les comptes FTP.
8. **Documentation** : un PDF par outil, étape par étape, avec les captures.

Le reste du groupe a réalisé l'Active Directory, les autres étendues DHCP et leur basculement, les routeurs et commutateurs Cisco (HSRP, 802.1Q, spanning-tree, SSH), le Wi-Fi, GLPI, Zabbix, Grafana, Asterisk, les serveurs web, le TFTP et l'IDS Snort.

## Tests et preuves

| Test | Résultat |
|---|---|
| Console pfSense : adresses des quatre interfaces | Conformes au plan d'adressage |
| Statut du tunnel WireGuard | `tun_wg0` actif en 10.10.40.1/28 sur le port 51820 |
| Ping et ports du SGBD depuis le pfSense | 0 % de perte, MariaDB (3306) et SSH (22) ouverts |
| Ping, ports et bannière du FTP depuis le pfSense | 0 % de perte, ports 21 et 22 ouverts, bannière `220 (vsFTPd 3.0.5)` |
| Ping du pfSense depuis la DMZ publique | Bloqué, comme prévu par les règles (seul le DNS est autorisé) |
| Page d'administration de Nextcloud | Version 35.0.2 affichée |

**Tunnel WireGuard actif sur le pfSense**

![Statut WireGuard](docs/screenshots/wireguard-tunnel-actif.png)

**Le serveur de base de données répond sur les ports 3306 et 22**

![Test des ports du SGBD](docs/screenshots/sgbd-test-ports.png)

**Le serveur FTP répond avec sa bannière vsFTPd**

![Test du serveur FTP](docs/screenshots/ftp-test-banniere.png)

Documents complets :
- [README de la documentation (PDF)](docs/00-README.pdf)
- [Proxmox : bridges et VM (PDF)](docs/01-Proxmox.pdf)
- [pfSense : interfaces, routage, règles et NAT (PDF)](docs/02-pfSense.pdf)
- [VPN WireGuard (PDF)](docs/03-VPN-WireGuard.pdf)
- [DHCP : étendue VoIP (PDF)](docs/04-DHCP-etendue-VoIP.pdf)
- [Nextcloud (PDF)](docs/05-Nextcloud.pdf)
- [SGBD MariaDB (PDF)](docs/06-SGBD-MariaDB.pdf)
- [FTP vsftpd (PDF)](docs/07-FTP-vsftpd.pdf)
- [Schéma (SVG)](schema/architecture-reseau-m2l.svg)

## Compétences mobilisées

- **Gérer le patrimoine informatique** : respect du plan d'adressage, nommage des serveurs et des VM, documentation de chaque configuration.
- **Travailler en mode projet** : répartition des tâches dans un groupe de quatre, suivi du cahier des charges et de ses mises à jour, documentation commune.
- **Mettre à disposition des utilisateurs un service informatique** : déploiement et tests du pare-feu, du VPN, du DHCP, de Nextcloud, de la base de données et du FTP.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Les VLAN ne sont pas branchés directement sur le pfSense : sans route il ne sait pas où renvoyer les réponses. | Passerelle `GW_LIGUES` vers le routeur LIGUES (10.10.20.2) et routes statiques vers `172.16.0.0/16` et `10.10.30.0/29`. |
| Le WAN de la maquette est lui-même sur un réseau privé : l'option « Block RFC1918 » bloquait le NAT du FTP et le VPN. | Option décochée sur le WAN, « Block bogon networks » laissé actif. |
| En mode passif, vsftpd annonce son adresse privée que le client externe ne peut pas joindre. | `pasv_address` réglé sur l'adresse WAN du pfSense et plage passive identique à celle du NAT. |
| Nextcloud ne peut pas utiliser le compte root de MariaDB, qui s'authentifie par socket sous Debian. | Base et utilisateur dédiés à Nextcloud. |
| Le cahier des charges contenait des coquilles (VLAN 99, VoIP, passerelle de la DMZ privée). | Plan d'adressage corrigé et daté du 29/09/2026, utilisé comme seule référence par le groupe. |
