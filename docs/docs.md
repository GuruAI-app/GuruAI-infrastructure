# 📖 GuruAI API — Dokumentasi Endpoint

**Base URL (Production):**
```
http://faridpens.my.id
```

**Base URL (Development/Lokal):**
```
http://localhost:5043
```

> Semua endpoint menggunakan method **GET** (kecuali import seed yang menggunakan **POST**).  
> Semua respons dikembalikan dalam format **JSON**.  
> Tidak diperlukan autentikasi untuk saat ini.

---

## 📚 Chapters (Bab Buku)

### `GET /chapters`
Mengambil **semua bab** beserta seluruh sections dan contents di dalamnya.

**Contoh Request:**
```
GET http://faridpens.my.id/chapters
```

**Contoh Respons:**
```json
[
  {
    "id": 1,
    "title": "Bab 1 Berpikir Komputasional",
    "description": "Deskripsi singkat bab",
    "orderNumber": 1,
    "estimatedHours": 8,
    "coverImage": "",
    "sections": [
      {
        "id": 1,
        "title": "Pendahuluan",
        "type": "Overview",
        "orderNumber": 1,
        "contents": [
          {
            "id": 1,
            "title": "Judul Konten",
            "contentType": "Paragraph",
            "body": "Isi teks paragraf...",
            "orderNumber": 1,
            "startPage": 21,
            "endPage": 22
          }
        ]
      }
    ]
  }
]
```

**Deskripsi Field:**
| Field | Tipe | Keterangan |
|-------|------|------------|
| `id` | `int` | ID unik bab |
| `title` | `string` | Judul bab |
| `description` | `string` | Deskripsi singkat bab |
| `orderNumber` | `int` | Urutan tampil bab (1, 2, 3, ...) |
| `estimatedHours` | `int` | Perkiraan jam pelajaran |
| `coverImage` | `string` | Path/URL gambar sampul bab |
| `sections` | `array` | Daftar bagian/sub-bab di dalam bab ini |

---

### `GET /chapters/{id}`
Mengambil **satu bab spesifik** berdasarkan ID, lengkap dengan sections dan contents-nya.

**Contoh Request:**
```
GET http://faridpens.my.id/chapters/1
```

**Respons jika tidak ditemukan:**
```
404 Not Found
```

---

## 📂 Sections (Bagian / Sub-Bab)

### `GET /sections`
Mengambil **semua section** dari semua bab, lengkap dengan contents di dalamnya.

**Contoh Request:**
```
GET http://faridpens.my.id/sections
```

**Contoh Respons:**
```json
[
  {
    "id": 1,
    "chapterId": 1,
    "title": "Pendahuluan",
    "type": "Overview",
    "orderNumber": 1,
    "contents": [ "..." ]
  }
]
```

**Deskripsi Field:**
| Field | Tipe | Keterangan |
|-------|------|------------|
| `id` | `int` | ID unik section |
| `chapterId` | `int` | ID bab induk yang memiliki section ini |
| `title` | `string` | Judul section/sub-bab |
| `type` | `string` | Tipe section (lihat tabel tipe di bawah) |
| `orderNumber` | `int` | Urutan tampil section dalam bab |
| `contents` | `array` | Daftar isi/konten dalam section ini |

**Daftar Nilai `type` yang Mungkin:**
| Nilai | Keterangan |
|-------|------------|
| `Overview` | Bagian pendahuluan/gambaran umum |
| `LearningPreparation` | Persiapan pembelajaran (keterkaitan materi, prasyarat) |
| `LearningActivity` | Aktivitas pembelajaran utama |
| `Assessment` | Asesmen / penilaian |
| `Reflection` | Refleksi pembelajaran |
| `Resource` | Pengayaan / sumber daya tambahan |
| `Other` | Tipe lainnya |

---

### `GET /sections/{id}`
Mengambil **satu section spesifik** berdasarkan ID, lengkap dengan contents di dalamnya.

**Contoh Request:**
```
GET http://faridpens.my.id/sections/1
```

**Respons jika tidak ditemukan:**
```
404 Not Found
```

---

## 📄 Contents (Isi / Materi Teks)

### `GET /contents`
Mengambil **semua isi/konten** dari seluruh bab (flat list tanpa hierarki).

> ⚠️ **Perhatian:** Endpoint ini mengembalikan 580+ data sekaligus. Gunakan hanya untuk keperluan pencarian atau indexing.

**Contoh Request:**
```
GET http://faridpens.my.id/contents
```

**Contoh Respons:**
```json
[
  {
    "id": 1,
    "sectionId": 1,
    "title": "Judul Paragraf",
    "contentType": "Paragraph",
    "body": "Berpikir komputasional adalah kemampuan...",
    "orderNumber": 1,
    "startPage": 21,
    "endPage": 21
  },
  {
    "id": 2,
    "sectionId": 1,
    "title": "",
    "contentType": "BulletList",
    "body": "- Dekomposisi\n- Pengenalan Pola\n- Abstraksi\n- Algoritma",
    "orderNumber": 2,
    "startPage": 22,
    "endPage": 22
  }
]
```

**Deskripsi Field:**
| Field | Tipe | Keterangan |
|-------|------|------------|
| `id` | `int` | ID unik konten |
| `sectionId` | `int` | ID section induk yang memiliki konten ini |
| `title` | `string` | Judul konten (bisa kosong `""`) |
| `contentType` | `string` | Tipe konten (lihat tabel tipe di bawah) |
| `body` | `string` | Isi/teks utama konten |
| `orderNumber` | `int` | Urutan tampil konten dalam section |
| `startPage` | `int` | Nomor halaman awal (referensi buku asli) |
| `endPage` | `int` | Nomor halaman akhir (referensi buku asli) |

