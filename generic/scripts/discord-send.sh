#!/usr/bin/env bash
# Envia uma mensagem para um webhook do Discord, com anexos opcionais.
# Uso: discord-send.sh <URL_DO_WEBHOOK> <payload.json> [arquivo1 arquivo2 ...]
# payload.json segue o formato do Execute Webhook (content e/ou embeds).
set -euo pipefail
url="$1"; payload="$2"; shift 2
args=(-sS --fail-with-body -F "payload_json=<${payload}")
i=0
for f in "$@"; do
  args+=(-F "files[${i}]=@${f}")
  i=$((i + 1))
done
curl "${args[@]}" "${url}?wait=true" > /dev/null
echo "ok: enviado (${i} anexo(s))"
