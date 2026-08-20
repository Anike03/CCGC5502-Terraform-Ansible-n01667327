locals {
  ansible_linux_keys = sort(keys(var.linux_vm_names))
}

resource "null_resource" "linux_hostname_check" {
  depends_on = [
    azurerm_linux_virtual_machine.linux_vm,
    azurerm_virtual_machine_extension.network_watcher_linux,
    azurerm_virtual_machine_extension.azure_monitor_linux
  ]

  triggers = {
    vm_ids = join(",", [
      for key in local.ansible_linux_keys :
      azurerm_linux_virtual_machine.linux_vm[key].id
    ])

    playbook_checksum = filesha256(
      "${path.root}/ansible/n01667327-playbook.yml"
    )

    runner_checksum = filesha256(
      "${path.root}/ansible/run-ansible.sh"
    )

    webserver_tasks_checksum = filesha256(
      "${path.root}/ansible/roles/webserver-n01667327/tasks/main.yml"
    )
  }

  provisioner "local-exec" {
    working_dir = path.root

    environment = {
      VM1_IP         = azurerm_public_ip.linux_pip[local.ansible_linux_keys[0]].ip_address
      VM1_FQDN       = azurerm_public_ip.linux_pip[local.ansible_linux_keys[0]].fqdn
      VM2_IP         = azurerm_public_ip.linux_pip[local.ansible_linux_keys[1]].ip_address
      VM2_FQDN       = azurerm_public_ip.linux_pip[local.ansible_linux_keys[1]].fqdn
      VM3_IP         = azurerm_public_ip.linux_pip[local.ansible_linux_keys[2]].ip_address
      VM3_FQDN       = azurerm_public_ip.linux_pip[local.ansible_linux_keys[2]].fqdn
      ADMIN_USERNAME = var.admin_username
      ADMIN_PASSWORD = var.admin_password
    }

    command = "bash ${path.root}/ansible/run-ansible.sh"
  }
}
