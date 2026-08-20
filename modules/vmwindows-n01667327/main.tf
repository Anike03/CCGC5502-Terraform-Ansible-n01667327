resource "azurerm_availability_set" "windows_avset" {
  name                         = "${var.name_prefix}-${var.humber_id}-windows-avset"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  platform_fault_domain_count  = 2
  platform_update_domain_count = 5
  managed                      = true
  tags                         = var.tags
}

resource "azurerm_public_ip" "windows_pip" {
  count               = length(var.windows_vm_names)
  name                = "${var.windows_vm_names[count.index]}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = lower("dns-${var.name_prefix}-win${count.index + 1}-${var.humber_id}")
  tags                = var.tags
}

resource "azurerm_network_interface" "windows_nic" {
  count               = length(var.windows_vm_names)
  name                = "${var.windows_vm_names[count.index]}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.windows_pip[count.index].id
  }
}

resource "azurerm_windows_virtual_machine" "windows_vm" {
  count                 = length(var.windows_vm_names)
  name                  = var.windows_vm_names[count.index]
  computer_name         = var.windows_vm_names[count.index]
  location              = var.location
  resource_group_name   = var.resource_group_name
  size                  = "Standard_D2s_v3"
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  availability_set_id   = azurerm_availability_set.windows_avset.id
  network_interface_ids = [azurerm_network_interface.windows_nic[count.index].id]
  tags                  = var.tags

  os_disk {
    name                 = "${var.windows_vm_names[count.index]}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2016-Datacenter"
    version   = "latest"
  }

  boot_diagnostics {
    storage_account_uri = var.boot_diag_storage_uri
  }
}

resource "azurerm_virtual_machine_extension" "antimalware" {
  count                      = length(var.windows_vm_names)
  name                       = "${var.windows_vm_names[count.index]}-antimalware"
  virtual_machine_id         = azurerm_windows_virtual_machine.windows_vm[count.index].id
  publisher                  = "Microsoft.Azure.Security"
  type                       = "IaaSAntimalware"
  type_handler_version       = "1.3"
  auto_upgrade_minor_version = true
  tags                       = var.tags

  settings = jsonencode({
    AntimalwareEnabled        = true
    RealtimeProtectionEnabled = true
    ScheduledScanSettings = {
      isEnabled = true
      day       = 7
      time      = 120
      scanType  = "Quick"
    }
  })
}
