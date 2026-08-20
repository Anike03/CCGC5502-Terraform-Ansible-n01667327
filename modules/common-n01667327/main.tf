resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.name_prefix}-${var.humber_id}-LAW"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_recovery_services_vault" "rsv" {
  name                = "rsv-${var.name_prefix}-${var.humber_id}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_storage_account" "storage" {
  name                     = lower("st${var.name_prefix}${replace(var.humber_id, "n", "")}")
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}
