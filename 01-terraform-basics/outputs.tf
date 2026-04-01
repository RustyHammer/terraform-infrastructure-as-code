output "default_vpc_id" {
  description = "ID of the existing default VPC (data source)"
  value       = data.aws_vpc.default.id
}

output "custom_vpc_id" {
  description = "ID of the newly created VPC"
  value       = aws_vpc.my_vpc.id
}

output "subnet_id" {
  description = "ID of the created subnet"
  value       = aws_subnet.my_subnet.id
}
