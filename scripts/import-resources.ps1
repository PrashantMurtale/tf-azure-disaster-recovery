<#
.SYNOPSIS
    Bulk imports existing Azure resources into Terraform state.
    
.DESCRIPTION
    This script automates the process of importing 21+ Azure resources
    into Terraform state after disaster recovery using Terraformer.
    It maps Azure resource IDs to their corresponding Terraform addresses
    in the modular architecture.

.PARAMETER Environment
    Target environment (dev, qa, prod)

.PARAMETER SubscriptionId
    Azure Subscription ID

.EXAMPLE
    .\import-resources.ps1 -Environment dev -SubscriptionId "xxxx-xxxx"
#>

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "qa", "prod")]
    [string]$Environment,

    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId
)

$ErrorActionPreference = "Stop"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Terraform Resource Import Script" -ForegroundColor Cyan
Write-Host "  Environment: $Environment" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan

# ── Configuration ──
$project = "insurance-ai"
$rgName  = "rg-$project-$Environment"
$prefix  = "/subscriptions/$SubscriptionId/resourceGroups/$rgName"

# ── Resource Mapping ──
# Maps Terraform module addresses to Azure resource IDs
$resources = @(
    @{
        Address = "module.resource_group.azurerm_resource_group.this"
        Id      = "/subscriptions/$SubscriptionId/resourceGroups/$rgName"
    },
    @{
        Address = "module.networking.azurerm_virtual_network.this"
        Id      = "$prefix/providers/Microsoft.Network/virtualNetworks/vnet-$project-$Environment"
    },
    @{
        Address = 'module.networking.azurerm_subnet.subnets["snet-aks"]'
        Id      = "$prefix/providers/Microsoft.Network/virtualNetworks/vnet-$project-$Environment/subnets/snet-aks"
    },
    @{
        Address = 'module.networking.azurerm_subnet.subnets["snet-vms"]'
        Id      = "$prefix/providers/Microsoft.Network/virtualNetworks/vnet-$project-$Environment/subnets/snet-vms"
    },
    @{
        Address = 'module.networking.azurerm_subnet.subnets["snet-data"]'
        Id      = "$prefix/providers/Microsoft.Network/virtualNetworks/vnet-$project-$Environment/subnets/snet-data"
    },
    @{
        Address = "module.networking.azurerm_network_security_group.this[0]"
        Id      = "$prefix/providers/Microsoft.Network/networkSecurityGroups/vnet-$project-$Environment-nsg"
    },
    @{
        Address = "module.storage.azurerm_storage_account.this"
        Id      = "$prefix/providers/Microsoft.Storage/storageAccounts/st${project}${Environment}"
    },
    @{
        Address = "module.aks.azurerm_kubernetes_cluster.this"
        Id      = "$prefix/providers/Microsoft.ContainerService/managedClusters/aks-$project-$Environment"
    }
)

# ── Import Loop ──
$workDir = Join-Path $PSScriptRoot "..\environments\$Environment"
Push-Location $workDir

Write-Host "`nInitializing Terraform..." -ForegroundColor Gray
terraform init -input=false | Out-Null

$success = 0
$failed  = 0
$total   = $resources.Count

foreach ($res in $resources) {
    Write-Host "`n[$($success + $failed + 1)/$total] Importing: " -NoNewline
    Write-Host $res.Address -ForegroundColor Yellow
    
    try {
        terraform import $res.Address $res.Id 2>&1 | Out-Null
        Write-Host "  ✅ Success" -ForegroundColor Green
        $success++
    }
    catch {
        Write-Host "  ❌ Failed: $_" -ForegroundColor Red
        $failed++
    }
}

Pop-Location

# ── Summary ──
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  Import Complete!" -ForegroundColor Cyan
Write-Host "  ✅ Succeeded: $success" -ForegroundColor Green
Write-Host "  ❌ Failed:    $failed" -ForegroundColor Red
Write-Host "  📊 Total:     $total" -ForegroundColor White
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "`nNext step: Run 'terraform plan' to verify state alignment." -ForegroundColor Yellow
