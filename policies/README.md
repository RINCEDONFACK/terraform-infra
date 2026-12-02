# policies

Deux contrôles automatiques avant toute modification :

- **opa/** : trois règles vérifiées sur le plan Terraform (`make plan`) :
  - `deny_sg_open_to_world` : seuls les ports 80 et 443 peuvent être ouverts à tout internet ;
  - `deny_public_rds` : une base de données n'est jamais publique ni non chiffrée ;
  - `require_tags` : chaque ressource porte les étiquettes Project, Environment, ManagedBy, Owner, CostCenter.
- **checkov/** : analyse des bonnes pratiques AWS sur le code (`make security`).
