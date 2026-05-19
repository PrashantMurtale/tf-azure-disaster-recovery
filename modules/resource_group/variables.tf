variable "name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for the resource group"
  type        = string
  default     = "centralindia"
}

variable "environment" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}

variable "default_tags" {
  description = "Default tags to apply to the resource group"
  type        = map(string)
  default     = {}
}
