# Jenkins + Terraform Setup Guide

## Install Terraform in Jenkins Container

```bash
# Enter Jenkins container as root
docker exec -it -u root jenkins-container bash

# Install Terraform
curl -Lo terraform.zip https://releases.hashicorp.com/terraform/1.6.6/terraform_1.6.6_linux_amd64.zip
apt-get update && apt-get install -y unzip
unzip terraform.zip
mv terraform /usr/local/bin/
rm terraform.zip

# Verify
terraform version
```

## Configure AWS Credentials in Jenkins

Go to **Jenkins → Manage Jenkins → Manage Credentials → Add**:

| Credential | Type | ID |
|-----------|------|-----|
| AWS Access Key ID | Secret text | `aws-access-key-id` |
| AWS Secret Access Key | Secret text | `aws-secret-access-key` |
| EC2 SSH Key | SSH Username with private key | `ec2-ssh-key` |

## Pipeline Environment Variables

The Jenkinsfile uses these credentials via the `credentials()` helper:

```groovy
environment {
    AWS_ACCESS_KEY_ID     = credentials('aws-access-key-id')
    AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
}
```

Terraform's AWS provider automatically reads `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` from environment variables — no extra configuration needed.

## How the Pipeline Works

```
1. terraform init    → Downloads AWS provider
2. terraform plan    → Generates execution plan, saves to tfplan
3. terraform apply   → Creates VPC + subnet + SG + EC2
4. terraform output  → Extracts EC2 public IP
5. SSH + Docker      → Deploys application container
```

## State Management in CI/CD

By default, Terraform stores state locally. In Jenkins this is a problem:
- **Ephemeral workspaces**: State is lost between builds
- **Concurrent builds**: Two pipelines could corrupt state

**Solution**: Use remote state (S3 backend). See [07-remote-state](../../07-remote-state/).

## Best Practice: Separate Plan and Apply

For production pipelines, consider separating plan and apply into different stages with a manual approval gate:

```groovy
stage('Terraform Plan') {
    steps {
        sh 'terraform plan -out=tfplan'
    }
}

stage('Approval') {
    steps {
        input message: 'Apply Terraform changes?'
    }
}

stage('Terraform Apply') {
    steps {
        sh 'terraform apply tfplan'
    }
}
```
