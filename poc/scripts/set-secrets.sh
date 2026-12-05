#!/usr/bin/env bash
# Stores the portal's secrets in Azure Key Vault. Values are read from the terminal and never written to disk or Git.
set -euo pipefail
ADDR=$(kubectl -n gateway get gateway platform -o jsonpath='{.status.addresses[0].value}')
BASE_URL="${PORTAL_BASE_URL:-http://$ADDR}"
echo "Portal URL: $BASE_URL"
echo "Create a GitHub OAuth App (Settings → Developer settings → OAuth Apps):"
echo "  Homepage URL:  $BASE_URL"
echo "  Callback URL:  $BASE_URL/api/auth/github/handler/frame"
read -r -p "OAuth client id: " CLIENT_ID
read -r -s -p "OAuth client secret: " CLIENT_SECRET; echo
read -r -s -p "Fine-grained GitHub token (read-only: contents, metadata) for catalog ingestion: " GH_READ_TOKEN; echo
KV="${KEY_VAULT_NAME:?set KEY_VAULT_NAME (terraform output key_vault_name in the platform POC)}"
put() { az keyvault secret set --vault-name "$KV" -n "$1" --value "$2" -o none; echo "stored $1"; }
put portal-github-oauth-client-id "$CLIENT_ID"
put portal-github-oauth-client-secret "$CLIENT_SECRET"
put portal-github-token "$GH_READ_TOKEN"
put portal-postgres-password "$(openssl rand -base64 30 | tr -d '/+=')"
put portal-base-url "$BASE_URL"
