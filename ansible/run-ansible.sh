#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "=================================================="
echo "CCGC 5502 Terraform -> Ansible Integration"
echo "=================================================="

mkdir -p keys generated

cat > inventory.ini <<INVENTORY
[linux]
vm1 ansible_host=${VM1_IP} node_fqdn=${VM1_FQDN}
vm2 ansible_host=${VM2_IP} node_fqdn=${VM2_FQDN}
vm3 ansible_host=${VM3_IP} node_fqdn=${VM3_FQDN}

[linux:vars]
ansible_user=${ADMIN_USERNAME}
ansible_password=${ADMIN_PASSWORD}
ansible_become_password=${ADMIN_PASSWORD}
ansible_connection=ssh
ansible_python_interpreter=/usr/bin/python3
INVENTORY

chmod 600 inventory.ini

wait_for_ssh() {
    local host="$1"

    echo "Waiting for SSH on ${host}..."

    for attempt in $(seq 1 60); do
        if timeout 3 bash -c "</dev/tcp/${host}/22" 2>/dev/null; then
            echo "SSH is available on ${host}"
            return 0
        fi

        sleep 10
    done

    echo "ERROR: SSH did not become available on ${host}" >&2
    return 1
}

wait_for_ssh "${VM1_IP}"
wait_for_ssh "${VM2_IP}"
wait_for_ssh "${VM3_IP}"

echo "Running Ansible connectivity test..."

ansible linux -m ping

echo "Running CCGC 5502 Ansible playbook..."

ansible-playbook n01667327-playbook.yml

echo "=================================================="
echo "Ansible configuration completed successfully"
echo "=================================================="
