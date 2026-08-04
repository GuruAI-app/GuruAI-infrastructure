# 🏗️ GuruAI — Infrastructure

Folder ini berisi semua konfigurasi dan script untuk keperluan **deployment dan infrastruktur** aplikasi GuruAI di VPS.

---

## 📁 Struktur Folder

```
infrastructures/
├── nginx/
│   └── guruai.conf          # Konfigurasi Nginx sebagai Reverse Proxy
├── systemd/
│   └── guruai.service       # Systemd service (autostart di VPS)
├── scripts/
│   ├── deploy.sh            # Script otomatis untuk deploy backend ke VPS
│   └── seed.sh              # Script untuk import/update data seed ke VPS
└── README.md                # File ini
```

---

## 🔧 Penjelasan Setiap File

### `nginx/guruai.conf`
Konfigurasi Nginx sebagai **Reverse Proxy** yang meneruskan traffic dari port publik (80) ke aplikasi .NET yang berjalan di `localhost:5000`.

**Cara install di VPS:**
```bash
# 1. Copy file ini ke folder konfigurasi Nginx
sudo cp guruai.conf /etc/nginx/sites-available/guruai

# 2. Aktifkan konfigurasi
sudo ln -s /etc/nginx/sites-available/guruai /etc/nginx/sites-enabled/

# 3. Test konfigurasi
sudo nginx -t

# 4. Restart Nginx
sudo systemctl restart nginx
```

---

### `systemd/guruai.service`
File service untuk **Systemd** agar aplikasi backend berjalan di latar belakang dan otomatis menyala saat VPS direstart.

**Cara install di VPS:**
```bash
# 1. Copy file ini ke folder systemd
sudo cp guruai.service /etc/systemd/system/guruai.service

# 2. Reload systemd
sudo systemctl daemon-reload

# 3. Aktifkan autostart
sudo systemctl enable guruai.service

# 4. Jalankan service
sudo systemctl start guruai.service

# 5. Cek status
sudo systemctl status guruai.service
```

**Perintah berguna lainnya:**
```bash
# Lihat log realtime
sudo journalctl -fu guruai.service

# Restart service (setelah deploy baru)
sudo systemctl restart guruai.service

# Matikan service
sudo systemctl stop guruai.service
```

---

### `scripts/deploy.sh`
Script bash untuk **otomatis men-deploy** backend ke VPS hanya dengan satu perintah.

Script ini akan melakukan secara berurutan:
1. `dotnet publish` — Build project untuk production
2. `scp` — Upload hasil build ke VPS
3. `systemctl restart` — Restart service di VPS
4. `systemctl status` — Cek status akhir

**Cara pakai:**
```bash
# Dari root folder guruai/
bash infrastructures/scripts/deploy.sh
```

> ⚠️ **Sebelum dijalankan**, pastikan variabel konfigurasi di dalam file `deploy.sh` sudah disesuaikan (VPS_HOST, VPS_SSH_PORT, VPS_USER, dll).

---

### `scripts/seed.sh`
Script bash untuk **import atau update data seed** ke database di VPS dari komputer lokal.

Script ini akan melakukan:
1. SSH ke VPS
2. Memanggil endpoint `POST /import/seed` dari dalam VPS
3. Menampilkan hasilnya (jumlah chapter, section, content yang diimport)

**Cara pakai:**
```bash
# Dari root folder guruai/
bash infrastructures/scripts/seed.sh
```

> ⚠️ **Perhatian:** Endpoint seed akan **menghapus data lama** dan menggantinya dengan data dari `bab1.json`. Jalankan hanya jika Anda memang ingin me-reset data.

---

## 🖥️ Info Server

| Item | Nilai |
|------|-------|
| IP Publik | `45.158.126.130` |
| Domain | `faridpens.my.id` |
| SSH Port | `30002` |
| Deploy Path | `/var/www/guruai` |
| API Internal | `http://localhost:5000` |
| API Publik | `http://faridpens.my.id` |
| OS | Linux (Ubuntu) |
| .NET Runtime | .NET 10 |
| Database | PostgreSQL (`guruai`) |
