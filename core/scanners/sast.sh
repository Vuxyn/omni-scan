#!/bin/bash
# core/scanners/sast.sh
# Run SAST based on framework and mode

FRAMEWORK="${FRAMEWORK:-unknown}"
BLOCK_ON="${BLOCK_ON:-high}"
MODE="${MODE:-community}"
FAILED=false

echo "----------------------------------------"
echo "SAST Scan"
echo "Framework : $FRAMEWORK"
echo "Mode      : $MODE"
echo "Block on  : $BLOCK_ON"
echo "----------------------------------------"

# ── Community Mode (Semgrep) 
if [ "$MODE" == "community" ]; then

  # Install Semgrep
  pip install semgrep --quiet

  # Pilih ruleset berdasarkan framework
  case "$FRAMEWORK" in
    nextjs|react)
      RULESET="p/react p/javascript p/typescript p/owasp-top-ten"
      ;;
    nodejs)
      RULESET="p/nodejs p/javascript p/owasp-top-ten"
      ;;
    laravel|php)
      RULESET="p/php p/laravel p/owasp-top-ten"
      ;;
    django)
      RULESET="p/django p/python p/owasp-top-ten"
      ;;
    flask|python)
      RULESET="p/flask p/python p/owasp-top-ten"
      ;;
    rails|ruby)
      RULESET="p/ruby p/rails p/owasp-top-ten"
      ;;
    go)
      RULESET="p/golang p/owasp-top-ten"
      ;;
    rust)
      RULESET="p/rust"
      ;;
    java)
      RULESET="p/java p/spring p/owasp-top-ten"
      ;;
    *)
      RULESET="p/owasp-top-ten p/secrets"
      ;;
  esac

  echo "Ruleset: $RULESET"

  # Mapping severity untuk Semgrep
  case "$BLOCK_ON" in
    critical) SEVERITY="ERROR" ;;
    high)     SEVERITY="ERROR" ;;
    medium)   SEVERITY="WARNING" ;;
    low)      SEVERITY="INFO" ;;
    *)        SEVERITY="ERROR" ;;
  esac

  # Jalankan Semgrep
  semgrep \
    --config $RULESET \
    --severity "$SEVERITY" \
    --json \
    --output /tmp/sast-report.json \
    --error \
    . 2>&1

  EXIT_CODE=$?

  if [ $EXIT_CODE -ne 0 ]; then
    echo "Semgrep found issues at severity: $SEVERITY"
    FAILED=true
  fi

# ── Power Mode (SonarCloud) 
# SonarCloud dihandle langsung oleh GitHub Action di omniscan.yml
# Script ini hanya sebagai fallback jika dipanggil manual
elif [ "$MODE" == "power" ]; then

  if [ -z "$SONAR_TOKEN" ]; then
    echo "SONAR_TOKEN tidak ditemukan."
    echo "Pastikan SONAR_TOKEN sudah diset di GitHub Secrets."
    exit 1
  fi

  echo "SonarCloud scan dihandle oleh SonarSource/sonarcloud-github-action."
  echo "Lihat konfigurasi di .github/workflows/omniscan.yml"
  exit 0

fi

# ── Final Result 
echo "----------------------------------------"
if [ "$FAILED" = true ]; then
  echo "SAST Scan: FAILED"
  exit 1
else
  echo "SAST Scan: PASSED"
  exit 0
fi