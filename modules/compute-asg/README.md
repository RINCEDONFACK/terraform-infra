# compute-asg

Un groupe de serveurs EC2 Ubuntu 24.04 qui grandit ou rétrécit selon la charge.

Les serveurs démarrent comme un VPS neuf (root accessible avec ta clé) et portent l'étiquette `AnsibleGroup=web`.
[ansible-infra](https://github.com/RINCEDONFACK/ansible-infra) les trouve avec son inventaire dynamique et les
configure en SSH à travers AWS Systems Manager : `make site INVENTORY=inventories/aws/aws_ec2.yml`.
