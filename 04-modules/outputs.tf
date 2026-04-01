output "ec2_public_ip" {
  description = "Public IP of the webserver"
  value       = module.webserver.public_ip
}

output "subnet_id" {
  description = "ID of the created subnet"
  value       = module.subnet.subnet_id
}
