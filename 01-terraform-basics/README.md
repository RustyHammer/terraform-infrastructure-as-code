# 01 — Terraform Basics

First steps with Terraform: providers, resources, data sources, variables, and outputs.

## Concepts

### Provider
Tells Terraform which cloud/service to interact with. Each provider has its own set of resources.

```hcl
provider "aws" {
  region = "eu-west-1"
}
```

### Resource vs Data Source

| | Resource | Data Source |
|-|----------|------------|
| **Purpose** | Create/manage infrastructure | Query existing infrastructure |
| **Keyword** | `resource` | `data` |
| **Example** | `resource "aws_vpc" "my_vpc"` | `data "aws_vpc" "default"` |
| **State** | Tracked in tfstate | Read-only reference |

### Variables — 3 Ways to Set Them

```bash
# 1. terraform.tfvars file (recommended)
vpc_cidr = "10.0.0.0/16"

# 2. Command line
terraform apply -var "vpc_cidr=10.0.0.0/16"

# 3. Environment variable
export TF_VAR_vpc_cidr="10.0.0.0/16"
```

Priority: CLI flags > tfvars file > environment variables > default value

### Outputs
Extract values after apply — useful for chaining modules or displaying info.

```hcl
output "vpc_id" {
  value = aws_vpc.my_vpc.id
}
```

### State
- `terraform.tfstate` stores the mapping between your config and real infrastructure
- Never edit manually — use `terraform state` commands
- In teams, store remotely (see [07-remote-state](../07-remote-state/))

## Files

| File | Purpose |
|------|---------|
| `main.tf` | VPC + Subnet resources, data source for default VPC |
| `variables.tf` | Input variable definitions |
| `outputs.tf` | Output values |
| `terraform.tfvars.example` | Example variable values |

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init
terraform plan
terraform apply
```
