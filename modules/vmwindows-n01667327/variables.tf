variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "humber_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "windows_vm_names" {
  type = list(string)
}

variable "admin_username" {
  type = string
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "boot_diag_storage_uri" {
  type = string
}

variable "tags" {
  type = map(string)
}
