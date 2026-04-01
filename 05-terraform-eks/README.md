# 05 — Terraform + EKS (Demo Project 2)

Provision a complete EKS cluster using community modules from the Terraform Registry — VPC module for networking, EKS module for the cluster.

## Architecture

```mermaid
flowchart TD
    TF[Terraform] --> VPC_MOD[VPC Module]
    TF --> EKS_MOD[EKS Module]
    VPC_MOD --> VPC[VPC + Subnets]
    EKS_MOD --> CP[EKS Control Plane]
    EKS_MOD --> NG[Managed Node Group]
    TF --> K8S[Kubernetes Provider]
    K8S --> DEPLOY[nginx Deployment]
```

## Registry Modules Used

| Module | Source | Purpose |
|--------|--------|---------|
| VPC | `terraform-aws-modules/vpc/aws` | Creates VPC, subnets (public + private), NAT gateway, route tables |
| EKS | `terraform-aws-modules/eks/aws` | Creates EKS cluster, managed node groups, IAM roles |

## Why Use Registry Modules?

- **Battle-tested**: Used by thousands of teams, well-maintained
- **Configurable**: Expose dozens of variables for customization
- **Best practices built-in**: Correct subnet tagging, IAM roles, security groups
- **Less code**: ~50 lines instead of ~500 for the same infrastructure

## Files

| File | Purpose |
|------|---------|
| `main.tf` | VPC module + EKS module configuration |
| `variables.tf` | Input variables |
| `outputs.tf` | Cluster endpoint, certificate, kubeconfig |
| `providers.tf` | AWS + Kubernetes provider |
| `kubernetes.tf` | K8s deployment (nginx) via Terraform |
| `terraform.tfvars.example` | Example values |

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars

terraform init     # Downloads VPC + EKS modules
terraform plan     # ~50 resources will be created
terraform apply    # Takes ~15 minutes (EKS is slow to provision)

# Configure kubectl
aws eks update-kubeconfig --name dev-eks-cluster --region eu-west-1

# Verify
kubectl get nodes
kubectl get pods
```

## Cost Warning

EKS control plane costs ~$0.10/hour (~$73/month). Always `terraform destroy` when done testing.
