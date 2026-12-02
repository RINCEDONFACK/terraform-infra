#!/usr/bin/env bash
# Détection de dérive : compare l'infrastructure réelle sur AWS au code, couche par couche.
# Une dérive, c'est une ressource modifiée en dehors de Terraform (à la main dans la console AWS, par un script...).
#
# Code de sortie : 0 = aucune dérive, 2 = dérive trouvée (liste dans drift-report.md), 1 = erreur.
# Ne modifie rien : seulement des plans, sans verrou (-lock=false) pour ne jamais bloquer un apply en cours.
set -uo pipefail
cd "$(dirname "$0")/.."

mkdir -p drift-logs
report=drift-report.md
: > "$report"
drifted=0

for layer in global/kms global/route53 global/iam environments/prod/0*/; do
  layer="${layer%/}"
  log="drift-logs/$(echo "$layer" | tr '/' '_').log"

  terragrunt plan -detailed-exitcode -lock=false -input=false -no-color \
    --terragrunt-working-dir "$layer" --terragrunt-non-interactive > "$log" 2>&1
  code=$?

  case $code in
    0) echo "OK      $layer" ;;
    2)
      echo "DÉRIVE  $layer"
      drifted=1
      # Le résumé du plan : quelles ressources changeraient, et la ligne "Plan: x to add, y to change, z to destroy".
      {
        echo "### \`$layer\`"
        echo '```'
        grep -E '^\s+# .* (will|must) be|^Plan:' "$log"
        echo '```'
      } >> "$report"
      ;;
    *)
      echo "ERREUR  $layer (détails : $log)"
      tail -20 "$log"
      exit 1
      ;;
  esac
done

if [[ $drifted -eq 1 ]]; then
  echo
  echo "Dérive trouvée : voir $report"
  exit 2
fi
echo
echo "Aucune dérive : l'infrastructure correspond au code."
