# =============================================================
# deploy.ps1 - Script Deploy GuruAI Backend ke VPS
# =============================================================
# Cara pakai:
#   .\infrastructures\scripts\deploy.ps1
#
# Jalankan dari root folder guruai\ di PowerShell
# =============================================================

# ---- KONFIGURASI (Sesuaikan jika ada perubahan) ----
$VPS_USER       = "root"
$VPS_HOST       = "45.158.126.130"
$VPS_SSH_PORT   = "30002"
$VPS_PATH       = "/var/www/guruai"
$PROJECT_PATH   = ".\backend\GuruAI.API"
$PUBLISH_PATH   = ".\backend\GuruAI.API\publish"
$SERVICE_NAME   = "guruai.service"
# -----------------------------------------------------

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   GuruAI Deploy Script (PowerShell)  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Step 1: Publish project
Write-Host ""
Write-Host "[1/4] Building & Publishing project..." -ForegroundColor Yellow
Set-Location $PROJECT_PATH
dotnet publish -c Release -o ./publish
if ($LASTEXITCODE -ne 0) {
    Write-Host "GAGAL: Publish error. Periksa error di atas." -ForegroundColor Red
    Set-Location ..\..
    exit 1
}
Set-Location ..\..
Write-Host "Publish berhasil." -ForegroundColor Green

# Step 2: Upload ke VPS menggunakan scp
Write-Host ""
Write-Host "[2/4] Uploading ke VPS ($VPS_HOST)..." -ForegroundColor Yellow
scp -P $VPS_SSH_PORT -r "$PUBLISH_PATH\*" "${VPS_USER}@${VPS_HOST}:${VPS_PATH}"
if ($LASTEXITCODE -ne 0) {
    Write-Host "GAGAL: Upload error. Periksa koneksi SSH." -ForegroundColor Red
    exit 1
}
Write-Host "Upload berhasil." -ForegroundColor Green

# Step 3: Restart service di VPS
Write-Host ""
Write-Host "[3/4] Restarting service di VPS..." -ForegroundColor Yellow
ssh -p $VPS_SSH_PORT "${VPS_USER}@${VPS_HOST}" "sudo systemctl restart $SERVICE_NAME"
if ($LASTEXITCODE -ne 0) {
    Write-Host "GAGAL: Tidak bisa restart service." -ForegroundColor Red
    exit 1
}
Write-Host "Service berhasil direstart." -ForegroundColor Green

# Step 4: Cek status
Write-Host ""
Write-Host "[4/4] Mengecek status service..." -ForegroundColor Yellow
ssh -p $VPS_SSH_PORT "${VPS_USER}@${VPS_HOST}" "sudo systemctl status $SERVICE_NAME --no-pager"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Deploy selesai!" -ForegroundColor Green
Write-Host "   API: http://$VPS_HOST" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
