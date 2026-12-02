# security-groups

Les six pare-feu de l'application :

| Groupe | Accepte | Depuis |
|---|---|---|
| alb_public | 80, 443 | internet |
| frontend | 80 (Traefik) | alb_public |
| alb_internal | 80 | frontend |
| backend | 80 (Traefik) | alb_internal |
| database | 5432 | backend, bastion |
| bastion | rien | (accès par SSM) |
