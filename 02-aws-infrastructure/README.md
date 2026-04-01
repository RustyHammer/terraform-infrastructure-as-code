# 02 — AWS Infrastructure (Demo Project 1)

Complete AWS infrastructure from scratch: VPC, subnet, internet gateway, route table, security group, EC2 instance with Docker and nginx.

## Architecture

```mermaid
flowchart TD
    IGW[Internet Gateway] --> RT[Route Table]
    RT --> SN[Subnet 10.0.1.0/24]
    SN --> EC2[EC2 Instance]
    EC2 --> Docker[Docker + nginx]
    SG[Security Group] --> EC2
    VPC[VPC 10.0.0.0/16] --> SN
    VPC --> IGW
```

## What Gets Created

| Resource | Purpose |
|----------|---------|
| VPC | Isolated network (10.0.0.0/16) |
| Subnet | Public subnet (10.0.1.0/24) |
| Internet Gateway | Allows internet access |
| Route Table | Routes traffic to IGW |
| Security Group | Allow SSH (22) + HTTP (8080) from your IP |
| EC2 Instance | Amazon Linux 2, t2.micro |
| Key Pair | SSH access using your public key |

## How It Works

1. Terraform creates a VPC with a public subnet
2. An internet gateway + route table allow outbound traffic
3. A security group restricts access to your IP only
4. An EC2 instance launches with `entry-script.sh` as user data
5. The script installs Docker and runs nginx on port 8080

## Files

| File | Purpose |
|------|---------|
| `main.tf` | All AWS resources (VPC → EC2) |
| `variables.tf` | Input variables with descriptions |
| `outputs.tf` | EC2 public IP output |
| `providers.tf` | AWS provider configuration |
| `terraform.tfvars.example` | Example values |
| `entry-script.sh` | User data script: install Docker + run nginx |

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit: set your IP and SSH key path

terraform init
terraform plan
terraform apply

# SSH into the instance
ssh -i ~/.ssh/id_rsa ec2-user@$(terraform output -raw ec2_public_ip)

# Open in browser
curl http://$(terraform output -raw ec2_public_ip):8080
```
