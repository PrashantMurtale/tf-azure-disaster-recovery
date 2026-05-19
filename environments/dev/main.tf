# ──────────────────────────────────────────────────────────────
# Environment: Dev
# Development environment configuration
# ──────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.85"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "stterraformstatepm"
    container_name       = "tfstate"
    key                  = "dev/terraform.tfstate"
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

# ── Local Variables ──
locals {
  environment = "dev"
  project     = "insurance-ai"
  location    = var.location

  default_tags = {
    Project     = local.project
    Environment = local.environment
    ManagedBy   = "Terraform"
    CostCenter  = "development"
  }
}

# ── Resource Group ──
module "resource_group" {
  source = "../../modules/resource_group"

  name         = "rg-${local.project}-${local.environment}"
  location     = local.location
  environment  = local.environment
  default_tags = local.default_tags
}

# ── Networking ──
module "networking" {
  source = "../../modules/networking"

  vnet_name           = "vnet-${local.project}-${local.environment}"
  location            = local.location
  resource_group_name = module.resource_group.name
  address_space       = ["10.0.0.0/16"]
  environment         = local.environment
  default_tags        = local.default_tags

  subnets = [
    {
      name           = "snet-aks"
      address_prefix = "10.0.1.0/24"
    },
    {
      name           = "snet-vms"
      address_prefix = "10.0.2.0/24"
    },
    {
      name           = "snet-data"
      address_prefix = "10.0.3.0/24"
    }
  ]

  create_nsg = true
  allow_ssh  = true
}

# ── Storage ──
module "storage" {
  source = "../../modules/storage"

  storage_account_name = "st${local.project}${local.environment}"
  resource_group_name  = module.resource_group.name
  location             = local.location
  environment          = local.environment
  default_tags         = local.default_tags
  replication_type     = "LRS"
  containers           = ["data", "backups", "logs"]
}

# ── AKS Cluster ──
module "aks" {
  source = "../../modules/aks"

  cluster_name        = "aks-${local.project}-${local.environment}"
  location            = local.location
  resource_group_name = module.resource_group.name
  dns_prefix          = "${local.project}-${local.environment}"
  environment         = local.environment
  default_tags        = local.default_tags

  # Cost-optimized for dev
  node_vm_size        = "Standard_D2as_v5"
  enable_auto_scaling = true
  min_node_count      = 1
  max_node_count      = 2
  subnet_id           = module.networking.subnet_ids["snet-aks"]
}
