# Script PowerShell pour Réinitialisation Automatique
# Exécution: Dans PowerShell en tant qu'administrateur

param(
    [switch]$Force,
    [switch]$Test
)

$workDir = "c:\Users\HP\Desktop\application soutenance\gestion-pharmacie"

if (-not (Test-Path $workDir)) {
    Write-Host "❌ Dossier non trouvé: $workDir" -ForegroundColor Red
    exit 1
}

Set-Location $workDir

Write-Host "🚀 RÉINITIALISATION APPROVISIONNEMENT" -ForegroundColor Cyan
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host ""

# Étape 1: Migrations
Write-Host "1️⃣  Exécution des migrations..." -ForegroundColor Yellow
php artisan migrate:fresh --seed --force

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Erreur lors des migrations" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Migrations terminées" -ForegroundColor Green
Write-Host ""

# Étape 2: Vérification
Write-Host "2️⃣  Vérification des données..." -ForegroundColor Yellow

$output = php artisan tinker 2>&1 << 'EOF'
$frs = \App\Models\Fournisseur::count();
$med = \App\Models\Medicament::count();
$cat = \App\Models\Categorie::count();
echo "FOURNISSEURS:$frs MEDICAMENTS:$med CATEGORIES:$cat";
exit;
EOF

Write-Host "   Sortie: $output" -ForegroundColor Gray

# Étape 3: Test API (optionnel)
if ($Test) {
    Write-Host ""
    Write-Host "3️⃣  Test API..." -ForegroundColor Yellow
    
    $result = Invoke-WebRequest -Uri "http://localhost:8000/api/debug/fournisseurs" -ErrorAction SilentlyContinue
    
    if ($result.StatusCode -eq 200) {
        Write-Host "✅ API Fournisseurs OK" -ForegroundColor Green
        $result.Content | ConvertFrom-Json | Write-Host
    } else {
        Write-Host "⚠️  API pas accessible - Laravel n'est peut-être pas en cours d'exécution" -ForegroundColor Yellow
        Write-Host "   Exécutez: php artisan serve" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "✅ RÉINITIALISATION COMPLÉTÉE!" -ForegroundColor Green
Write-Host ""
Write-Host "📌 Prochaines étapes:" -ForegroundColor Cyan
Write-Host "   1. Exécutez: php artisan serve"
Write-Host "   2. Ouvrez: http://localhost:8000"
Write-Host "   3. Testez l'approvisionnement"
Write-Host ""
