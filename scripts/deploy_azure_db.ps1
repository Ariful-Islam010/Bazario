# Bazario - Automated Azure Database for PostgreSQL Setup Script
# Run this script in PowerShell after installing Azure CLI (az)

$ErrorActionPreference = "Stop"

Write-Host "=== Bazario Azure PostgreSQL Setup ===" -ForegroundColor Cyan

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Host "Azure CLI (az) is not installed." -ForegroundColor Red
    Write-Host "Install it first using: winget install -e --id Microsoft.AzureCLI" -ForegroundColor Yellow
    exit 1
}

$ResourceGroup = "bazario-rg"
$Location = "southeastasia"
$ServerName = Read-Host "Enter unique PostgreSQL server name (default: bazario-pg-server)"
if ([string]::IsNullOrWhiteSpace($ServerName)) { $ServerName = "bazario-pg-server" }

$AdminUser = "bazarioadmin"
$DbName = "bazario"

$SecurePassword = Read-Host "Enter a strong PostgreSQL admin password" -AsSecureString
$BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
$AdminPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)

Write-Host "`n[1/4] Logging into Azure..." -ForegroundColor Green
az login

Write-Host "`n[2/4] Creating Resource Group ($ResourceGroup in $Location)..." -ForegroundColor Green
az group create --name $ResourceGroup --location $Location

Write-Host "`n[3/4] Creating PostgreSQL Flexible Server ($ServerName)..." -ForegroundColor Green
az postgres flexible-server create `
  --resource-group $ResourceGroup `
  --name $ServerName `
  --location $Location `
  --admin-user $AdminUser `
  --admin-password $AdminPassword `
  --sku-name Standard_B1ms `
  --tier Burstable `
  --storage-size 32 `
  --version 16 `
  --public-access 0.0.0.0 `
  --yes

Write-Host "`n[4/4] Creating Database ($DbName)..." -ForegroundColor Green
az postgres flexible-server db create `
  --resource-group $ResourceGroup `
  --server-name $ServerName `
  --database-name $DbName

Write-Host "`n=== Setup Complete! ===" -ForegroundColor Cyan
Write-Host "Add these 4 secrets to GitHub -> Settings -> Secrets and variables -> Actions:" -ForegroundColor Yellow
Write-Host "  AZURE_POSTGRES_HOST     = $ServerName.postgres.database.azure.com"
Write-Host "  AZURE_POSTGRES_DB       = $DbName"
Write-Host "  AZURE_POSTGRES_USER     = $AdminUser"
Write-Host "  AZURE_POSTGRES_PASSWORD = <the password you entered>"
