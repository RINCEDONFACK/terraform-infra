output "vpc_id" {
  value = aws_vpc.this.id
}

output "vpc_cidr_block" {
  value = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "app_subnet_ids" {
  value = aws_subnet.app[*].id
}

output "data_subnet_ids" {
  value = aws_subnet.data[*].id
}

output "app_subnet_cidrs" {
  value = local.app_subnets
}

output "nat_public_ips" {
  description = "Egress IPs of the app tier, to allow-list at third parties."
  value       = aws_eip.nat[*].public_ip
}
