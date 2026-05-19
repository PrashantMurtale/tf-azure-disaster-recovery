variable "vnet_name" {
  description = "Name of the Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "address_space" {
  description = "Address space for the VNet"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnets" {
  description = "List of subnet configurations"
  type = list(object({
    name           = string
    address_prefix = string
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }))
  }))
  default = []
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "create_nsg" {
  description = "Whether to create a Network Security Group"
  type        = bool
  default     = true
}

variable "allow_ssh" {
  description = "Whether to allow SSH access"
  type        = bool
  default     = false
}

variable "ssh_source_address" {
  description = "Source address prefix for SSH access"
  type        = string
  default     = "*"
}

variable "default_tags" {
  description = "Default tags to apply"
  type        = map(string)
  default     = {}
}
