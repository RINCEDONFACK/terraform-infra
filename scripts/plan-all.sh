#!/usr/bin/env bash
# Fait le plan de toutes les couches de prod, puis vérifie chaque plan avec les règles OPA de policies/opa.
set -euo pipefail
cd "$(dirname "$0")/../environments/prod"

terragrunt run-all plan -out=tfplan.binary --terragrunt-non-interactive

for layer in 0*/; do
  echo "==> règles OPA : $layer"
  (cd "$layer" && terragrunt show -json tfplan.binary > plan.json)
  conftest test "${layer}plan.json" --policy ../../policies/opa --all-namespaces
done
