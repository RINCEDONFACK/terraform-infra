# terraform-infra

L'infrastructure AWS du projet, décrite avec Terraform et Terragrunt. Un seul environnement : **prod**.

## Ce qui est créé

```
                 internet
                    │
          WAF + HTTPS (06-edge)
                    │
        load balancer public ──► serveurs frontend (Traefik :80)
                                        │
                              load balancer interne ──► serveurs backend (Traefik :80)
                                                               │
                                                     base PostgreSQL (03-database)
```

Les serveurs frontend et backend (Ubuntu 24.04) sont ensuite configurés par
[ansible-infra](https://github.com/RINCEDONFACK/ansible-infra), avec les mêmes rôles que pour un VPS : comptes,
pare-feu, SSH, fail2ban, durcissement du noyau, Docker et Traefik. Ansible les trouve par leur étiquette
(`AnsibleGroup=web`) et s'y connecte en SSH à travers AWS Systems Manager, sans aucun port SSH ouvert sur internet.

Tout est dans un VPC sur 2 zones : sous-réseaux **public** (load balancers, NAT), **app** (serveurs, sans IP
publique) et **data** (base, sans accès internet).

## Organisation

```
terraform-infra/
├── root.hcl                  # compte AWS, région, état Terraform : commun à tout
├── bootstrap/remote-state/   # à lancer une fois : bucket S3 + table DynamoDB pour l'état
├── modules/                  # les briques réutilisables (vpc, alb, rds, waf…)
├── global/                   # ressources du compte : clé KMS, zone DNS, rôles GitHub
├── environments/prod/
│   ├── env.hcl               # les valeurs de prod (tailles, nombre de serveurs, domaine…)
│   ├── 01-network/           # VPC
│   ├── 02-security/          # security groups, bastion, bucket des journaux
│   ├── 03-database/          # PostgreSQL
│   ├── 04-backend/           # load balancer interne + serveurs backend
│   ├── 05-frontend/          # load balancer public + serveurs frontend
│   ├── 06-edge/              # certificat HTTPS, nom de domaine, WAF
│   └── 07-monitoring/        # alertes par e-mail
├── policies/                 # règles de sécurité vérifiées automatiquement (OPA, Checkov)
├── scripts/  Makefile        # commandes du quotidien
└── .github/workflows/        # plan sur chaque pull request, apply après fusion
```

Chaque dossier de couche contient un `terragrunt.hcl` : il dit quel module utiliser et d'où viennent les valeurs (de
`env.hcl` ou des couches précédentes). Quand une couche assemble plusieurs modules, le code est dans son `main.tf`.

## Première mise en place

Outils : Terraform (version dans `.terraform-version`), Terragrunt (`.terragrunt-version`), AWS CLI, tflint, conftest.

1. Remplacer dans `root.hcl` : `account_id` et `state_bucket`. Dans `global/route53` et `env.hcl` : le domaine et
   l'e-mail d'alerte.
2. Créer l'emplacement de l'état : voir `bootstrap/remote-state/README.md`.
3. Créer les ressources du compte, dans cet ordre :
   ```bash
   cd global/kms && terragrunt apply
   cd ../route53 && terragrunt apply   # puis donner les name_servers affichés au registrar du domaine
   cd ../iam && terragrunt apply
   ```
4. Créer la prod, couche par couche, dans l'ordre : `make apply LAYER=01-network`, puis 02, 03… jusqu'à 07.
5. Configurer les serveurs avec ansible-infra : `make site INVENTORY=inventories/aws/aws_ec2.yml`. À relancer quand
   l'Auto Scaling ajoute des serveurs.

## Au quotidien

```bash
make validate   # vérifie le code (sans compte AWS)
make plan       # montre ce qui changerait en prod, et vérifie les règles de sécurité
make apply LAYER=04-backend
make drift      # vérifie que l'infrastructure réelle correspond toujours au code
make help       # toutes les commandes
```

## Détection de dérive

Une **dérive**, c'est une différence entre le code et ce qui existe vraiment sur AWS : un security group ouvert à la
main dans la console, une instance redimensionnée par un script… Terraform ne la voit qu'au prochain plan.

Le workflow `drift-detection` fait donc chaque matin le plan de chaque couche, en lecture seule et sans verrou
(`terraform plan -detailed-exitcode` : 0 = identique, 2 = différent). En cas de dérive, il ouvre une issue `drift`
avec la liste des ressources concernées. On décide alors : remettre l'infrastructure comme le code (`make apply`), ou
reporter le changement dans le code s'il était voulu.

En équipe, on ne lance pas `apply` à la main : on ouvre une pull request (le plan s'affiche dans GitHub), puis la
fusion sur `main` applique en prod après validation.
