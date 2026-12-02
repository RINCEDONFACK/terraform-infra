# vpc

Three-tier VPC across 2 or 3 availability zones, computed from a single /16:

| Tier | Subnet | Internet | Holds |
|---|---|---|---|
| public | /24 per zone (`.0`, `.1`, `.2`) | in and out through the internet gateway | ALBs, NAT gateways |
| app | /20 per zone (`.16`, `.32`, `.48`) | out only, through the zone's NAT gateway | frontend and backend instances, bastion |
| data | /24 per zone (`.200`–`.202`) | none | RDS |

Also: the default security group emptied, NACLs per tier (data accepts the database port from the app subnets
only), VPC flow logs to CloudWatch (optionally KMS-encrypted) and a free S3 gateway endpoint.

`single_nat_gateway = true` saves money in dev at the cost of zone redundancy; staging and prod keep one per zone.

Outputs: `vpc_id`, `vpc_cidr_block`, `public_subnet_ids`, `app_subnet_ids`, `data_subnet_ids`, `app_subnet_cidrs`,
`nat_public_ips`.
