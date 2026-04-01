# Provisioners Demo
# These are shown for educational purposes — avoid in production.
# Use user_data, Packer, or Ansible instead.

provider "aws" {
  region = "eu-west-1"
}

variable "my_ip" {
  description = "Your IP in CIDR notation"
  type        = string
}

variable "public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "private_key_path" {
  description = "Path to SSH private key (for provisioner connection)"
  type        = string
  default     = "~/.ssh/id_rsa"
}

# --- Use existing default VPC for simplicity ---
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_security_group" "provisioner_sg" {
  name   = "provisioner-demo-sg"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_key_pair" "provisioner_key" {
  key_name   = "provisioner-demo-key"
  public_key = file(var.public_key_path)
}

resource "aws_instance" "provisioner_demo" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = tolist(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids = [aws_security_group.provisioner_sg.id]
  key_name               = aws_key_pair.provisioner_key.key_name

  # SSH connection block — required by remote-exec and file provisioners
  connection {
    type        = "ssh"
    host        = self.public_ip
    user        = "ec2-user"
    private_key = file(var.private_key_path)
  }

  # 1. FILE provisioner — copy script to remote instance
  provisioner "file" {
    source      = "entry-script.sh"
    destination = "/home/ec2-user/entry-script.sh"
  }

  # 2. REMOTE-EXEC provisioner — run commands on the remote instance
  provisioner "remote-exec" {
    inline = [
      "chmod +x /home/ec2-user/entry-script.sh",
      "/home/ec2-user/entry-script.sh"
    ]
  }

  # 3. LOCAL-EXEC provisioner — run commands on your local machine
  provisioner "local-exec" {
    command = "echo 'Server IP: ${self.public_ip}' > server-info.txt"
  }

  tags = {
    Name = "provisioner-demo"
  }
}

output "instance_ip" {
  value = aws_instance.provisioner_demo.public_ip
}
