# bootstrap/remote-state

À faire une seule fois par compte AWS, avant tout le reste :

```bash
cd bootstrap/remote-state
terraform init
terraform apply -var state_bucket=sitinfra-terraform-state-<ID_DU_COMPTE>
```

Puis reporter le nom du bucket dans `root.hcl` (`state_bucket`).
