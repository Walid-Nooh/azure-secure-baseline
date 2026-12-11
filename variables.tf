variable "resource_group_name" {
  description = "Name of the resource group that holds the baseline"
  type        = string
  default     = "rg-secure-baseline"
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "uksouth"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "app_subnet_prefix" {
  description = "Address range for the app subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "mgmt_subnet_prefix" {
  description = "Address range for the management subnet. Also the only source allowed to SSH into the app subnet"
  type        = string
  default     = "10.0.2.0/24"
}
