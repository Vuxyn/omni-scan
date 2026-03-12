#!/bin/bash
# core/scanners/secret.sh
# Run secret scan using Gitleaks

FAILED=false

echo "----------------------------------------"
echo "Secret Scan — Gitleaks"
echo "----------------------------------------"

# ── Install Gitleaks ─────────────────────────────────────────────
if ! command -v gitleaks &> /dev/null; then
  echo "Installing Gitleaks..."

  GITLEAKS_VERSION="8.18.4"
  OS="linux"
  ARCH="x64"

  curl -sSL \
    "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_${OS}_${ARCH}.tar.gz" \
    -o /tmp/gitleaks.tar.gz

  tar -xzf /tmp/gitleaks.tar.gz -C /tmp
  mv /tmp/gitleaks /usr/local/bin/gitleaks
  chmod +x /usr/local/bin/gitleaks

  echo "Gitleaks installed: $(gitleaks version)"
else
  echo "Gitleaks already installed: $(gitleaks version)"
fi

# ── Jalankan Gitleaks ────────────────────────────────────────────
echo ""
echo "Scanning repository for secrets..."

gitleaks detect \
  --source="." \
  --redact \
  --report-format=json \
  --report-path=/tmp/secret-report.json \
  --log-level=warn \
  2>&1

EXIT_CODE=$?

# ── Evaluasi Hasil ───────────────────────────────────────────────
echo ""
if [ $EXIT_CODE -ne 0 ]; then
  echo "----------------------------------------"
  echo "Secret Scan: FAILED"
  echo "Secrets ditemukan di repositori!"
  echo ""

  # Tampilkan ringkasan hasil (tanpa nilai asli karena --redact)
  if [ -f "/tmp/secret-report.json" ]; then
    TOTAL=$(cat /tmp/secret-report.json | grep -o '"RuleID"' | wc -l)
    echo "Total secrets terdeteksi: $TOTAL"
    echo ""
    echo "Lokasi yang terdeteksi:"
    cat /tmp/secret-report.json | \
      grep -E '"File"|"RuleID"|"StartLine"' | \
      sed 's/  */ /g' | \
      head -30
  fi

  echo ""
  echo "Langkah selanjutnya:"
  echo "1. Hapus secret dari kode"
  echo "2. Tambahkan ke environment variable atau GitHub Secrets"
  echo "3. Jika sudah terlanjur push, rotate credential tersebut"
  echo "----------------------------------------"
  FAILED=true
else
  echo "----------------------------------------"
  echo "Secret Scan: PASSED"
  echo "Tidak ada secret yang terdeteksi."
  echo "----------------------------------------"
fi

# ── Final Result ─────────────────────────────────────────────────
if [ "$FAILED" = true ]; then
  exit 1
else
  exit 0
fi