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

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

### ⭐ Star this repo if you find it useful!

Made with ❤️ by [Prashant Murtale](https://github.com/PrashantMurtale)

</div>
