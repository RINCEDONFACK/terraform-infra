locals {
  az_count = length(var.azs)

  # /16 split: public /24 at 0-2, app /20 at 16, 32, 48 (room for many instances), data /24 at 200-202.
  public_subnets = [for i in range(local.az_count) : cidrsubnet(var.cidr_block, 8, i)]
  app_subnets    = [for i in range(local.az_count) : cidrsubnet(var.cidr_block, 4, i + 1)]
  data_subnets   = [for i in range(local.az_count) : cidrsubnet(var.cidr_block, 8, 200 + i)]

  nat_count = var.single_nat_gateway ? 1 : local.az_count
}
