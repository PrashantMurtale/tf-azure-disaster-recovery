<div align="center">

# 🔄 Azure Infrastructure Disaster Recovery & IaC Automation

### Recovered 21+ Azure resources from complete IaC data loss — zero downtime

[![Terraform](https://img.shields.io/badge/Terraform-1.6+-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Azure-Cloud-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI/CD-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

<img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&weight=500&size=18&pause=1000&color=7B42BC&center=true&vCenter=true&width=500&lines=Disaster+Recovery+%E2%86%92+Modular+IaC;Terraformer+%E2%86%92+Enterprise+Architecture;Local+State+%E2%86%92+Remote+Backend;Manual+Ops+%E2%86%92+GitOps+CI%2FCD" alt="Typing SVG" />

---

[**📖 Overview**](#-overview) • [**🏗️ Architecture**](#%EF%B8%8F-architecture) • [**🚀 Quick Start**](#-quick-start) • [**📊 Results**](#-key-metrics)

</div>

---

## 📋 Overview

This project demonstrates a **real-world production disaster recovery** scenario: complete loss of Terraform code and state files for a live Azure environment. The solution involved reverse-engineering 21+ live resources back into declarative IaC, refactoring into enterprise-grade modular architecture, and implementing GitOps CI/CD with automated drift detection.

### The Problem

| Business Problem | Solution Implemented |
|---|---|
| Terraform code & state files permanently lost | Reverse-engineered live Azure infra using Terraformer |
| No backup of state file existed | Regenerated `.tf` + `.tfstate` from Azure API introspection |
| Flat, unstructured code isn't scalable | Refactored into modular architecture with environment isolation |
| Local state = single point of failure | Migrated to Azure Blob Storage remote backend (encrypted + locked) |
| Manual changes cause configuration drift | Designed CI/CD with automated drift detection every 6 hours |
| No deployment guardrails existed | Implemented GitOps with PR-based plan reviews & approval gates |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Repository                         │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────────┐    │
│  │ modules/    │  │ environments│  │ .github/workflows│    │
│  │ ├─ aks      │  │ ├─ dev/     │  │ ├─ plan.yml      │    │
│  │ ├─ compute  │  │ ├─ qa/      │  │ ├─ apply.yml     │    │
│  │ ├─ network  │  │ └─ prod/    │  │ └─ drift.yml     │    │
│  │ ├─ storage  │  │             │  │                   │    │
│  │ └─ rg       │  │             │  │                   │    │
│  └─────────────┘  └─────────────┘  └──────────────────┘    │
└───────────────────────────┬─────────────────────────────────┘
                            │
              ┌─────────────┼─────────────┐
              │             │             │
              ▼             ▼             ▼
     ┌──────────────┐ ┌──────────┐ ┌──────────────┐
     │ PR → Plan    │ │ Merge →  │ │ Cron →       │
     │ (Comment on  │ │ Apply    │ │ Drift Detect │
     │  PR with     │ │ (Gated)  │ │ (Auto Issue) │
     │  plan output)│ │          │ │              │
     └──────┬───────┘ └────┬─────┘ └──────┬───────┘
            │              │              │
            └──────────────┼──────────────┘
                           │
                           ▼
              ┌────────────────────────┐
              │   Azure Cloud          │
              │  ┌──────┐ ┌────────┐  │
              │  │ AKS  │ │ VMs    │  │
              │  └──────┘ └────────┘  │
              │  ┌──────┐ ┌────────┐  │
              │  │VNets │ │Storage │  │
              │  └──────┘ └────────┘  │
              │  ┌──────────────────┐ │
              │  │ Remote State     │ │
              │  │ (Blob Storage)   │ │
              │  └──────────────────┘ │
              └────────────────────────┘
```

---

## 📁 Project Structure

```
tf-azure-disaster-recovery/
├── 📂 modules/                    # Reusable Terraform modules
│   ├── 📂 aks/                    # Azure Kubernetes Service
│   ├── 📂 compute/                # Virtual Machines & NICs
│   ├── 📂 networking/             # VNets, Subnets, NSGs
│   ├── 📂 storage/                # Storage Accounts & Containers
│   └── 📂 resource_group/         # Resource Group management
├── 📂 environments/               # Environment-specific configs
│   ├── 📂 dev/                    # Development environment
│   ├── 📂 qa/                     # QA/Staging environment
│   └── 📂 prod/                   # Production environment
├── 📂 scripts/                    # Automation & recovery scripts
│   ├── 📄 import-resources.ps1    # Bulk resource import script
│   ├── 📄 setup-backend.ps1       # Remote backend provisioning
│   └── 📄 cost-optimization.ps1   # AKS cost optimization
├── 📂 .github/workflows/          # CI/CD pipelines
│   ├── 📄 terraform-plan.yml      # PR-triggered plan + comment
│   ├── 📄 terraform-apply.yml     # Merge-triggered apply (gated)
│   └── 📄 drift-detection.yml     # Scheduled drift detection
├── 📂 docs/                       # Documentation
│   └── 📄 recovery-runbook.md     # DR runbook & procedures
├── 📄 .gitignore
└── 📄 README.md
```

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🔄 **Disaster Recovery** | Full infrastructure recovery from complete IaC data loss using Terraformer |
| 📦 **Modular Architecture** | 5 reusable modules with clear separation of concerns |
| 🌍 **Multi-Environment** | Isolated dev/qa/prod with separate state files and configs |
| 🔒 **Remote State** | Azure Blob Storage backend with AES-256 encryption & state locking |
| 🚀 **GitOps CI/CD** | Automated plan on PR, gated apply on merge, PR comment integration |
| 🔍 **Drift Detection** | Scheduled every 6 hours with auto-issue creation on drift |
| 💰 **Cost Optimization** | AKS autoscaling, nightly scale-down CronJobs, service type optimization |
| 📜 **Import Scripts** | PowerShell automation for bulk `terraform import` operations |

---

## 🚀 Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.6
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) >= 2.50
- An Azure subscription with Contributor access

### 1. Clone & Configure

```bash
git clone https://github.com/PrashantMurtale/tf-azure-disaster-recovery.git
cd tf-azure-disaster-recovery

# Login to Azure
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### 2. Provision Remote Backend

```powershell
# Creates the storage account for Terraform remote state
./scripts/setup-backend.ps1 `
  -ResourceGroupName "rg-terraform-state" `
  -StorageAccountName "stterraformstate" `
  -Location "centralindia"
```

### 3. Deploy an Environment

```bash
cd environments/dev

# Initialize with remote backend
terraform init

# Review the plan
terraform plan -out=tfplan

# Apply changes
terraform apply tfplan
```

---

## 📊 Key Metrics

| Metric | Value |
|---|---|
| Resources recovered | **21+ Azure resources** |
| Resource types managed | **7** (RGs, VNets, Subnets, Storage, VMs, NICs, AKS) |
| Reusable modules | **5** Terraform modules |
| Environments supported | **3** (dev, qa, prod) |
| State files consolidated | **3 → 1** unified remote state |
| Drift detection frequency | **Every 6 hours** (automated) |
| Cost savings achieved | **~40%** (autoscaling + schedules) |
| Downtime during recovery | **Zero** |

---

## 🛠️ Technologies

```
IaC          →  Terraform, HCL, Terraformer, terraform import
Cloud        →  Azure (AKS, VMs, VNets, Storage, Blob, Resource Groups)
CI/CD        →  GitHub Actions, GitOps, PR Deployments, Approval Gates
Containers   →  Kubernetes (AKS), kubectl, CronJobs, Helm
Scripting    →  PowerShell, Bash
Practices    →  Drift Detection, Remote State, Modular IaC, Cost Optimization
```

---

## 🔄 Recovery Workflow

The disaster recovery process followed these phases:

```
Phase 1: Discovery        Phase 2: Recovery         Phase 3: Hardening
─────────────────         ──────────────────        ──────────────────
• Audit live Azure        • Run Terraformer          • Refactor to modules
• Document resources      • Generate HCL + state     • Create environments
• Map dependencies        • Validate with plan       • Setup remote backend
                          • Fix import conflicts      • Build CI/CD pipelines
                                                      • Schedule drift detection
```

---

## 🔧 Terraformer Commands Used

### Install Terraformer

```bash
# macOS
brew install terraformer

# Linux (amd64)
curl -LO https://github.com/GoogleCloudPlatform/terraformer/releases/download/0.8.24/terraformer-azure-linux-amd64
chmod +x terraformer-azure-linux-amd64
sudo mv terraformer-azure-linux-amd64 /usr/local/bin/terraformer

# Verify installation
terraformer version
```

### Set Azure Credentials

```bash
# Option 1: Service Principal (recommended for automation)
export ARM_SUBSCRIPTION_ID="your-subscription-id"
export ARM_CLIENT_ID="your-client-id"
export ARM_CLIENT_SECRET="your-client-secret"
export ARM_TENANT_ID="your-tenant-id"

# Option 2: Azure CLI auth (for local dev)
az login
az account set --subscription "your-subscription-id"
```

### Import All Resources from a Resource Group

```bash
# Import everything from a specific resource group
terraformer import azure \
  --resources=resource_group,virtual_network,subnet,network_security_group,storage_account,virtual_machine,disk,network_interface,kubernetes_cluster \
  --resource-group "rg-insurance-ai-prod" \
  --output ./generated

# This creates:
# ./generated/azurerm/
# ├── resource_group/
# │   ├── resource_group.tf
# │   ├── outputs.tf
# │   ├── provider.tf
# │   └── terraform.tfstate
# ├── virtual_network/
# ├── subnet/
# └── ... (one folder per resource type)
```

### Import Specific Resource Types Only

```bash
# Import only AKS clusters
terraformer import azure \
  --resources=kubernetes_cluster \
  --resource-group "rg-insurance-ai-prod"

# Import only networking resources
terraformer import azure \
  --resources=virtual_network,subnet,network_security_group \
  --resource-group "rg-insurance-ai-prod"

# Import only storage
terraformer import azure \
  --resources=storage_account,storage_container \
  --resource-group "rg-insurance-ai-prod"

# Import only compute (VMs + NICs)
terraformer import azure \
  --resources=virtual_machine,network_interface,disk,public_ip \
  --resource-group "rg-insurance-ai-prod"
```

### Import from Multiple Resource Groups

```bash
# Import from all resource groups in the subscription
terraformer import azure \
  --resources=resource_group,virtual_network,kubernetes_cluster \
  --resource-group "" \
  --filter "azurerm_resource_group=rg-insurance-ai-dev:rg-insurance-ai-qa:rg-insurance-ai-prod"
```

### Post-Import: Validate Generated Code

```bash
cd generated/azurerm/resource_group

# Initialize Terraform with the generated state
terraform init

# Verify state matches live infrastructure (should show NO changes)
terraform plan
# ✅ Expected output: "No changes. Your infrastructure matches the configuration."
```

### State Migration: Flat → Modular

```bash
# After refactoring generated code into modules, move state entries:

# Move resource group
terraform state mv \
  'azurerm_resource_group.tfer--rg-insurance-ai-prod' \
  'module.resource_group.azurerm_resource_group.this'

# Move VNet
terraform state mv \
  'azurerm_virtual_network.tfer--vnet-insurance-ai-prod' \
  'module.networking.azurerm_virtual_network.this'

# Move subnets
terraform state mv \
  'azurerm_subnet.tfer--snet-aks' \
  'module.networking.azurerm_subnet.subnets["snet-aks"]'

# Move AKS cluster
terraform state mv \
  'azurerm_kubernetes_cluster.tfer--aks-insurance-ai-prod' \
  'module.aks.azurerm_kubernetes_cluster.this'

# Move storage account
terraform state mv \
  'azurerm_storage_account.tfer--stinsuranceaiprod' \
  'module.storage.azurerm_storage_account.this'

# Verify after all moves
terraform plan
# ✅ Expected: "No changes."
```

### Bulk Import with Script (Alternative)

```powershell
# Use the included PowerShell script for automated import
.\scripts\import-resources.ps1 `
  -Environment prod `
  -SubscriptionId "your-subscription-id"

# Output:
# [1/8] Importing: module.resource_group.azurerm_resource_group.this
#   ✅ Success
# [2/8] Importing: module.networking.azurerm_virtual_network.this
#   ✅ Success
# ...
# ✅ Succeeded: 8 | ❌ Failed: 0 | 📊 Total: 8
```

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

### ⭐ Star this repo if you find it useful!

Made with ❤️ by [Prashant Murtale](https://github.com/PrashantMurtale)

</div>
