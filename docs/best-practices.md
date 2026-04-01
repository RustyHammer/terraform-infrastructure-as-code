# Terraform Best Practices

## File Organization

| File | Contents |
|------|----------|
| `main.tf` | Resources and data sources |
| `variables.tf` | All input variable declarations |
| `outputs.tf` | All output values |
| `providers.tf` | Provider and Terraform version constraints |
| `terraform.tfvars` | Variable values (never commit — use `.example`) |

## State Management

- **Always use remote state** in team environments (S3 + DynamoDB)
- **Enable versioning** on the S3 bucket — allows state recovery
- **Enable encryption** — state contains sensitive values
- **Use one state file per environment** (dev/staging/prod)
- **Never edit state manually** — use `terraform state` commands

## Variables

- **Always define types** and descriptions for variables
- **Use `.tfvars.example`** files to document expected inputs without exposing real values
- **Avoid hardcoding** — parameterize everything that varies between environments
- **Use `sensitive = true`** for secrets (passwords, API keys)

## Modules

- **Use modules** for any set of resources you deploy more than once
- **Keep modules focused** — one module = one concern (networking, compute, etc.)
- **Pin module versions** when using registry modules
- **Standard structure**: `main.tf` + `variables.tf` + `outputs.tf` in every module

## Security

- **Never commit `.tfvars`** (contains secrets) — use `.gitignore`
- **Never commit `.tfstate`** — contains all resource details including sensitive data
- **Use IAM roles** instead of access keys when possible
- **Restrict security group rules** — avoid `0.0.0.0/0` for SSH in production
- **Store secrets in Vault or Secrets Manager**, reference via data sources

## CI/CD Integration

- **Separate plan and apply** with a manual approval gate
- **Use `-out=tfplan`** in plan stage, then `apply tfplan` — ensures what was reviewed is what gets applied
- **Remote state is mandatory** in CI/CD — local state doesn't persist between pipeline runs
- **Use workspaces or separate directories** for environment isolation

## General

- **Run `terraform fmt`** before committing — consistent formatting
- **Run `terraform validate`** in CI — catches syntax errors early
- **Use `terraform plan`** before every apply — never apply blind
- **Pin provider versions** — prevents unexpected breaking changes
- **Tag all resources** — Name, Environment, Terraform=true at minimum
- **Avoid provisioners** — use user_data, Packer, or Ansible instead
