output "database_server_name" {
  value = azurerm_postgresql_flexible_server.pg_server.name
}

output "database_name" {
  value = azurerm_postgresql_flexible_server_database.pg_database.name
}
