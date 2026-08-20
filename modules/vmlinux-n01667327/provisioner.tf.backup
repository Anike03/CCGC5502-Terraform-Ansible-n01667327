resource "null_resource" "linux_hostname_check" {
  depends_on = [
    azurerm_linux_virtual_machine.linux_vm
  ]

  triggers = {
    vm_ids = join(",", [for vm in azurerm_linux_virtual_machine.linux_vm : vm.id])
  }

  connection {
    type     = "ssh"
    host     = values(azurerm_public_ip.linux_pip)[0].ip_address
    user     = var.admin_username
    password = var.admin_password
    timeout  = "5m"
  }

  provisioner "remote-exec" {
    inline = concat(
      [
        "echo 'Connected Linux VM hostname:'",
        "hostname",
        "echo 'All provisioned Linux VM hostnames:'"
      ],
      [for name in values(var.linux_vm_names) : "echo '${name}'"]
    )
  }
}
