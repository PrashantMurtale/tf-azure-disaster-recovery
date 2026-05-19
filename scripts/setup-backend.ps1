<#
.SYNOPSIS
    Provisions Azure Blob Storage backend for Terraform remote state.

.DESCRIPTION
    Creates the storage account, container, and resource group needed
    for Terraform remote state with AES-256 encryption and state locking.
    This is managed out-of-band to avoid the chicken-and-egg problem.

.PARAMETER ResourceGroupName
    Name of the resource group for the state backend

.PARAMETER StorageAccountName
    Globally unique storage account name

.PARAMETER Location
    Azure region

.EXAMPLE
    .\setup-backend.ps1 -ResourceGroupName "rg-terraform-state" `
                        -StorageAccountName "stterraformstatepm" `
                        -Location "centralindia"
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory=$true)]
    [string]$StorageAccountName,

    [string]$Location = "centralindia",
    [string]$ContainerName = "tfstate"
)

$ErrorActionPreference = "Stop"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Terraform Backend Setup" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# ── Step 1: Resource Group ──
Write-Host "`n[1/4] Creating Resource Group: $ResourceGroupName" -ForegroundColor Yellow
az group create `
    --name $ResourceGroupName `
    --location $Location `
    --output none
Write-Host "  ✅ Resource Group created" -ForegroundColor Green

# ── Step 2: Storage Account ──
Write-Host "`n[2/4] Creating Storage Account: $StorageAccountName" -ForegroundColor Yellow
az storage account create `
    --name $StorageAccountName `
    --resource-group $ResourceGroupName `
    --location $Location `
    --sku Standard_LRS `
    --kind StorageV2 `
    --min-tls-version TLS1_2 `
    --allow-blob-public-access false `
    --output none
Write-Host "  ✅ Storage Account created (AES-256 encrypted)" -ForegroundColor Green

# ── Step 3: Blob Container ──
Write-Host "`n[3/4] Creating Blob Container: $ContainerName" -ForegroundColor Yellow
az storage container create `
    --name $ContainerName `
    --account-name $StorageAccountName `
    --auth-mode login `
    --output none
Write-Host "  ✅ Container created" -ForegroundColor Green

# ── Step 4: Enable Versioning ──
Write-Host "`n[4/4] Enabling blob versioning for state history" -ForegroundColor Yellow
az storage account blob-service-properties update `
    --account-name $StorageAccountName `
    --resource-group $ResourceGroupName `
    --enable-versioning true `
    --output none
Write-Host "  ✅ Versioning enabled" -ForegroundColor Green

# ── Output Backend Config ──
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  Backend Configuration (add to backend.tf)" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host @"

  backend "azurerm" {
    resource_group_name  = "$ResourceGroupName"
    storage_account_name = "$StorageAccountName"
    container_name       = "$ContainerName"
    key                  = "<env>/terraform.tfstate"
  }

"@ -ForegroundColor White
Write-Host "✅ Backend is ready! State locking is automatic via blob leases." -ForegroundColor Green
