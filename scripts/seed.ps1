# =============================================================
# seed.ps1 - Script Import Seed Data ke VPS
# =============================================================
# Cara pakai:
#   .\infrastructures\scripts\seed.ps1
#
# Jalankan dari root folder guruai\ di PowerShell
# =============================================================

# ---- KONFIGURASI (Sesuaikan jika ada perubahan) ----
$VPS_USER     = "root"
$VPS_HOST     = "45.158.126.130"
$VPS_SSH_PORT = "30002"
$API_URL      = "http://localhost:5000"
# -----------------------------------------------------

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   GuruAI Seed Import (PowerShell)    " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Menghubungkan ke VPS dan menjalankan import seed..." -ForegroundColor Yellow
Write-Host ""

ssh -p $VPS_SSH_PORT "${VPS_USER}@${VPS_HOST}" "curl -s -X POST $API_URL/import/seed"

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "GAGAL: Tidak bisa menghubungi VPS atau endpoint seed." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Seed import selesai!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
