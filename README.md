# Terraform AWS EC2 – Multi-Environment Workspaces

This project provisions AWS EC2 infrastructure using **Terraform Workspaces** to manage multiple environments (`dev`, `qa`, `prod`) from a single codebase.

## 📁 Project Structure

```
Terraform/
├── dev/
│   ├── terraform.tfvars
│   └── ...
├── prod/
│   ├── terraform.tfvars
│   └── ...
├── qa/
│   ├── terraform.tfvars
│   └── ...
├── workspace-demo/
│   ├── ec2.tf
│   ├── provider.tf
│   ├── output.tf
│   ├── Variable.tf
│   └── terraform.tfvars
└── README.md
```

## 🚀 What This Project Does

- Provisions EC2 instances on AWS using Terraform
- Uses **Terraform Workspaces** to isolate state between `dev`, `qa`, and `prod` environments
- Environment-specific values are managed via separate `.tfvars` files
- Supports multi-instance provisioning using `for_each`
- Dynamically sizes instances based on the active workspace (see below)

## 🔀 Workspace-Based Instance Sizing

The instance type is conditionally set based on the current Terraform workspace, so `prod` automatically gets a larger instance size than `dev` and `qa`:

```hcl
resource "aws_instance" "Terraform" {
  ami           = var.ami_ids
  instance_type = terraform.workspace == "prod" ? "t3.medium" : "t3.micro"

  tags = {
    Name = "${var.name}-${terraform.workspace}"
  }
}
```

- **dev / qa** → `t3.micro`
- **prod** → `t3.medium`

This was verified by switching workspaces and applying:
```bash
terraform workspace select prod
terraform apply
```
Result: `server1-prod` was resized from `t3.micro` to `t3.medium`, while `server1-dev` and `server1-qa` remained on `t3.micro`, confirmed in the AWS EC2 console.

## 🛠️ Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) installed
- AWS CLI configured with valid credentials (`aws configure`)
- An AWS account with permissions to create EC2 instances, VPCs, and related resources

## ⚙️ Usage

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Create / select a workspace
```bash
terraform workspace new dev      # first time only
terraform workspace select dev
```

### 3. Review the plan
```bash
terraform plan -var-file="dev/terraform.tfvars"
```

### 4. Apply the configuration
```bash
terraform apply -var-file="dev/terraform.tfvars"
```

Repeat the same steps for `qa` and `prod` by switching workspaces and pointing to the corresponding `.tfvars` file.

### 5. Destroy resources (when done)
```bash
terraform destroy -var-file="dev/terraform.tfvars"
```

## 🌍 Managing Workspaces

| Command | Description |
|---|---|
| `terraform workspace list` | List all workspaces |
| `terraform workspace new <name>` | Create a new workspace |
| `terraform workspace select <name>` | Switch to a workspace |
| `terraform workspace show` | Show current workspace |

## 📌 Notes

- `.terraform/`, `*.tfstate`, and `.terraform.lock.hcl` are excluded from version control via `.gitignore` — Terraform regenerates these automatically.
- Never commit `terraform.tfstate` files; they may contain sensitive resource data.
- Update variable values in each environment's `.tfvars` file before applying.

## 👤 Author

Pragan S
