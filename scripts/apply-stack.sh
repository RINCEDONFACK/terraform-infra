#!/usr/bin/env bash
# Applique une seule couche de prod, après avoir montré le plan et demandé confirmation.
# Usage : scripts/apply-stack.sh 01-network
set -euo pipefail
LAYER="${1:?Donner la couche, par exemple 01-network}"
cd "$(dirname "$0")/../environments/prod/$LAYER"

terragrunt plan -out=tfplan.binary
read -r -p "Appliquer ce plan en PROD ? Retaper le nom de la couche ($LAYER) : " answer
[[ "$answer" == "$LAYER" ]] || { echo "Annulé."; exit 1; }
terragrunt apply tfplan.binary
