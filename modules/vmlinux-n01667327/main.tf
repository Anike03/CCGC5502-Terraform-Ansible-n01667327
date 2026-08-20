resource "azurerm_availability_set" "linux_avset" {
  name                         = "${var.name_prefix}-${var.humber_id}-linux-avset"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  platform_fault_domain_count  = 2
  platform_update_domain_count = 5
  managed                      = true
  tags                         = var.tags
}

resource "azurerm_public_ip" "linux_pip" {
  for_each            = var.linux_vm_names
  name                = "${each.value}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = lower("dns-${var.name_prefix}-${each.key}-${var.humber_id}")
  tags                = var.tags
}

resource "azurerm_network_interface" "linux_nic" {
  for_each            = var.linux_vm_names
  name                = "${each.value}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.linux_pip[each.key].id
  }
}

resource "azurerm_linux_virtual_machine" "linux_vm" {
  for_each                        = var.linux_vm_names
  name                            = each.value
  computer_name                   = each.value
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = "Standard_D2s_v3"
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  availability_set_id             = azurerm_availability_set.linux_avset.id
  network_interface_ids           = [azurerm_network_interface.linux_nic[each.key].id]
  tags                            = var.tags

  os_disk {
    name                 = "${each.value}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "8-LVM"
    version   = "8.10.2026061712"
  }

  boot_diagnostics {
    storage_account_uri = var.boot_diag_storage_uri
  }
}

resource "azurerm_virtual_machine_extension" "network_watcher_linux" {
  for_each                   = var.linux_vm_names
  name                       = "${each.value}-networkwatcher"
  virtual_machine_id         = azurerm_linux_virtual_machine.linux_vm[each.key].id
  publisher                  = "Microsoft.Azure.NetworkWatcher"
  type                       = "NetworkWatcherAgentLinux"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}

resource "azurerm_virtual_machine_extension" "azure_monitor_linux" {
  depends_on                 = [azurerm_virtual_machine_extension.network_watcher_linux]
  for_each                   = var.linux_vm_names
  name                       = "${each.value}-azuremonitor"
  virtual_machine_id         = azurerm_linux_virtual_machine.linux_vm[each.key].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}
