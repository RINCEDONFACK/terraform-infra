#!/usr/bin/env bash
# Vérifie le code sans compte AWS : mise en forme, validation et lint de chaque module.
# Usage : scripts/fmt-validate.sh          (vérifie)
#         scripts/fmt-validate.sh --fix    (corrige la mise en forme)
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ "${1:-}" == "--fix" ]]; then
  terraform fmt -recursive
  terragrunt hclfmt
  exit 0
fi

terraform fmt -recursive -check -diff
for dir in modules/*/ bootstrap/remote-state/; do
  echo "==> $dir"
  terraform -chdir="$dir" init -backend=false -input=false >/dev/null
  terraform -chdir="$dir" validate
  tflint --chdir="$dir" --config "$PWD/.tflint.hcl"
done
