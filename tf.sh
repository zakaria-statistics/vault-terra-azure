#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------
# Config (you can override via environment)
# ---------------------------------------------
: "${VAULT_ADDR:=http://127.0.0.1:8200}"     # Vault dev default
: "${VAULT_TOKEN:?Set VAULT_TOKEN to a token that can read kv/data/azure/sp}"

VAULT_MOUNT="${VAULT_MOUNT:-kv}"             # your KV v2 mount path
VAULT_AZ_PATH="${VAULT_AZ_PATH:-azure/sp}"   # kv/<this>

TF_BIN="${TF_BIN:-terraform}"                 # terraform binary name/path

# ---------------------------------------------
# Helpers
# ---------------------------------------------
die() { echo "ERROR: $*" >&2; exit 1; }

fetch_kv_v2() {
  local mount="$1" name="$2"
  curl -sSf -H "X-Vault-Token: $VAULT_TOKEN" \
    "$VAULT_ADDR/v1/$mount/data/$name"
}

# ---------------------------------------------
# Fetch Azure SP from Vault
# ---------------------------------------------
AZ_JSON="$(fetch_kv_v2 "$VAULT_MOUNT" "$VAULT_AZ_PATH" 2>/tmp/vault_err || true)"

if [[ -z "${AZ_JSON:-}" ]]; then
  echo "Vault error details:"
  cat /tmp/vault_err || true
  echo
  die "Failed to fetch $VAULT_MOUNT/data/$VAULT_AZ_PATH from Vault. 
Make sure:
  - VAULT_ADDR/VAULT_TOKEN are correct
  - Your token policy allows: path \"$VAULT_MOUNT/data/$VAULT_AZ_PATH\" { capabilities = [\"read\"] }"
fi

# Use jq directly; -e makes jq exit non-zero if the path is missing/null
ARM_TENANT_ID=$(jq -er '.data.data.tenant_id'       <<<"$AZ_JSON") || die "tenant_id missing"
ARM_SUBSCRIPTION_ID=$(jq -er '.data.data.subscription_id' <<<"$AZ_JSON") || die "subscription_id missing"
ARM_CLIENT_ID=$(jq -er '.data.data.client_id'       <<<"$AZ_JSON") || die "client_id missing"
ARM_CLIENT_SECRET=$(jq -er '.data.data.client_secret'   <<<"$AZ_JSON") || die "client_secret missing"


# Optional: light log (no secrets)
echo "[vault→tf] Loaded Azure creds (tenant=${ARM_TENANT_ID:0:8}.., client_id=${ARM_CLIENT_ID:0:8}..)"

# ---------------------------------------------
# Run Terraform with ephemeral env only
# ---------------------------------------------
# If your Terraform also uses the Vault provider, we pass VAULT_* to that process, too.
# Nothing is exported in the parent shell; no cleanup needed.
exec env \
  ARM_TENANT_ID="$ARM_TENANT_ID" \
  ARM_SUBSCRIPTION_ID="$ARM_SUBSCRIPTION_ID" \
  ARM_CLIENT_ID="$ARM_CLIENT_ID" \
  ARM_CLIENT_SECRET="$ARM_CLIENT_SECRET" \
  VAULT_ADDR="$VAULT_ADDR" \
  VAULT_TOKEN="$VAULT_TOKEN" \
  "$TF_BIN" "$@"
