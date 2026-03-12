# Contributing to OmniScan

Terima kasih sudah tertarik berkontribusi! 🎉

OmniScan adalah proyek open source dan setiap kontribusi sangat berarti — baik itu bug fix, fitur baru, perbaikan dokumentasi, atau sekedar melaporkan issue.

---

## Cara Berkontribusi

### 1. Laporkan Bug

Temukan bug? Buka issue di [GitHub Issues](https://github.com/vuxyn/omni-scan/issues) dengan informasi berikut:

```
- Deskripsi bug
- Langkah untuk mereproduksi
- Expected behavior vs actual behavior
- Screenshot / log error (jika ada)
- OS & versi tools yang digunakan
```

### 2. Usulkan Fitur

Punya ide fitur baru? Buka [Discussion](https://github.com/vuxyn/omni-scan/discussions) dan ceritakan:

```
- Masalah apa yang ingin diselesaikan
- Solusi yang kamu bayangkan
- Alternatif lain yang sudah dipertimbangkan
```

### 3. Submit Pull Request

```bash
# 1. Fork repo ini
# 2. Clone fork kamu
git clone https://github.com/USERNAME/omni-scan.git
cd omni-scan

# 3. Buat branch baru
git checkout -b fix/nama-bug
# atau
git checkout -b feat/nama-fitur

# 4. Buat perubahan kamu

# 5. Commit dengan pesan yang jelas
git commit -m "fix: perbaiki deteksi framework Python"
git commit -m "feat: tambah support untuk Go modules"
git commit -m "docs: update panduan Power Mode"

# 6. Push ke fork kamu
git push origin fix/nama-bug

# 7. Buka Pull Request ke branch main
```

---

## Area yang Butuh Kontribusi

Kamu bisa mulai dari sini:

- **Tambah framework baru** di `core/detect/framework.sh`
- **Tambah scanner baru** di `core/scanners/`
- **Buat template baru** di `templates/` (Vue, Django, Spring, dll.)
- **Perbaiki dokumentasi** di `docs/`
- **Tambah contoh project** di `examples/`
- **Terjemahkan docs** ke bahasa lain

Lihat [open issues](https://github.com/vuxyn/omni-scan/issues) untuk task yang sudah terdaftar.

---

## Struktur Kode

```
core/detect/framework.sh    ← logika auto-detect framework
core/scanners/secret.sh     ← Gitleaks runner
core/scanners/dependency.sh ← npm/pip/composer audit
core/scanners/sast.sh       ← Semgrep / SonarCloud
core/notify/telegram.sh     ← pengiriman notifikasi Telegram
modes/community.yml         ← konfigurasi Community Mode
modes/power.yml             ← konfigurasi Power Mode
```

---

## Panduan Penulisan Commit

OmniScan menggunakan [Conventional Commits](https://www.conventionalcommits.org/):

| Prefix | Digunakan untuk |
|---|---|
| `feat:` | Fitur baru |
| `fix:` | Bug fix |
| `docs:` | Perubahan dokumentasi |
| `refactor:` | Refactor kode tanpa perubahan behavior |
| `chore:` | Maintenance, update dependency |
| `test:` | Tambah atau perbaiki test |

Contoh:
```bash
git commit -m "feat: tambah support Ruby on Rails"
git commit -m "fix: perbaiki false positive Gitleaks di folder tests"
git commit -m "docs: tambah contoh konfigurasi Power Mode"
```

---

## Code of Conduct

- Bersikap respectful ke semua kontributor
- Kritik pada kode, bukan pada orangnya
- Setiap level pengalaman disambut — dari pemula hingga senior

---

Punya pertanyaan? Buka [Discussion](https://github.com/vuxyn/omni-scan/discussions) atau langsung mention di issue. 🙌