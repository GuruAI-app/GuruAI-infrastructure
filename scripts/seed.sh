#!/bin/bash
# =============================================================
# seed.sh — Script Import Seed Data ke VPS
# =============================================================
# Cara pakai:
#   bash seed.sh
#
# Script ini akan memanggil endpoint /import/seed
# untuk mengisi atau meng-overwrite data database di VPS.
# =============================================================

# ---- KONFIGURASI (Sesuaikan dengan VPS Anda) ----
VPS_SSH_PORT="30002"
VPS_USER="root"
VPS_HOST="45.158.126.130"
API_INTERNAL_URL="http://localhost:5000"
# -------------------------------------------------

echo "========================================"
echo "  🌱 GuruAI Seed Import Script"
echo "========================================"
echo ""
echo "📡 Menghubungkan ke VPS ($VPS_HOST) dan menjalankan import seed..."
echo ""

ssh -p "$VPS_SSH_PORT" "$VPS_USER@$VPS_HOST" \
  "curl -s -X POST $API_INTERNAL_URL/import/seed | python3 -m json.tool 2>/dev/null || curl -s -X POST $API_INTERNAL_URL/import/seed"

if [ $? -ne 0 ]; then
  echo ""
  echo "❌ Gagal menghubungi VPS atau endpoint seed."
  exit 1
fi

echo ""
echo "========================================"
echo "  ✅ Seed import selesai!"
echo "========================================"
