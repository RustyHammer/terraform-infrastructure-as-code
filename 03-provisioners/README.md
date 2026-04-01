# 03 — Provisioners

Terraform provisioners execute scripts on resources after creation. Three types exist — and all should be avoided in production.

## The Three Provisioners

### remote-exec
Runs commands **on the remote resource** (e.g., inside the EC2 instance) via SSH.

```hcl
provisioner "remote-exec" {
  inline = [
    "sudo yum update -y",
    "sudo yum install -y docker",
    "sudo systemctl start docker"
  ]
}
```

### file
Copies files **from your machine to the remote resource**.

```hcl
provisioner "file" {
  source      = "entry-script.sh"
  destination = "/home/ec2-user/entry-script.sh"
}
```

### local-exec
Runs commands **on your local machine** (where Terraform runs).

```hcl
provisioner "local-exec" {
  command = "echo ${self.public_ip} > output.txt"
}
```

## Why Avoid Provisioners in Production

| Problem | Explanation |
|---------|------------|
| **Not in state** | Provisioner results aren't tracked — Terraform can't detect drift |
| **Fragile** | SSH failures, network issues, script errors → broken state |
| **Not idempotent** | Running twice may produce different results |
| **Tight coupling** | Mixes infrastructure provisioning with configuration management |

## Better Alternatives

| Instead of | Use |
|-----------|-----|
| `remote-exec` for software install | **User data** (`user_data` attribute) or **Ansible** |
| `file` for config deployment | **Packer** (bake into AMI) or **Ansible** |
| `local-exec` for local commands | **CI/CD pipeline steps** or **null_resource** with triggers |

## Files

| File | Purpose |
|------|---------|
| `main.tf` | EC2 instance with all three provisioner types |
