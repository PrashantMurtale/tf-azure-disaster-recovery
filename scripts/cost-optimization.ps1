<#
.SYNOPSIS
    AKS Cost Optimization — Automated nightly scale-down & resource cleanup.

.DESCRIPTION
    Reduces Azure compute costs by:
    - Scaling down non-prod AKS node pools during off-hours
    - Identifying unused/idle resources
    - Generating cost savings reports

.PARAMETER Environment
    Target environment (dev, qa)

.PARAMETER Action
    scale-down | scale-up | report

.EXAMPLE
    .\cost-optimization.ps1 -Environment dev -Action scale-down
#>

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "qa")]
    [string]$Environment,

    [Parameter(Mandatory=$true)]
    [ValidateSet("scale-down", "scale-up", "report")]
    [string]$Action
)

$ErrorActionPreference = "Stop"
$project = "insurance-ai"
$clusterName = "aks-$project-$Environment"
$rgName = "rg-$project-$Environment"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  AKS Cost Optimization" -ForegroundColor Cyan
Write-Host "  Cluster: $clusterName" -ForegroundColor Yellow
Write-Host "  Action:  $Action" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan

switch ($Action) {
    "scale-down" {
        Write-Host "`n🌙 Scaling down for off-hours..." -ForegroundColor Yellow
        
        # Scale node pool to minimum
        az aks nodepool update `
            --resource-group $rgName `
            --cluster-name $clusterName `
            --name "system" `
            --min-count 1 `
            --max-count 1 `
            --output none
        
        Write-Host "  ✅ Node pool scaled to 1 node" -ForegroundColor Green
        
        # Get current node count for reporting
        $nodeCount = az aks nodepool show `
            --resource-group $rgName `
            --cluster-name $clusterName `
            --name "system" `
            --query "count" -o tsv
        
        Write-Host "  📊 Current nodes: $nodeCount" -ForegroundColor White
    }
    
    "scale-up" {
        Write-Host "`n☀️ Scaling up for business hours..." -ForegroundColor Yellow
        
        $maxNodes = if ($Environment -eq "dev") { 2 } else { 3 }
        
        az aks nodepool update `
            --resource-group $rgName `
            --cluster-name $clusterName `
            --name "system" `
            --min-count 1 `
            --max-count $maxNodes `
            --output none
        
        Write-Host "  ✅ Autoscaling restored (1-$maxNodes nodes)" -ForegroundColor Green
    }
    
    "report" {
        Write-Host "`n📊 Generating cost report..." -ForegroundColor Yellow
        
        # List all resources in the resource group
        $resources = az resource list `
            --resource-group $rgName `
            --output json | ConvertFrom-Json
        
        Write-Host "`n  Resources in $rgName`:" -ForegroundColor White
        Write-Host "  ─────────────────────────" -ForegroundColor Gray
        
        foreach ($res in $resources) {
            Write-Host "  • $($res.type.Split('/')[-1]): $($res.name)" -ForegroundColor White
        }
        
        Write-Host "`n  Total resources: $($resources.Count)" -ForegroundColor Yellow
        
        # Check for idle public IPs
        $publicIps = az network public-ip list `
            --resource-group $rgName `
            --query "[?ipConfiguration==null]" `
            --output json | ConvertFrom-Json
        
        if ($publicIps.Count -gt 0) {
            Write-Host "`n  ⚠️  Unused Public IPs found: $($publicIps.Count)" -ForegroundColor Red
            foreach ($ip in $publicIps) {
                Write-Host "    → $($ip.name) (deallocate to save costs)" -ForegroundColor Yellow
            }
        } else {
            Write-Host "  ✅ No unused public IPs" -ForegroundColor Green
        }
    }
}

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  Done!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
