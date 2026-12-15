# Projet 6 : déploiement AWS avec Terraform et Ansible

[← Retour au portfolio](../../README.md)

<img src="docs/png/aws.png" alt="Logo AWS" width="150"> <img src="docs/png/terraform.png" alt="Logo Terraform" width="150">

## Contexte

| | |
|---|---|
| **École** | MyDigitalSchool, BTS SIO 1re année |
| **Période** | Mars 2026 |
| **Organisation** | Projet réalisé seul |
| **Mon rôle** | Écriture du code Terraform, des scripts et du playbook Ansible |

## Objectif

Créer un serveur sur AWS à partir de code (Infrastructure as Code) au lieu de passer par la console web, puis le joindre avec Ansible.

## Environnement technique

- Poste macOS
- AWS, région Paris (`eu-west-3`) : instance EC2 `t2.micro` sous Ubuntu 24.04
- Terraform avec le provider AWS 5.x
- Ansible, Bash, Makefile et jq

## Ce que j'ai réalisé

1. **Description de l'infrastructure** dans [main.tf](terraform/main.tf) : groupe de sécurité, sous-réseau, clé SSH et instance EC2.
2. **Variables** regroupées dans [variables.tf](terraform/variables.tf) pour ne pas répéter les valeurs.
3. **Récupération de l'adresse IP** de l'instance avec [outputs.tf](terraform/outputs.tf).
4. **Génération de l'inventaire Ansible** à partir de cette adresse avec un [script Bash](scripts/ansible-connection.sh).
5. **Playbook de vérification** qui contrôle qu'Ansible arrive à joindre le serveur : [playbook.yaml](ansible/playbook.yaml).
6. **Makefile** pour lancer chaque étape avec une commande courte.

| Commande | Action |
|---|---|
| `make format` | Met en forme et valide le code Terraform |
| `make apply` | Crée l'infrastructure sur AWS |
| `make ansible-connection` | Génère l'inventaire Ansible |
| `make play` | Lance le playbook |

Les commandes se lancent depuis ce dossier. Avant la première utilisation, il faut initialiser Terraform avec `terraform -chdir=terraform init`.

Les identifiants AWS se configurent avec `aws configure` et ne sont jamais dans le code. L'inventaire réel n'est pas publié car il contient l'adresse IP publique du serveur. Un modèle est fourni : [hosts.ini.example](ansible/hosts.ini.example).

## Tests et preuves

- Validation du code avec `terraform validate`
- Création de l'instance et affichage de son adresse IP avec `terraform output`
- Connexion au serveur en SSH avec la clé
- Exécution du playbook et réponse au module `ping` d'Ansible

Les preuves sont le code et les scripts de ce dossier.

## Compétences mobilisées

- **Mettre à disposition des utilisateurs un service informatique** : déploiement automatisé d'un serveur et test de son accès.
- **Organiser son développement professionnel** : découverte du cloud et de l'Infrastructure as Code.

## Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| La règle du groupe de sécurité utilisait `http` comme protocole, ce qu'AWS n'accepte pas. | Utilisation de `tcp` avec le port 80. |
| La règle ICMP n'avait pas de ports définis. | Ajout de `from_port` et `to_port` à `-1`, ce qui autorise tous les types ICMP. |
| L'adresse IP publique change à chaque nouveau déploiement. | Script qui lit la sortie de Terraform et crée l'inventaire Ansible. |
| L'état Terraform contient des informations sensibles. | Fichiers `tfstate` exclus du dépôt avec le `.gitignore`. |

## Améliorations possibles

- Limiter le SSH à une adresse IP précise au lieu de l'ouvrir à tout Internet
- Installer et configurer un service avec Ansible
