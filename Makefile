# Commandes principales. Exemple : make plan   ou   make apply LAYER=01-network
LAYER ?=

.PHONY: help init fmt validate plan apply drift security clean

help: ## Affiche cette aide
	@grep -E '^[a-z]+:.*## ' Makefile | awk 'BEGIN {FS = ":.*## "}; {printf "  %-10s %s\n", $$1, $$2}'

init: ## Prépare le poste et initialise les couches de prod
	scripts/init.sh

fmt: ## Met en forme tout le code
	scripts/fmt-validate.sh --fix

validate: ## Vérifie la mise en forme, la validité et le lint des modules
	scripts/fmt-validate.sh

plan: ## Plan de toutes les couches de prod + règles OPA
	scripts/plan-all.sh

apply: ## Applique une couche : make apply LAYER=01-network
	scripts/apply-stack.sh $(LAYER)

drift: ## Compare l'infrastructure réelle au code (détection de dérive)
	scripts/drift-detect.sh

security: ## Analyse de sécurité du code (Checkov)
	checkov --config-file policies/checkov/.checkov.yaml

clean: ## Supprime les caches et les plans
	find . -type d \( -name .terragrunt-cache -o -name .terraform \) -prune -exec rm -rf {} +
	find . -type f \( -name 'tfplan.binary' -o -name 'plan.json' \) -delete
	rm -rf drift-logs drift-report.md
