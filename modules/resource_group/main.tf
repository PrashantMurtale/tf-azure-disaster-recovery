# ──────────────────────────────────────────────────────────────
# Module: Resource Group
# Creates and manages Azure Resource Groups
# ──────────────────────────────────────────────────────────────

resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location

  tags = merge(var.default_tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })

  lifecycle {
    prevent_destroy = false
  }
}
