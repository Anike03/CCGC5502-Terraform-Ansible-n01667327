output "resource_group_name" {
  value = module.rgroup.resource_group_name
}

output "virtual_network_name" {
  value = module.network.virtual_network_name
}

output "subnet_name" {
  value = module.network.subnet_name
}

output "log_analytics_workspace_name" {
  value = module.common.log_analytics_workspace_name
}

output "recovery_services_vault_name" {
  value = module.common.recovery_services_vault_name
}

output "storage_account_name" {
  value = module.common.storage_account_name
}

output "linux_hostnames" {
  value = module.vmlinux.linux_hostnames
}

output "linux_fqdns" {
  value = module.vmlinux.linux_fqdns
}

output "linux_private_ip_addresses" {
  value = module.vmlinux.linux_private_ip_addresses
}

output "linux_public_ip_addresses" {
  value = module.vmlinux.linux_public_ip_addresses
}

output "windows_hostnames" {
  value = module.vmwindows.windows_hostnames
}

output "windows_fqdns" {
  value = module.vmwindows.windows_fqdns
}

output "windows_private_ip_addresses" {
  value = module.vmwindows.windows_private_ip_addresses
}

output "windows_public_ip_addresses" {
  value = module.vmwindows.windows_public_ip_addresses
}

output "load_balancer_name" {
  value = module.loadbalancer.load_balancer_name
}

output "database_server_name" {
  value = module.database.database_server_name
}

output "database_name" {
  value = module.database.database_name
}

output "load_balancer_fqdn" {
  value = module.loadbalancer.load_balancer_fqdn
}

output "load_balancer_public_ip" {
  value = module.loadbalancer.load_balancer_public_ip
}
