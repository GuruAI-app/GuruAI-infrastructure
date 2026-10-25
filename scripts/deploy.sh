#!/bin/bash
# =============================================================
# deploy.sh — Script Deploy GuruAI Backend ke VPS
# =============================================================
# Cara pakai:
#   bash deploy.sh
#
# Pastikan sudah mengisi variabel konfigurasi di bawah ini
# sebelum menjalankan script ini.
# =============================================================

# ---- KONFIGURASI (Sesuaikan dengan VPS Anda) ----
VPS_USER="root"
VPS_HOST="faridpens.my.id"
VPS_SSH_PORT="30002"
VPS_DEPLOY_PATH="/var/www/guruai"
LOCAL_PROJECT_PATH="./backend/GuruAI.API"
LOCAL_PUBLISH_PATH="./backend/Publish"
SERVICE_NAME="guruai.service"
# -------------------------------------------------

echo "========================================"
echo "  🚀 GuruAI Deploy Script"
echo "========================================"

# Step 1: Publish project
echo ""
echo "📦 [1/4] Building & Publishing project..."
DOTNET_CMD="/c/Program Files/dotnet/dotnet.exe"
if ! command -v dotnet &> /dev/null; then
  # Fallback ke path absolut Windows (Git Bash format)
  DOTNET_CMD="/c/Program Files/dotnet/dotnet.exe"
else
  DOTNET_CMD="dotnet"
fi

cd "$LOCAL_PROJECT_PATH" || { echo "❌ Folder project tidak ditemukan: $LOCAL_PROJECT_PATH"; exit 1; }
"$DOTNET_CMD" publish -c Release -r linux-x64 --self-contained false -o "../../Publish"
if [ $? -ne 0 ]; then
  echo "❌ Publish gagal. Periksa error di atas."
  exit 1
fi
echo "✅ Publish berhasil."
cd - > /dev/null

# Step 2: Upload ke VPS
echo ""
echo "📤 [2/4] Uploading ke VPS ($VPS_HOST)..."
scp -P "$VPS_SSH_PORT" -r "$LOCAL_PUBLISH_PATH"/* "$VPS_USER@$VPS_HOST:$VPS_DEPLOY_PATH"
if [ $? -ne 0 ]; then
  echo "❌ Upload gagal. Periksa koneksi SSH atau path tujuan."
  exit 1
fi
echo "✅ Upload berhasil."

# Step 3: Restart service di VPS
echo ""
echo "🔄 [3/4] Restarting service di VPS..."
ssh -p "$VPS_SSH_PORT" "$VPS_USER@$VPS_HOST" "sudo systemctl restart $SERVICE_NAME"
if [ $? -ne 0 ]; then
  echo "❌ Restart service gagal."
  exit 1
fi
echo "✅ Service berhasil direstart."

# Step 4: Cek status service
echo ""
echo "📋 [4/4] Mengecek status service..."
ssh -p "$VPS_SSH_PORT" "$VPS_USER@$VPS_HOST" "sudo systemctl status $SERVICE_NAME --no-pager"

echo ""
echo "========================================"
echo "  ✅ Deploy selesai!"
echo "  🌐 API: http://$VPS_HOST"
echo "========================================"
