# ⚡ Power Mode

Mode enterprise OmniScan — **deteksi lebih dalam dengan scanner kelas industri**.

---

## Cocok untuk Siapa?

- Tim yang butuh laporan keamanan lebih detail
- Repository public (gratis penuh)
- Developer yang sudah familiar dengan DevSecOps
- Yang butuh fix suggestion otomatis
- Yang ingin dashboard visual hasil scan

---

## Perbedaan Utama dari Community Mode

| | Community Mode | Power Mode |
|---|---|---|
| Dependency Scanner | npm/pip/composer audit | **Snyk** |
| Code Quality | Semgrep | **SonarCloud** |
| Transitive deps | ❌ | ✅ |
| Fix suggestion | ❌ | ✅ |
| Dashboard | ❌ | ✅ |
| API Key | Tidak perlu | Diperlukan |

---

## Scanner yang Digunakan

### 1. Gitleaks — Secret Scan *(sama dengan Community)*

Tidak ada perubahan — Gitleaks tetap digunakan di kedua mode.

---

### 2. Snyk — Dependency Scan

Snyk menggunakan database vulnerability yang lebih luas dan diperbarui lebih cepat dibanding audit bawaan package manager.

**Kelebihan Snyk vs npm audit:**

| Fitur | npm audit | Snyk |
|---|:---:|:---:|
| Direct dependency | ✅ | ✅ |
| Transitive dependency | ❌ | ✅ |
| Fix suggestion | ❌ | ✅ |
| Auto PR fix | ❌ | ✅ |
| Update frequency | Mingguan | Real-time |
| Jumlah bahasa | 1 | 50+ |

**Setup Snyk Token:**

```
1. Daftar di snyk.io (gratis)
2. Dashboard → Account Settings → API Token
3. Copy token

GitHub Repo → Settings → Secrets → Actions
Name  : SNYK_TOKEN
Value : token-dari-snyk
```

---

### 3. SonarCloud — SAST & Code Quality

SonarCloud memberikan analisis mendalam tentang kualitas dan keamanan kode, termasuk tracking technical debt dan historical trend.

**Kelebihan SonarCloud vs Semgrep:**

| Fitur | Semgrep | SonarCloud |
|---|:---:|:---:|
| Analisis mendalam | ✅ | ✅ |
| Custom rules | ✅ | ✅ |
| Dashboard visual | ❌ | ✅ |
| Historical trend | ❌ | ✅ |
| Technical debt tracking | ❌ | ✅ |
| Quality gate terintegrasi | ❌ | ✅ |
| Gratis private repo | ✅ | ❌ |

**Setup SonarCloud:**

```
1. Login di sonarcloud.io pakai akun GitHub
2. Import repository kamu
3. Organization Settings → Security → Tokens → Generate Token

GitHub Repo → Settings → Secrets → Actions
Name  : SONAR_TOKEN
Value : token-dari-sonarcloud
```

---

## Konfigurasi Lengkap

```yaml
# .omniscan.yml

mode: power

notify:
  telegram: ${{ secrets.TELEGRAM_TOKEN }}

# Wajib diisi untuk Power Mode
tokens:
  snyk: ${{ secrets.SNYK_TOKEN }}
  sonar: ${{ secrets.SONAR_TOKEN }}
  sonar_org: your-sonarcloud-org      # Nama organisasi di SonarCloud
  sonar_project: your-project-key    # Project key di SonarCloud

gate:
  block_on: high
  fail_silently: false
```

---

## Batasan Free Tier

Power Mode menggunakan layanan pihak ketiga yang punya batasan free tier:

| Layanan | Free Tier | Keterangan |
|---|---|---|
| Snyk | 200 test/bulan | ~6-7 scan/hari |
| SonarCloud | Unlimited | Hanya public repo |

> **Tip:** Untuk private repo, pertimbangkan Community Mode yang tidak ada batasan, atau upgrade ke Snyk Team plan.

---

## Contoh Output Notifikasi Telegram

```
⚡ OmniScan Power Report
────────────────────────
Repo    : your-username/your-repo
Branch  : feature/payment
Commit  : a3f92bc

📊 Hasil Scan:
✅ Secret Scan     : Aman
🔴 Dependency      : 2 High (lodash@4.17.20, axios@0.21.1)
   └ Fix: npm update lodash axios
⚠️  Code Quality    : 3 issues (1 High, 2 Medium)
   └ Detail: sonarcloud.io/your-project

❌ Pipeline GAGAL
Merge diblokir — 2 High vulnerability ditemukan.

🔗 Detail: github.com/your-repo/actions/runs/123
📊 SonarCloud: sonarcloud.io/your-project
```

---

## Dashboard SonarCloud

Setelah scan pertama berjalan, kamu bisa akses dashboard di:

```
https://sonarcloud.io/project/overview?id=your-project-key
```

Dashboard menampilkan:
- **Bugs** — Error yang menyebabkan perilaku tidak terduga
- **Vulnerabilities** — Celah keamanan yang bisa dieksploitasi
- **Code Smells** — Kode yang perlu refactor
- **Coverage** — Persentase kode yang dicakup test
- **Duplications** — Kode duplikat yang perlu dikonsolidasi
- **Security Hotspots** — Area kode yang perlu direview manual

---

## Kapan Harus Upgrade ke Power Mode?

Pertimbangkan Power Mode jika:

- [ ] Repo sudah public di GitHub
- [ ] Tim terdiri dari 3+ developer
- [ ] Proyek sudah masuk tahap production
- [ ] Butuh laporan keamanan yang lebih formal
- [ ] Ada kebutuhan compliance atau audit keamanan

---

## Selanjutnya

Kembali ke mode yang lebih sederhana? → [Community Mode](community-mode.md)

Ada pertanyaan? → [Buka Discussion](https://github.com/vuxyn/omniscan/discussions)