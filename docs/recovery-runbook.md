# Disaster Recovery Runbook

## Overview

This runbook documents the step-by-step procedure for recovering Azure infrastructure when Terraform code and state files are lost.

---

## Phase 1: Discovery & Audit

### 1.1 Identify Existing Resources

```bash
# List all resource groups
az group list --output table

# List all resources in a resource group
az resource list --resource-group <RG_NAME> --output table

# Export ARM template (for reference)
az group export --name <RG_NAME> --output json > arm_export.json
```

### 1.2 Document Resource Dependencies

Create a dependency map:
- Which VMs are in which subnets?
- Which subnets are in which VNets?
- Which AKS cluster uses which subnet?
- Which storage accounts exist and their containers?

---

## Phase 2: Recovery with Terraformer

### 2.1 Install Terraformer

```bash
# Linux/macOS
brew install terraformer

# Or download from GitHub releases
curl -LO https://github.com/GoogleCloudPlatform/terraformer/releases/latest/download/terraformer-azure-linux-amd64
chmod +x terraformer-azure-linux-amd64
sudo mv terraformer-azure-linux-amd64 /usr/local/bin/terraformer
```

### 2.2 Run Terraformer Import

```bash
# Set Azure credentials
export ARM_SUBSCRIPTION_ID="your-subscription-id"
export ARM_CLIENT_ID="your-client-id"
export ARM_CLIENT_SECRET="your-client-secret"
export ARM_TENANT_ID="your-tenant-id"

# Import all resource types
terraformer import azure \
  --resources=resource_group,virtual_network,subnet,network_security_group,storage_account,virtual_machine,disk,network_interface,kubernetes_cluster \
  --resource-group <RG_NAME>
```

### 2.3 Review Generated Code

Terraformer creates a `generated/` directory with:
- `.tf` files for each resource type
- `terraform.tfstate` with imported state

Review and clean up the generated code before proceeding.

---

## Phase 3: Refactor to Modular Architecture

### 3.1 Create Module Structure

Move generated resources into the modular structure:
- `modules/resource_group/` — Resource Group management
- `modules/networking/` — VNets, Subnets, NSGs
- `modules/compute/` — VMs, NICs, Public IPs
- `modules/storage/` — Storage Accounts, Containers
- `modules/aks/` — AKS Cluster configuration

### 3.2 State Migration

After refactoring, use `terraform state mv` to move resources:

```bash
# Example: Move resource group from flat to module
terraform state mv \
  'azurerm_resource_group.example' \
  'module.resource_group.azurerm_resource_group.this'
```

Or use the bulk import script:

```powershell
.\scripts\import-resources.ps1 -Environment dev -SubscriptionId "xxxx"
```

---

## Phase 4: Remote Backend Migration

### 4.1 Provision Backend Storage

```powershell
.\scripts\setup-backend.ps1 \
  -ResourceGroupName "rg-terraform-state" \
  -StorageAccountName "stterraformstatepm" \
  -Location "centralindia"
```

### 4.2 Add Backend Configuration

Add to each environment's `main.tf`:

```hcl
backend "azurerm" {
  resource_group_name  = "rg-terraform-state"
  storage_account_name = "stterraformstatepm"
  container_name       = "tfstate"
  key                  = "<env>/terraform.tfstate"
}
```

### 4.3 Migrate State

```bash
terraform init -migrate-state
```

---

## Phase 5: Validation

### 5.1 Verify State Alignment

```bash
terraform plan
# Expected output: "No changes. Your infrastructure matches the configuration."
```

### 5.2 Enable CI/CD & Drift Detection

Push to GitHub and verify:
- PR-triggered plans work
- Merge-triggered apply works
- Drift detection runs on schedule

---

## Emergency Contacts

| Role | Contact |
|------|---------|
| Infrastructure Lead | prashantmurtale@gmail.com |
| Azure Support | https://portal.azure.com/#blade/Microsoft_Azure_Support |
