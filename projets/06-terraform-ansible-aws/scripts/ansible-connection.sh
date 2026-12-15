#!/bin/bash

set -euo pipefail

INVENTORY="ansible/hosts.ini"

retrieve_ip_from_terraform() {
    terraform -chdir=terraform output "$1" | jq -r "."
}

# l'ip est lue avant d'écrire, pour ne pas écraser l'inventaire si terraform échoue
create_inventory() {
    local ip
    ip="$(retrieve_ip_from_terraform "$1")"
    echo "[app]" > "$INVENTORY"
    echo "$ip ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/terraform" >> "$INVENTORY"
}

create_inventory "$1"
