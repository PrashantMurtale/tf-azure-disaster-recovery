# ──────────────────────────────────────────────────────────────
# Module: AKS
# Creates Azure Kubernetes Service cluster with autoscaling
# ──────────────────────────────────────────────────────────────

resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name                = "system"
    vm_size             = var.node_vm_size
    auto_scaling_enabled = var.enable_auto_scaling
    min_count           = var.enable_auto_scaling ? var.min_node_count : null
    max_count           = var.enable_auto_scaling ? var.max_node_count : null
    node_count          = var.enable_auto_scaling ? null : var.node_count
    vnet_subnet_id      = var.subnet_id
    os_disk_size_gb     = var.os_disk_size_gb
    os_disk_type        = "Managed"

    node_labels = {
      "environment" = var.environment
      "managed-by"  = "terraform"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = var.network_plugin
    network_policy    = var.network_policy
    load_balancer_sku = "standard"
    service_cidr      = var.service_cidr
    dns_service_ip    = var.dns_service_ip
  }

  dynamic "oms_agent" {
    for_each = var.log_analytics_workspace_id != null ? [1] : []
    content {
      log_analytics_workspace_id = var.log_analytics_workspace_id
    }
  }

  tags = merge(var.default_tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })

  lifecycle {
    ignore_changes = [
      default_node_pool[0].node_count,
    ]
  }
}