**Daftar Nilai `contentType` dan Cara Renderingnya di HTML:**

---

#### `Paragraph` → gunakan tag `<p>`
Teks paragraf biasa. Tampilkan langsung isi `body` di dalam tag `<p>`.
```html
<p>Berpikir komputasional adalah kemampuan...</p>
```
```jsx
<p className="content-paragraph">{content.body}</p>
```

---

#### `BulletList` → gunakan tag `<ul>` + `<li>`
Daftar poin tak berurutan. Field `body` berisi item-item yang dipisahkan oleh `\n`, setiap item diawali tanda `- `.
Lakukan `.split("\n")` terlebih dahulu untuk mendapatkan array item-nya.
```html
<ul>
  <li>Dekomposisi</li>
  <li>Pengenalan Pola</li>
  <li>Abstraksi</li>
  <li>Algoritma</li>
</ul>
```
```jsx
<ul>
  {content.body.split("\n").filter(Boolean).map((item, i) => (
    <li key={i}>{item.replace(/^-\s*/, "")}</li>
  ))}
</ul>
```

---

#### `NumberedList` → gunakan tag `<ol>` + `<li>`
Daftar bernomor. Field `body` berisi item-item yang dipisahkan oleh `\n`.
Lakukan `.split("\n")` terlebih dahulu untuk mendapatkan array item-nya.
```html
<ol>
  <li>Langkah pertama</li>
  <li>Langkah kedua</li>
  <li>Langkah ketiga</li>
</ol>
```
```jsx
<ol>
  {content.body.split("\n").filter(Boolean).map((item, i) => (
    <li key={i}>{item.replace(/^\d+\.\s*/, "")}</li>
  ))}
</ol>
```

---

#### `Table` → gunakan tag `<table>` + `<tr>` + `<td>`
Data tabel dalam format Markdown (kolom dipisahkan oleh `|`). Baris pertama adalah header (`<th>`), baris separator (`|---|---|`) diabaikan, sisanya adalah data (`<td>`).
```html
<table>
  <tr><th>Kolom 1</th><th>Kolom 2</th></tr>
  <tr><td>Data A</td><td>Data B</td></tr>
</table>
```
```jsx
const rows = content.body.split("\n")
  .filter(row => row.trim() && !row.match(/^\|[-| ]+\|$/));
<table>
  <tbody>
    {rows.map((row, i) => (
      <tr key={i}>
        {row.split("|").filter(c => c.trim()).map((cell, j) =>
          i === 0 ? <th key={j}>{cell.trim()}</th> : <td key={j}>{cell.trim()}</td>
        )}
      </tr>
    ))}
  </tbody>
</table>
```

---

#### `Image` → gunakan tag `<img>`
Gambar atau ilustrasi. Field `body` berisi URL atau path file gambar.
```html
<figure>
  <img src="path/atau/url/gambar.png" alt="Judul Gambar" />
  <figcaption>Judul Gambar</figcaption>
</figure>
```
```jsx
<figure>
  <img src={content.body} alt={content.title || "Ilustrasi"} />
  {content.title && <figcaption>{content.title}</figcaption>}
</figure>
```

---

#### `Quote` → gunakan tag `<blockquote>`
Kutipan penting, catatan khusus, atau highlight materi. Tampilkan dengan styling yang menonjol agar terlihat berbeda dari paragraf biasa.
```html
<blockquote>
  <p>Ini adalah kutipan atau catatan penting dari buku.</p>
</blockquote>
```
```jsx
<blockquote className="content-quote">
  <p>{content.body}</p>
</blockquote>
```

---



### `GET /contents/{id}`
Mengambil **satu konten spesifik** berdasarkan ID.

**Contoh Request:**
```
GET http://faridpens.my.id/contents/1
```

**Respons jika tidak ditemukan:**
```
404 Not Found
```

---

## 🌱 Seed Import (Admin Only)

### `POST /import/seed`
Mengimpor ulang data dari file `bab1.json` ke dalam database. Jika data sudah ada, data lama akan **dihapus dan digantikan** dengan data baru.

> ⚠️ **Perhatian:** Hanya digunakan oleh administrator untuk keperluan migrasi data. Jangan dipanggil dari frontend.

**Contoh Request:**
```
POST http://faridpens.my.id/import/seed
```

**Contoh Respons Sukses:**
```json
{
  "chapterId": 1,
  "sectionCount": 3,
  "contentCount": 580
}
```

---

## 🔗 Ringkasan Semua Endpoint

| Method | Endpoint | Fungsi |
|--------|----------|--------|
| GET | `/chapters` | Semua bab (lengkap dengan sections & contents) |
| GET | `/chapters/{id}` | Satu bab berdasarkan ID |
| GET | `/sections` | Semua section (lengkap dengan contents) |
| GET | `/sections/{id}` | Satu section berdasarkan ID |
| GET | `/contents` | Semua konten (flat list) |
| GET | `/contents/{id}` | Satu konten berdasarkan ID |
| POST | `/import/seed` | Import ulang data seed (admin only) |

---

## ⚠️ Catatan Penting

- CORS sudah diaktifkan untuk **semua origin**, sehingga frontend dari domain/port manapun bisa mengakses API ini.
- Semua data sudah diurutkan berdasarkan `orderNumber` secara ascending.
- Field `body` pada `BulletList` dan `NumberedList` menggunakan karakter `\n` (newline) sebagai pemisah antar item. Frontend perlu melakukan `.split("\n")` untuk mendapatkan array item-nya.
- Field `body` pada `Table` menggunakan format teks dengan pemisah `|` (pipe) mengikuti format Markdown table.
