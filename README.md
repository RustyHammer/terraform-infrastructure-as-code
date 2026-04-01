# Infrastructure as Code with Terraform

Hands-on Terraform projects covering AWS infrastructure provisioning, EKS clusters, custom modules, remote state, and CI/CD integration with Jenkins.

## Architecture

```mermaid
flowchart LR
    subgraph Workflow
        A[Write .tf files] --> B[terraform init]
        B --> C[terraform plan]
        C --> D[terraform apply]
        D --> E[Infrastructure Created]
    end

    subgraph AWS Resources
        E --> F[VPC + Subnets]
        E --> G[EC2 Instances]
        E --> H[EKS Cluster]
        E --> I[Security Groups]
    end

    subgraph State
        D --> J[terraform.tfstate]
        J --> K[S3 Backend]
    end
```

## Learning Path

| Stage | Topic | Key Concepts |
|-------|-------|-------------|
| [01](01-terraform-basics/) | **Terraform Basics** | Providers, resources, data sources, variables, outputs, state |
| [02](02-aws-infrastructure/) | **AWS Infrastructure** | VPC, subnet, route table, security group, EC2, SSH key pair |
| [03](03-provisioners/) | **Provisioners** | remote-exec, file, local-exec — and why to avoid them |
| [04](04-modules/) | **Modules** | Custom modules (subnet, webserver), input/output variables |
| [05](05-terraform-eks/) | **Terraform + EKS** | VPC module + EKS module from Terraform Registry |
| [06](06-cicd-terraform-jenkins/) | **CI/CD with Jenkins** | Jenkins pipeline provisioning EC2 with Terraform |
| [07](07-remote-state/) | **Remote State** | S3 backend, locking, versioning, encryption |

## Quick Start

```bash
# Any stage directory
cd 02-aws-infrastructure/

# Initialize providers
terraform init

# Preview changes
terraform plan -var-file=terraform.tfvars

# Apply
terraform apply -var-file=terraform.tfvars -auto-approve

# Destroy when done
terraform destroy -var-file=terraform.tfvars -auto-approve
```

## What I Learned

- **Declarative vs Imperative**: Terraform describes the desired end state — it figures out how to get there
- **State is everything**: The `.tfstate` file is Terraform's source of truth; losing it means losing track of your infrastructure
- **Modules = reusability**: Breaking infrastructure into modules (subnet, webserver) makes configs composable and DRY
- **Plan before Apply**: `terraform plan` is your safety net — always review before applying
- **Remote state in teams**: S3 + DynamoDB locking prevents concurrent modifications and state corruption
- **Provisioners are a last resort**: Terraform is for provisioning infra, not configuring software — use Ansible/Cloud-init instead

## What I Would Change in Production

- **Use Terraform Cloud or Atlantis** for plan/apply workflow with PR-based reviews
- **Implement Sentinel or OPA policies** for governance (e.g., enforce tagging, restrict instance types)
- **Use workspaces** to manage dev/staging/prod environments from the same config
- **Pin provider versions** strictly and use a lock file
- **Store secrets in Vault or AWS Secrets Manager**, not in tfvars
- **Add pre-commit hooks** with `terraform fmt`, `terraform validate`, and `tflint`

## Related Projects

- [aws-eks-kubernetes](https://github.com/RustyHammer/aws-eks-kubernetes) — EKS cluster management, autoscaling, Fargate, CI/CD
- [aws-ec2-deployment](https://github.com/RustyHammer/aws-ec2-deployment) — EC2 provisioning and app deployment
- [devops-ci-cd-pipeline](https://github.com/RustyHammer/devops-ci-cd-pipeline) — Jenkins, Docker, multi-pipeline setups
