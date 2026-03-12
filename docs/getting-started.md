# 🚀 Getting Started with OmniScan

Pasang OmniScan ke repo kamu dalam **3 menit**.

---

## Prerequisites

Sebelum mulai, pastikan kamu punya:

- [ ] Akun GitHub
- [ ] Repository project (Next.js, Laravel, Python, dll.)
- [ ] *(Opsional)* Telegram Bot Token — untuk notifikasi

---

## Langkah 1 — Copy File Pipeline

Copy dua file ini ke root repo project kamu:

```
repo-kamu/
├── .github/
│   └── workflows/
│       └── omniscan.yml    ← copy dari OmniScan
└── .omniscan.yml           ← copy dari OmniScan
```

Ambil dari repo OmniScan:

```bash
# Clone OmniScan dulu
git clone https://github.com/vuxyn/omni-scan.git

# Copy file yang dibutuhkan ke repo kamu
cp omni-scan/.github/workflows/omniscan.yml your-repo/.github/workflows/
cp omni-scan/.omniscan.yml your-repo/
```

---

## Langkah 2 — Pilih Mode

Buka file `.omniscan.yml` dan isi sesuai kebutuhan:

```yaml
# .omniscan.yml

mode: community   # ← mulai di sini, tidak perlu token apapun

notify:
  telegram: ${{ secrets.TELEGRAM_TOKEN }}  # opsional

gate:
  block_on: high  # low | medium | high | critical
```

> **Bingung pilih mode?**
> - Pakai `community` jika baru mulai atau repo private
> - Pakai `power` jika butuh deteksi lebih dalam (perlu API token)
>
> Lihat perbandingan lengkap → [community-mode.md](community-mode.md) | [power-mode.md](power-mode.md)

---

## Langkah 3 — Tambah Secret (Opsional)

Jika ingin notifikasi Telegram:

```
GitHub Repo kamu
└── Settings
    └── Secrets and variables
        └── Actions
            └── New repository secret

Name  : TELEGRAM_TOKEN
Value : token dari @BotFather
```

> Cara dapat token Telegram: chat [@BotFather](https://t.me/BotFather) → `/newbot` → ikuti instruksi

---

## Langkah 4 — Push & Selesai

```bash
cd your-repo

git add .omniscan.yml .github/workflows/omniscan.yml
git commit -m "feat: add OmniScan DevSecOps pipeline"
git push
```

Pipeline langsung berjalan otomatis. ✅

---

## Verifikasi

Cek apakah pipeline berjalan:

```
GitHub Repo kamu → Actions tab → OmniScan Pipeline
```

Kamu akan melihat workflow berjalan dengan tiga tahap:

```
✅ Secret Scan     (Gitleaks)
✅ Dependency Scan (npm/pip/composer audit)
✅ Code Quality    (Semgrep)
```

---

## Apa yang Terjadi Selanjutnya?

| Kondisi | Yang Terjadi |
|---|---|
| Ada secret bocor | ❌ Pipeline gagal, merge diblokir, notif Telegram dikirim |
| Ada dependency rentan | ❌ Pipeline gagal sesuai threshold `block_on` |
| Semua aman | ✅ Pipeline lulus, merge bisa dilakukan |

---

## Butuh Bantuan?

- 📖 [community-mode.md](community-mode.md) — Detail Community Mode
- ⚡ [power-mode.md](power-mode.md) — Detail Power Mode
- 🐛 [Buka Issue](https://github.com/vuxyn/omniscan/issues) — Laporkan bug atau pertanyaan
- 💬 [Discussions](https://github.com/vuxyn/omniscan/discussions) — Diskusi komunitas