# 06 — CI/CD with Terraform + Jenkins (Demo Project 3)

Jenkins pipeline that uses Terraform to provision an EC2 instance, then deploys a Docker application to it.

## Pipeline Flow

```mermaid
flowchart LR
    A[Git Push] --> B[Jenkins Trigger]
    B --> C[Terraform Init]
    C --> D[Terraform Plan]
    D --> E[Terraform Apply]
    E --> F[Get EC2 IP]
    F --> G[Deploy Docker App]
```

## What Happens

1. Developer pushes code to Git
2. Jenkins triggers the pipeline
3. **Terraform stages**: init → plan → apply (provisions EC2 + VPC + SG)
4. Pipeline extracts the EC2 public IP from Terraform output
5. **Deploy stage**: SSH into the new EC2 and run the Docker app

## Files

| File | Purpose |
|------|---------|
| `Jenkinsfile` | Pipeline with Terraform + deploy stages |
| `terraform/main.tf` | EC2 + VPC + security group config |
| `terraform/variables.tf` | Input variables |
| `terraform/entry-script.sh` | User data script (Docker install) |
| `docs/jenkins-terraform-setup.md` | Setup guide for Terraform in Jenkins |

## Jenkins Setup Requirements

1. **Terraform** installed in Jenkins container
2. **AWS credentials** configured in Jenkins (Access Key + Secret Key)
3. **SSH key** for connecting to provisioned EC2 instances
4. Terraform plugin (optional) or direct CLI usage

See [docs/jenkins-terraform-setup.md](docs/jenkins-terraform-setup.md) for step-by-step instructions.
