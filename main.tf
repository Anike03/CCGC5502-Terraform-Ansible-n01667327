variable "location" {
  description = "Azure region for all assignment resources."
  type        = string
  default     = "canadacentral"
}

variable "humber_id" {
  description = "Student Humber ID."
  type        = string
  default     = "n01667327"
}

variable "name_prefix" {
  description = "Last four digits of Humber ID used as assignment prefix."
  type        = string
  default     = "7327"
}

variable "admin_username" {
  description = "Admin username for Linux and Windows VMs."
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for VMs and PostgreSQL."
  type        = string
  sensitive   = true
  default     = "Humber@123456789"
}

locals {
  common_tags = {
    Project        = "CCGC 5502 Automation Project"
    Name           = "aniket.sharma"
    ExpirationDate = "2027-12-31"
    Environment    = "Lab"
  }

  resource_group_name = "${var.name_prefix}-${var.humber_id}-RG"

  linux_vm_names = {
    linux1 = "${var.name_prefix}-linux1"
    linux2 = "${var.name_prefix}-linux2"
    linux3 = "${var.name_prefix}-linux3"
  }

  windows_vm_names = [
    "${var.name_prefix}-win1"
  ]
}

module "rgroup" {
  source              = "./modules/rgroup-n01667327"
  resource_group_name = local.resource_group_name
  location            = var.location
  tags                = local.common_tags
}

module "network" {
  source              = "./modules/network-n01667327"
  resource_group_name = module.rgroup.resource_group_name
  location            = var.location
  name_prefix         = var.name_prefix
  humber_id           = var.humber_id
  tags                = local.common_tags
}

module "common" {
  source              = "./modules/common-n01667327"
  resource_group_name = module.rgroup.resource_group_name
  location            = var.location
  name_prefix         = var.name_prefix
  humber_id           = var.humber_id
  tags                = local.common_tags
}

module "vmlinux" {
  source                = "./modules/vmlinux-n01667327"
  resource_group_name   = module.rgroup.resource_group_name
  location              = var.location
  name_prefix           = var.name_prefix
  humber_id             = var.humber_id
  subnet_id             = module.network.subnet_id
  linux_vm_names        = local.linux_vm_names
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  boot_diag_storage_uri = module.common.boot_diag_storage_uri
  tags                  = local.common_tags
}

module "vmwindows" {
  source                = "./modules/vmwindows-n01667327"
  resource_group_name   = module.rgroup.resource_group_name
  location              = var.location
  name_prefix           = var.name_prefix
  humber_id             = var.humber_id
  subnet_id             = module.network.subnet_id
  windows_vm_names      = local.windows_vm_names
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  boot_diag_storage_uri = module.common.boot_diag_storage_uri
  tags                  = local.common_tags
}

module "datadisk" {
  source              = "./modules/datadisk-n01667327"
  resource_group_name = module.rgroup.resource_group_name
  location            = var.location
  name_prefix         = var.name_prefix
  humber_id           = var.humber_id
  vm_ids              = concat(module.vmlinux.linux_vm_ids, module.vmwindows.windows_vm_ids)
  tags                = local.common_tags
}

module "loadbalancer" {
  source              = "./modules/loadbalancer-n01667327"
  resource_group_name = module.rgroup.resource_group_name
  location            = var.location
  name_prefix         = var.name_prefix
  humber_id           = var.humber_id
  linux_nic_ids       = module.vmlinux.linux_nic_ids
  tags                = local.common_tags
}

module "database" {
  source              = "./modules/database-n01667327"
  resource_group_name = module.rgroup.resource_group_name
  location            = var.location
  name_prefix         = var.name_prefix
  humber_id           = var.humber_id
  admin_username      = "pgadminuser"
  admin_password      = var.admin_password
  tags                = local.common_tags
}
