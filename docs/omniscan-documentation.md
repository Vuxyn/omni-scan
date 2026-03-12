# 🔒 OmniScan
## Universal DevSecOps Automation Pipeline
### Dokumentasi Teknis & Laporan Proyek

> **"Scan Everything. Ship Safely."**

---

| | |
|---|---|
| **Nama Proyek** | OmniScan |
| **Versi** | V1.0 — Community Edition |
| **Jenis** | Open Source DevSecOps Tool |
| **Penulis** | Vuxyn |
| **Program Studi** | Teknik Informatika |
| **Tahun** | 2026 |

---

## Daftar Isi

1. [Latar Belakang](#1-latar-belakang)
2. [Permasalahan](#2-permasalahan)
3. [Solusi & Keunikan](#3-solusi--keunikan)
4. [Arsitektur Sistem](#4-arsitektur-sistem)
5. [Dual Mode System](#5-dual-mode-system)
6. [Tech Stack](#6-tech-stack)
7. [Alur Kerja](#7-alur-kerja)
8. [Struktur Repositori](#8-struktur-repositori)
9. [Cara Penggunaan](#9-cara-penggunaan)
10. [Roadmap](#10-roadmap)
11. [Kesimpulan](#11-kesimpulan)

---

## 1. Latar Belakang

Dalam siklus pengembangan perangkat lunak modern (SDLC), keamanan seringkali menjadi hambatan (*bottleneck*) karena ditangani secara manual di akhir tahap pengembangan. Pendekatan **DevSecOps** hadir untuk menjawab tantangan ini dengan mengintegrasikan keamanan sejak awal proses pengembangan (*Shift-Left Security*).

Namun, implementasi DevSecOps di lapangan masih memiliki kendala:

- Setiap tools keamanan membutuhkan konfigurasi yang berbeda-beda
- Developer pemula kesulitan memahami cara setup pipeline keamanan
- Tidak ada solusi *zero-config* yang mencakup semua jenis kerentanan sekaligus
- Tools enterprise yang powerful umumnya berbayar dan tidak terjangkau

**OmniScan** hadir untuk mengisi gap ini — pipeline DevSecOps pertama yang menggabungkan *Secret Scan*, *Dependency Audit*, dan *Code Quality Analysis* dalam satu setup sederhana, gratis, dan open source.

---

## 2. Permasalahan

### Sebelum Ada OmniScan

```
Setup manual oleh developer:
├── Konfigurasi Gitleaks sendiri     → ~2 jam
├── Konfigurasi Snyk sendiri         → ~1 jam
├── Konfigurasi SonarCloud sendiri   → ~2 jam
├── Buat logika quality gate         → ~3 jam
└── Setup notifikasi Telegram        → ~1 jam
─────────────────────────────────────────────
Total waktu setup                    → ~9 jam
```

### Masalah yang Sering Terjadi

- **Secret Leak** — API Key atau password tidak sengaja terunggah ke repositori publik
- **Dependency Vulnerability** — Library pihak ketiga yang sudah usang dan mengandung celah keamanan
- **Logic Vulnerability** — Celah seperti SQL Injection dan XSS yang lolos dari code review manual
- **Tidak ada standarisasi** — Setiap developer punya setup berbeda, tidak konsisten antar tim

---

## 3. Solusi & Keunikan

### Apa itu OmniScan?

OmniScan adalah pipeline DevSecOps otomatis berbasis GitHub Actions yang dapat dipasang ke repositori manapun hanya dengan menyalin dua file dan mengisi satu konfigurasi sederhana.

```
Dengan OmniScan:
├── Copy 2 file ke repo          → ~1 menit
├── Isi .omniscan.yml            → ~2 menit
└── Push ke GitHub               → ~1 menit
─────────────────────────────────────────────
Total waktu setup                → ~3 menit ✅
```

### Keunikan OmniScan

| Fitur | OmniScan | Dependabot | GitGuardian | Snyk Platform |
|---|:---:|:---:|:---:|:---:|
| Secret Scan | ✅ | ❌ | ✅ | ✅ |
| Dependency Scan | ✅ | ✅ | ❌ | ✅ |
| Code Quality (SAST) | ✅ | ❌ | ❌ | ✅ |
| Multi-framework auto-detect | ✅ | ❌ | ❌ | ❌ |
| Zero-config setup | ✅ | ✅ | ❌ | ❌ |
| Private repo gratis | ✅ | ✅ | ❌ | ❌ |
| Notifikasi Telegram | ✅ | ❌ | ❌ | ❌ |
| Dual mode (Community/Power) | ✅ | ❌ | ❌ | ❌ |
| Open source & self-hostable | ✅ | ❌ | ❌ | ❌ |
| Biaya | **Gratis** | Gratis | Berbayar | Berbayar |

> OmniScan bukan pengganti Dependabot — melainkan **komplemen** yang mengisi celah yang tidak dicakup tools lain.

---

## 4. Arsitektur Sistem

OmniScan menggunakan arsitektur **Cloud-Native Pipeline** berbasis *event-driven automation*:

```
┌─────────────┐    push / PR     ┌──────────────────┐
│  Developer  │ ───────────────▶ │   GitHub Repo    │
└─────────────┘                  └────────┬─────────┘
                                          │ trigger
                                 ┌────────▼─────────┐
                                 │  GitHub Actions  │
                                 │   (Orchestrator) │
                                 └────────┬─────────┘
                                          │
                                 ┌────────▼─────────┐
                                 │   Auto-Detect    │
                                 │   Framework      │
                                 │ package.json?    │
                                 │ composer.json?   │
                                 │ requirements.txt?│
                                 └────────┬─────────┘
                                          │
                    ┌─────────────────────┼──────────────────────┐
                    │                     │                      │
           ┌────────▼──────┐    ┌─────────▼──────┐    ┌─────────▼──────┐
           │   Gitleaks    │    │  npm / pip /   │    │   Semgrep /   │
           │ (Secret Scan) │    │composer audit  │    │  SonarCloud   │
           └────────┬──────┘    └─────────┬──────┘    └─────────┬──────┘
                    └─────────────────────┼──────────────────────┘
                                          │
                                 ┌────────▼─────────┐
                                 │  Quality Gate    │
                                 │ High / Critical? │
                                 └────┬─────────────┘
                                      │
                          ┌───────────┴───────────┐
                       ❌ FAIL                 ✅ PASS
                          │                       │
                    Block Merge             Allow Merge
                          │                       │
                    ┌─────▼───────────────────────▼─────┐
                    │   GitHub Security Tab + Telegram   │
                    └───────────────────────────────────┘
```

---

## 5. Dual Mode System

Fitur unggulan OmniScan adalah kemampuan pengguna memilih mode sesuai kebutuhan mereka.

### Community Mode *(Default)*

Dirancang untuk semua developer — tidak membutuhkan API key apapun.

| Aspek | Detail |
|---|---|
| Scanner | Gitleaks + npm/pip/composer audit + Semgrep |
| Private repo | ✅ Didukung |
| API limit | ❌ Tidak ada limit |
| Data privacy | ✅ Kode tidak keluar dari runner |
| Biaya | Gratis selamanya |

### Power Mode

Dirancang untuk tim yang membutuhkan deteksi lebih dalam.

| Aspek | Detail |
|---|---|
| Scanner | Gitleaks + Snyk + SonarCloud |
| Kekuatan deteksi | Lebih dalam, transitive dependency |
| Fix suggestion | ✅ Ada |
| Dashboard | ✅ SonarCloud dashboard |
| Syarat | API token Snyk & SonarCloud (gratis untuk public repo) |

### Konfigurasi Mode

```yaml
# .omniscan.yml — taruh di root repo kamu

mode: community       # community | power

notify:
  telegram: ${{ secrets.TELEGRAM_TOKEN }}

# Hanya diisi kalau mode: power
tokens:
  snyk: ${{ secrets.SNYK_TOKEN }}
  sonar: ${{ secrets.SONAR_TOKEN }}

gate:
  block_on: high      # low | medium | high | critical
  fail_silently: false
```

---

## 6. Tech Stack

### Community Mode Stack

| Kategori | Teknologi | Keterangan |
|---|---|---|
| SCM & CI/CD | GitHub & GitHub Actions | Repositori dan mesin otomasi pipeline |
| Secret Scanner | Gitleaks | Deteksi hardcoded credentials dalam histori git |
| Dependency Scanner | npm audit / pip audit / composer audit | Built-in package manager, tanpa API limit |
| SAST | Semgrep | Analisis statis kode, open source, 1000+ rules |
| Notification | Telegram Bot API | Notifikasi instan ke developer |
| Webhook Handler | Cloudflare Workers *(V2)* | Serverless, gratis, untuk GitHub App |

### Power Mode Stack

| Kategori | Teknologi | Keterangan |
|---|---|---|
| SCM & CI/CD | GitHub & GitHub Actions | Repositori dan mesin otomasi pipeline |
| Secret Scanner | Gitleaks | Deteksi hardcoded credentials |
| Dependency Scanner | Snyk | Pemindaian mendalam termasuk transitive dependency |
| SAST | SonarCloud | Analisis enterprise-grade, gratis untuk public repo |
| Notification | Telegram Bot API | Notifikasi instan ke developer |

### Estimasi Biaya Operasional

| Komponen | Free Tier | Cukup untuk |
|---|---|---|
| GitHub Actions | 2.000 menit/bulan | ~20-30 developer aktif |
| Cloudflare Workers | 100.000 req/hari | Ratusan webhook/hari |
| Semgrep | Tidak ada limit | Semua ukuran repo |
| Supabase (DB) | 500MB | Data scan komunitas kecil |
| **Total** | **Rp 0 / bulan** | **Komunitas awal** |

---

## 7. Alur Kerja

### Alur Developer Sehari-hari

```
1. Developer buat branch baru
   └── git checkout -b feature/payment

2. Coding & commit seperti biasa
   └── git push origin feature/payment

3. Buat Pull Request di GitHub
   └── "Merge feature/payment → main"

4. OmniScan otomatis berjalan
   ├── Checkout kode terbaru
   ├── Auto-detect framework
   ├── Jalankan scanner sesuai mode
   └── Evaluasi hasil scan

5a. GAGAL → Developer dapat notif Telegram
    └── "⚠️ API Key ditemukan di config.js:24"
    └── Developer fix → push lagi → scan ulang

5b. LULUS → Merge bisa dilakukan
    └── Kode aman masuk ke branch main ✅
```

### Auto-Detection Framework

```bash
# OmniScan mendeteksi otomatis berdasarkan file yang ada
if [ -f "package.json" ]; then
    # Node.js / Next.js / React
    npm audit --audit-level=high

elif [ -f "composer.json" ]; then
    # Laravel / PHP
    composer audit

elif [ -f "requirements.txt" ]; then
    # Python / Django / Flask
    pip audit -r requirements.txt

elif [ -f "Gemfile" ]; then
    # Ruby on Rails
    bundle audit check --update
fi
```

---

## 8. Struktur Repositori

```
omniscan/
│
├── .github/
│   └── workflows/
│       └── omniscan.yml          ← Pipeline utama (yang user copy)
│
├── core/
│   ├── detect/
│   │   └── framework.sh          ← Auto-detect framework
│   ├── scanners/
│   │   ├── secret.sh             ← Gitleaks runner
│   │   ├── dependency.sh         ← npm/pip/composer audit runner
│   │   └── sast.sh               ← Semgrep / SonarCloud runner
│   └── notify/
│       └── telegram.sh           ← Pengiriman notifikasi
│
├── modes/
│   ├── community.yml             ← Konfigurasi Community Mode
│   └── power.yml                 ← Konfigurasi Power Mode
│
├── templates/
│   ├── nextjs.yml                ← Template siap pakai Next.js
│   ├── laravel.yml               ← Template siap pakai Laravel
│   ├── python.yml                ← Template siap pakai Python
│   └── generic.yml               ← Template generic
│
├── docs/
│   ├── getting-started.md
│   ├── community-mode.md
│   ├── power-mode.md
│   └── images/
│
├── examples/
│   ├── nextjs-demo/
│   └── laravel-demo/
│
├── .omniscan.yml                 ← Template config untuk user
├── README.md
├── LICENSE                       ← MIT License
└── CONTRIBUTING.md
```

---

## 9. Cara Penggunaan

### Langkah 1 — Copy File ke Repo Kamu

```bash
# Copy dua file ini ke repo project kamu
.github/workflows/omniscan.yml
.omniscan.yml
```

### Langkah 2 — Isi Konfigurasi

Edit file `.omniscan.yml` sesuai kebutuhan:

```yaml
mode: community   # Mulai dengan community, tidak perlu token apapun

notify:
  telegram: ${{ secrets.TELEGRAM_TOKEN }}

gate:
  block_on: high
```

### Langkah 3 — Tambah Secret (Opsional)

Jika ingin notifikasi Telegram, tambahkan secret di GitHub:

```
GitHub Repo → Settings → Secrets → Actions → New Repository Secret

TELEGRAM_TOKEN = token dari @BotFather
```

### Langkah 4 — Push & Selesai

```bash
git add .
git commit -m "feat: add OmniScan DevSecOps pipeline"
git push
```

Pipeline akan berjalan otomatis di setiap `push` dan `pull request`. ✅

---

## 10. Roadmap

```
V1 — Community Mode (Sekarang)
├── ✅ Gitleaks secret scan
├── ✅ npm / pip / composer audit
├── ✅ Semgrep SAST
├── ✅ Auto-detect multi-framework
├── ✅ Quality gate (block merge)
├── ✅ Notifikasi Telegram
└── ✅ Template per framework

V2 — Power Mode + GitHub App (Q3 2026)
├── ⬜ Snyk integration
├── ⬜ SonarCloud integration
├── ⬜ GitHub App (install 1 klik)
├── ⬜ Zero-copy setup via Marketplace
└── ⬜ PR comment otomatis dengan detail hasil scan

V3 — Dashboard & Analytics (Q4 2026)
├── ⬜ Web dashboard hasil scan
├── ⬜ Historical trend analisis
├── ⬜ Multi-repo management
├── ⬜ Notifikasi Email & Slack
└── ⬜ Freemium model (private repo)
```

---

## 11. Kesimpulan

OmniScan membuktikan bahwa keamanan aplikasi tingkat enterprise dapat diotomatisasi secara penuh tanpa memerlukan infrastruktur server yang besar, tanpa biaya berlangganan, dan tanpa konfigurasi yang rumit.

Dengan pendekatan **Dual Mode**, OmniScan menjawab dua kebutuhan sekaligus — developer yang ingin solusi instan tanpa setup (*Community Mode*), dan tim yang membutuhkan deteksi lebih mendalam (*Power Mode*).

Proyek ini dibangun dengan filosofi:

> *"Security should not be a privilege. Every developer, regardless of budget or experience, deserves a secure pipeline."*

---

### Referensi & Teknologi

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Gitleaks — Secret Scanner](https://github.com/gitleaks/gitleaks)
- [Semgrep — Static Analysis](https://semgrep.dev)
- [Snyk — Dependency Security](https://snyk.io)
- [SonarCloud — Code Quality](https://sonarcloud.io)
- [Cloudflare Workers](https://workers.cloudflare.com)

---

*Dokumentasi ini dibuat sebagai bagian dari portofolio akademik program studi Teknik Informatika.*
*OmniScan adalah proyek open source — kontribusi komunitas sangat disambut.*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![GitHub Actions](https://img.shields.io/badge/Powered%20by-GitHub%20Actions-2088FF)](https://github.com/features/actions)