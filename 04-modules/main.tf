# --- VPC ---
resource "aws_vpc" "my_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

# --- Subnet Module ---
module "subnet" {
  source = "./modules/subnet"

  vpc_id            = aws_vpc.my_vpc.id
  subnet_cidr       = var.subnet_cidr
  availability_zone = var.availability_zone
  env_prefix        = var.env_prefix
}

# --- Webserver Module ---
module "webserver" {
  source = "./modules/webserver"

  vpc_id          = aws_vpc.my_vpc.id
  subnet_id       = module.subnet.subnet_id
  my_ip           = var.my_ip
  public_key_path = var.public_key_path
  instance_type   = var.instance_type
  env_prefix      = var.env_prefix
}
