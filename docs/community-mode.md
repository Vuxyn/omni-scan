# 🆓 Community Mode

Mode default OmniScan — **gratis, tanpa limit, tanpa API key**.

---

## Cocok untuk Siapa?

- Developer individu atau tim kecil
- Repository private maupun public
- Yang baru mulai dengan DevSecOps
- Yang tidak ingin bergantung pada layanan pihak ketiga

---

## Scanner yang Digunakan

### 1. Gitleaks — Secret Scan

Mendeteksi kredensial yang tidak sengaja terunggah ke repositori.

**Yang bisa dideteksi:**
- API Keys (AWS, Google, GitHub, dll.)
- Password hardcoded
- Private keys & certificates
- Token autentikasi
- Connection strings database

```yaml
# Contoh yang terdeteksi:
AWS_SECRET_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"  # ❌ Terdeteksi
DATABASE_URL = "postgresql://user:password@localhost/db"        # ❌ Terdeteksi
API_KEY = os.environ.get("API_KEY")                            # ✅ Aman
```

---

### 2. npm / pip / composer audit — Dependency Scan

Auto-detect berdasarkan file yang ada di repo:

| File ditemukan | Scanner yang dijalankan |
|---|---|
| `package.json` | `npm audit --audit-level=high` |
| `requirements.txt` | `pip audit -r requirements.txt` |
| `composer.json` | `composer audit` |
| `Gemfile` | `bundle audit check --update` |
| `go.mod` | `govulncheck ./...` |
| `Cargo.toml` | `cargo audit` |

**Yang bisa dideteksi:**
- Library dengan CVE yang diketahui
- Dependency yang sudah tidak dimaintain
- Versi package yang rentan

> Sumber data: NVD (National Vulnerability Database) — sama dengan yang digunakan Snyk, hanya update lebih lambat.

---

### 3. Semgrep — Static Application Security Testing (SAST)

Menganalisis logika kode untuk menemukan pola yang berbahaya.

**Yang bisa dideteksi:**
- SQL Injection
- Cross-Site Scripting (XSS)
- Insecure deserialization
- Path traversal
- Command injection
- Hardcoded secrets dalam kode
- Dan 1000+ rules lainnya

**Framework yang didukung:**
- JavaScript / TypeScript / Next.js / React
- PHP / Laravel
- Python / Django / Flask
- Java / Spring
- Go, Ruby, Rust, dan lainnya

---

## Konfigurasi Lengkap

```yaml
# .omniscan.yml

mode: community

notify:
  telegram: ${{ secrets.TELEGRAM_TOKEN }}   # Opsional
  # email: ${{ secrets.EMAIL }}             # Coming soon

gate:
  block_on: high      # Threshold untuk block merge
                      # Opsi: low | medium | high | critical
  fail_silently: false  # true = scan jalan tapi tidak block merge
```

### Penjelasan `block_on`

| Nilai | Artinya |
|---|---|
| `critical` | Hanya block jika ada kerentanan Critical |
| `high` | Block jika ada High atau Critical *(rekomendasi)* |
| `medium` | Block jika ada Medium, High, atau Critical |
| `low` | Block untuk semua level kerentanan |

---

## Perbandingan dengan Power Mode

| Aspek | Community Mode | Power Mode |
|---|:---:|:---:|
| API Key dibutuhkan | ❌ Tidak perlu | ✅ Perlu |
| Private repo | ✅ | ✅ Public saja (gratis) |
| Limit scan | ❌ Tidak ada | ⚠️ Ada (Snyk free tier) |
| Transitive dependency | ❌ | ✅ |
| Fix suggestion | ❌ | ✅ |
| Dashboard | ❌ | ✅ SonarCloud |
| Data keluar dari runner | ❌ Tidak | ✅ Ya |
| Biaya | Rp 0 selamanya | Rp 0 (public repo) |

---

## Contoh Output Notifikasi Telegram

```
🔒 OmniScan Report
──────────────────
Repo    : your-username/your-repo
Branch  : feature/payment
Commit  : a3f92bc

📊 Hasil Scan:
🔴 Secret Scan   : 1 issue ditemukan
✅ Dependency    : Aman
⚠️  Code Quality  : 2 medium issues

❌ Pipeline GAGAL
Merge diblokir — fix issues di atas dulu.

🔗 Detail: github.com/your-repo/actions/runs/123
```

---

## Tips Penggunaan

**Jika pipeline gagal karena false positive:**

```yaml
# Tambahkan pengecualian di .omniscan.yml
gate:
  block_on: high
  ignore:
    - path: "tests/**"        # Abaikan folder tests
    - rule: "generic.secret"  # Abaikan rule tertentu
```

**Jika ingin scan hanya saat Pull Request:**

```yaml
# Di .github/workflows/omniscan.yml
on:
  pull_request:
    branches: [ main, production ]
  # Hapus bagian push: jika tidak mau scan di setiap push
```

---

## Selanjutnya

Ingin deteksi lebih powerful? → [Power Mode](power-mode.md)