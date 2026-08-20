output "data_disk_names" {
  value = azurerm_managed_disk.data_disk[*].name
}
