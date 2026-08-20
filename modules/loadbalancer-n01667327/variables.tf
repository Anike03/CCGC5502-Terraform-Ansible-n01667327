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

variable "linux_nic_ids" {
  type = list(string)
}

variable "tags" {
  type = map(string)
}
