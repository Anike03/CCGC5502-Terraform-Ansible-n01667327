output "linux_hostnames" {
  value = { for key, vm in azurerm_linux_virtual_machine.linux_vm : key => vm.computer_name }
}

output "linux_fqdns" {
  value = { for key, pip in azurerm_public_ip.linux_pip : key => pip.fqdn }
}

output "linux_private_ip_addresses" {
  value = { for key, nic in azurerm_network_interface.linux_nic : key => nic.private_ip_address }
}

output "linux_public_ip_addresses" {
  value = { for key, pip in azurerm_public_ip.linux_pip : key => pip.ip_address }
}

output "linux_vm_ids" {
  value = [for vm in azurerm_linux_virtual_machine.linux_vm : vm.id]

  depends_on = [
    azurerm_virtual_machine_extension.azure_monitor_linux
  ]
}

output "linux_nic_ids" {
  value = [for nic in azurerm_network_interface.linux_nic : nic.id]
}
