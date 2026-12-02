#!/usr/bin/env bash
# Prépare le poste (hooks pre-commit, plugins tflint) puis initialise toutes les couches de prod.
set -euo pipefail
cd "$(dirname "$0")/.."

pre-commit install
tflint --init
terragrunt run-all init --terragrunt-working-dir environments/prod --terragrunt-non-interactive
