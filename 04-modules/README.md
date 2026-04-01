# 04 — Terraform Modules

Modules are reusable, self-contained packages of Terraform config. They take inputs (variables), create resources, and expose outputs.

## Module Structure

```
04-modules/
├── main.tf              # Root config — calls modules
├── variables.tf         # Root variables
├── outputs.tf           # Root outputs
├── providers.tf         # Provider config
└── modules/
    ├── subnet/          # Subnet module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── webserver/       # Webserver module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## How Modules Work

```mermaid
flowchart TD
    Root[Root main.tf] -->|"passes variables"| SM[Subnet Module]
    Root -->|"passes variables + subnet_id"| WM[Webserver Module]
    SM -->|"returns subnet_id"| Root
    WM -->|"returns public_ip"| Root
```

1. **Root config** defines variables and calls modules
2. **Modules** receive inputs via their `variables.tf`
3. **Modules** expose results via their `outputs.tf`
4. **Root config** chains modules: subnet output → webserver input

## Module Standard

Every module should have:

| File | Purpose |
|------|---------|
| `main.tf` | Resources |
| `variables.tf` | Input variables (the module's "API") |
| `outputs.tf` | Return values |

## Using External Modules

Modules can also come from the [Terraform Registry](https://registry.terraform.io/):

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.1.0"
  # ...
}
```

See [05-terraform-eks](../05-terraform-eks/) for a real example using registry modules.

## Usage

```bash
terraform init    # Downloads module dependencies
terraform plan
terraform apply
```
