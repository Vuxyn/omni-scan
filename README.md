# 🔒 OmniScan

**All-in-One DevSecOps pipeline. Zero config. Fully free.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![GitHub Actions](https://img.shields.io/badge/Powered%20by-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![Security: DevSecOps](https://img.shields.io/badge/Security-DevSecOps-green)](docs/getting-started.md)
[![Mode: Community](https://img.shields.io/badge/Mode-Community%20%7C%20Power-orange)](docs/community-mode.md)

---

Detect secrets, vulnerable dependencies, and code vulnerabilities — automatically, on every push and pull request.

```
Secret Scan   →  Gitleaks
Dependency    →  npm / pip / composer audit
Code Quality  →  Semgrep
Notification  →  Telegram
```

---

## Quick Start

**1. Copy dua file ke repo kamu:**

```bash
cp .github/workflows/omniscan.yml your-repo/.github/workflows/
cp .omniscan.yml your-repo/
```

**2. Pilih mode di `.omniscan.yml`:**

```yaml
mode: community   # tidak perlu API key apapun

notify:
  telegram: ${{ secrets.TELEGRAM_TOKEN }}

gate:
  block_on: high
```

**3. Push:**

```bash
git add . && git commit -m "feat: add OmniScan" && git push
```

Pipeline langsung jalan. ✅

---

## Dual Mode

| | Community | Power |
|---|:---:|:---:|
| Secret Scan (Gitleaks) | ✅ | ✅ |
| Dependency Scan | npm/pip audit | Snyk |
| Code Quality | Semgrep | SonarCloud |
| Private repo | ✅ | ❌ |
| API key required | ❌ | ✅ |
| Biaya | Gratis | Gratis* |

*Gratis untuk public repo

---

## Docs

- [Getting Started](docs/getting-started.md) — Setup lengkap
- [Community Mode](docs/community-mode.md) — Default, tanpa API key
- [Power Mode](docs/power-mode.md) — Snyk + SonarCloud

---

## Roadmap

- [x] Community Mode — Gitleaks + audit + Semgrep
- [x] Auto-detect framework (Next.js, Laravel, Python, dll.)
- [x] Quality gate — block merge otomatis
- [x] Notifikasi Telegram
- [ ] Power Mode — Snyk + SonarCloud
- [ ] GitHub App — install 1 klik tanpa copy file
- [ ] PR comment otomatis dengan detail hasil scan
- [ ] Web dashboard

---

## Contributing

Kontribusi sangat disambut!

```bash
git clone https://github.com/vuxyn/omni-scan.git
cd omni-scan

# Buat branch baru
git checkout -b feature/your-feature

# Submit Pull Request
```

Lihat [CONTRIBUTING.md](CONTRIBUTING.md) untuk panduan lengkap.

---

## License

MIT — bebas digunakan, dimodifikasi, dan didistribusikan.