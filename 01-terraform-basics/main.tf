provider "aws" {
  region = var.aws_region
}

# --- Data Source: query the existing default VPC ---
data "aws_vpc" "default" {
  default = true
}

# --- Resource: create a custom VPC ---
resource "aws_vpc" "my_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

# --- Resource: create a subnet inside the custom VPC ---
resource "aws_subnet" "my_subnet" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = var.subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name = "${var.env_prefix}-subnet-1"
  }
}
