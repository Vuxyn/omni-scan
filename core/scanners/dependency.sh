#!/bin/bash
# core/scanners/dependency.sh
# Run dependency scan based on framework and mode

FRAMEWORK="${FRAMEWORK:-unknown}"
BLOCK_ON="${BLOCK_ON:-high}"
MODE="${MODE:-community}"
FAILED=false

echo "----------------------------------------"
echo "Dependency Scan"
echo "Framework : $FRAMEWORK"
echo "Mode      : $MODE"
echo "Block on  : $BLOCK_ON"
echo "----------------------------------------"

# ── Mapping severity threshold 
# npm audit severity levels: critical, high, moderate, low
map_severity_npm() {
  case "$1" in
    critical) echo "critical" ;;
    high)     echo "high" ;;
    medium)   echo "moderate" ;;
    low)      echo "low" ;;
    *)        echo "high" ;;
  esac
}

# ── Community Mode 
if [ "$MODE" == "community" ]; then

  case "$FRAMEWORK" in

    nextjs|react|nodejs)
      echo "Running: npm audit"
      SEVERITY=$(map_severity_npm "$BLOCK_ON")
      npm audit --audit-level="$SEVERITY" --json > /tmp/dep-report.json 2>&1
      EXIT_CODE=$?
      if [ $EXIT_CODE -ne 0 ]; then
        echo "npm audit found vulnerabilities at level: $SEVERITY"
        FAILED=true
      fi
      ;;

    laravel|php)
      echo "Running: composer audit"
      # Install composer jika belum ada
      if ! command -v composer &> /dev/null; then
        php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
        php composer-setup.php --quiet
        mv composer.phar /usr/local/bin/composer
      fi
      composer audit --format=json > /tmp/dep-report.json 2>&1
      EXIT_CODE=$?
      if [ $EXIT_CODE -ne 0 ]; then
        echo "composer audit found vulnerabilities"
        FAILED=true
      fi
      ;;

    django|flask|python)
      echo "Running: pip audit"
      pip install pip-audit --quiet
      pip-audit -r requirements.txt --format json -o /tmp/dep-report.json 2>&1
      EXIT_CODE=$?
      if [ $EXIT_CODE -ne 0 ]; then
        echo "pip audit found vulnerabilities"
        FAILED=true
      fi
      ;;

    rails|ruby)
      echo "Running: bundle audit"
      gem install bundler-audit --quiet
      bundle-audit check --update --format json > /tmp/dep-report.json 2>&1
      EXIT_CODE=$?
      if [ $EXIT_CODE -ne 0 ]; then
        echo "bundle audit found vulnerabilities"
        FAILED=true
      fi
      ;;

    go)
      echo "Running: govulncheck"
      go install golang.org/x/vuln/cmd/govulncheck@latest
      govulncheck ./... > /tmp/dep-report.json 2>&1
      EXIT_CODE=$?
      if [ $EXIT_CODE -ne 0 ]; then
        echo "govulncheck found vulnerabilities"
        FAILED=true
      fi
      ;;

    rust)
      echo "Running: cargo audit"
      cargo install cargo-audit --quiet
      cargo audit --json > /tmp/dep-report.json 2>&1
      EXIT_CODE=$?
      if [ $EXIT_CODE -ne 0 ]; then
        echo "cargo audit found vulnerabilities"
        FAILED=true
      fi
      ;;

    *)
      echo "Framework '$FRAMEWORK' tidak dikenali, dependency scan dilewati."
      ;;

  esac

# ── Power Mode (Snyk) ────────────────────────────────────────────
elif [ "$MODE" == "power" ]; then

  if [ -z "$SNYK_TOKEN" ]; then
    echo "SNYK_TOKEN tidak ditemukan, dependency scan dilewati."
    exit 0
  fi

  # Install Snyk CLI
  npm install -g snyk --quiet
  snyk auth "$SNYK_TOKEN"

  case "$FRAMEWORK" in

    nextjs|react|nodejs)
      echo "Running: snyk test (Node.js)"
      snyk test --severity-threshold="$BLOCK_ON" --json > /tmp/dep-report.json 2>&1
      ;;

    laravel|php)
      echo "Running: snyk test (PHP/Composer)"
      snyk test --severity-threshold="$BLOCK_ON" --json > /tmp/dep-report.json 2>&1
      ;;

    django|flask|python)
      echo "Running: snyk test (Python)"
      snyk test --severity-threshold="$BLOCK_ON" --json > /tmp/dep-report.json 2>&1
      ;;

    rails|ruby)
      echo "Running: snyk test (Ruby)"
      snyk test --severity-threshold="$BLOCK_ON" --json > /tmp/dep-report.json 2>&1
      ;;

    go)
      echo "Running: snyk test (Go)"
      snyk test --severity-threshold="$BLOCK_ON" --json > /tmp/dep-report.json 2>&1
      ;;

    *)
      echo "Running: snyk test (generic)"
      snyk test --severity-threshold="$BLOCK_ON" --json > /tmp/dep-report.json 2>&1
      ;;

  esac

  EXIT_CODE=$?
  if [ $EXIT_CODE -ne 0 ]; then
    echo "Snyk found vulnerabilities at level: $BLOCK_ON"
    FAILED=true
  fi

fi

# ── Final Result ─────────────────────────────────────────────────
echo "----------------------------------------"
if [ "$FAILED" = true ]; then
  echo "Dependency Scan: FAILED"
  exit 1
else
  echo "Dependency Scan: PASSED"
  exit 0
fi