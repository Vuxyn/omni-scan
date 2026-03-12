#!/bin/bash
# core/notify/telegram.sh
# Kirim hasil scan ke Telegram Bot

# ── Cek token ────────────────────────────────────────────────────
if [ -z "$TELEGRAM_TOKEN" ]; then
  echo "TELEGRAM_TOKEN tidak ditemukan, notifikasi dilewati."
  exit 0
fi

if [ -z "$TELEGRAM_CHAT_ID" ]; then
  echo "TELEGRAM_CHAT_ID tidak ditemukan, notifikasi dilewati."
  exit 0
fi

# ── Format hasil scan ────────────────────────────────────────────
format_result() {
  if [ "$1" == "success" ]; then
    echo "✅ PASSED"
  elif [ "$1" == "failure" ]; then
    echo "❌ FAILED"
  else
    echo "⏭️ SKIPPED"
  fi
}

SECRET_STATUS=$(format_result "$SECRET_RESULT")
DEP_STATUS=$(format_result "$DEP_RESULT")
SAST_STATUS=$(format_result "$SAST_RESULT")

# ── Status pipeline keseluruhan ──────────────────────────────────
if [ "$PIPELINE_STATUS" == "true" ]; then
  OVERALL="❌ PIPELINE FAILED — Merge diblokir"
else
  OVERALL="✅ PIPELINE PASSED — Merge diizinkan"
fi

# ── Mode label ───────────────────────────────────────────────────
if [ "$MODE" == "power" ]; then
  MODE_LABEL="⚡ Power Mode"
else
  MODE_LABEL="🆓 Community Mode"
fi

# ── Short commit hash ────────────────────────────────────────────
SHORT_COMMIT="${COMMIT:0:7}"

# ── Susun pesan ──────────────────────────────────────────────────
MESSAGE="🔒 *OmniScan Report*
━━━━━━━━━━━━━━━━━━━━
📁 *Repo*    : \`$REPO\`
🌿 *Branch*  : \`$BRANCH\`
🔖 *Commit*  : \`$SHORT_COMMIT\`
🔧 *Mode*    : $MODE_LABEL
📦 *Framework*: \`$FRAMEWORK\`

📊 *Hasil Scan:*
🔑 Secret Scan  : $SECRET_STATUS
📦 Dependency   : $DEP_STATUS
🛡️ Code Quality : $SAST_STATUS

$OVERALL

🔗 [Lihat Detail]($RUN_URL)"

# ── Kirim ke Telegram ────────────────────────────────────────────
RESPONSE=$(curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendMessage" \
  -H "Content-Type: application/json" \
  -d "{
    \"chat_id\": \"$TELEGRAM_CHAT_ID\",
    \"text\": \"$MESSAGE\",
    \"parse_mode\": \"Markdown\",
    \"disable_web_page_preview\": true
  }")

# ── Cek response ─────────────────────────────────────────────────
OK=$(echo "$RESPONSE" | grep -o '"ok":true')
if [ -n "$OK" ]; then
  echo "Notifikasi Telegram berhasil dikirim."
else
  echo "Gagal kirim notifikasi Telegram."
  echo "Response: $RESPONSE"
fi