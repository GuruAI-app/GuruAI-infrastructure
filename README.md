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

---

## 🐳 Deploy dengan Docker (Recommended)

Setiap repo punya CI (GitHub Actions) yang otomatis **build & push image ke GHCR**
setiap kali push ke branch utama:

| Repo | Image GHCR |
|------|-----------|
| GuruAI-backend | `ghcr.io/guruai-app/guruai-backend` |
| GuruAI-frontend | `ghcr.io/guruai-app/guruai-frontend` |
| GuruAI-infrastructure | `ghcr.io/guruai-app/guruai-infrastructure` (nginx reverse proxy) |

Tag yang tersedia: `latest`, `main`, `dev`, `sha-<commit>`.

### 1. Buat file `.env` di VPS

```bash
cp .env.example .env
nano .env            # isi POSTGRES_PASSWORD, API key AI, DOMAIN
```

### 2. Jalankan seluruh stack

```bash
docker compose -f docker-compose.deploy.yml pull
docker compose -f docker-compose.deploy.yml up -d
docker compose -f docker-compose.deploy.yml ps
```

Komposisinya:

| Container | Port | Fungsi |
|-----------|------|--------|
| `guruai_proxy` | `80` | nginx → routing API ke backend, sisanya ke frontend |
| `guruai_backend` | internal `5000` | ASP.NET Core API (migrasi DB jalan otomatis saat start) |
| `guruai_frontend` | internal `80` | Flutter web (nginx) |
| `guruai_db` | internal `5432` | PostgreSQL + pgvector |

### 3. Import data seed (sekali saja)

```bash
curl -X POST http://localhost/import/seed
curl -X POST http://localhost/rag/index     # butuh API key embedding
```

### 4. Update / rollback

```bash
docker compose -f docker-compose.deploy.yml pull && docker compose -f docker-compose.deploy.yml up -d

# rollback ke tag tertentu
BACKEND_TAG=sha-abc1234 docker compose -f docker-compose.deploy.yml up -d backend
```

> ⚠️ **Image GHCR default-nya private.** Supaya `docker pull` di VPS tidak perlu
> login, ubah visibility ke **Public**: repo → tab *Packages* → pilih package →
> *Package settings* → *Change visibility* → **Public**.
> (Alternatif: tetap private, lalu `docker login ghcr.io` dengan PAT yang punya
> scope `read:packages`.)

> ℹ️ **Frontend**: nilai `API_BASE_URL` di-compile saat build. Setel repository
> variable **`API_BASE_URL`** (repo frontend → Settings → Variables and secrets),
> lalu jalankan ulang workflow-nya.
