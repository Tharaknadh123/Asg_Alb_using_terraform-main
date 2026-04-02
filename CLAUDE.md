# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This Terraform project deploys an AWS infrastructure with an Application Load Balancer (ALB) and Auto Scaling Group (ASG), implementing path-based routing to two target groups. The setup demonstrates routing `/` to static EC2 instances and `/products/*` to ASG-managed instances.

## Architecture

The project uses a modular Terraform structure with three main modules:

### Network Module (`./network`)
- Creates VPC with 4 public subnets across availability zones
- Configures Internet Gateway and route tables for public internet access
- Defines two security groups:
  - `WebServerSG`: Allows SSH (port 22) from anywhere and HTTP (port 80) from ALB
  - `AlbSG`: Allows HTTP (port 80) from anywhere
- Security group rules are dynamically generated using `locals.tf` definitions

### LoadBalancer Module (`./loadbalancer`)
- Creates ALB named "ekart-alb" spanning all public subnets
- Defines two target groups:
  - `home_tg`: Default target for root path `/`
  - `products_tg`: Target for `/products/*` path with custom health check at `/products/`
- Configures listener on port 80 with path-based routing rule (priority 100)

### Compute Module (`./compute`)
- Deploys 2 static EC2 instances (`home_app`) for home page, explicitly attached to `home_tg` via `aws_lb_target_group_attachment` resources
- Creates launch template for ASG with `productsApp` instances
- Configures ASG with min/max/desired capacity, attached to `products_tg` via the `target_group_arns` parameter
- Uses two separate user data scripts:
  - `userData.sh`: Installs Apache and serves home page
  - `templateUserData.sh`: Installs Apache and serves products page at `/products/`

## Key Configuration

**Provider**: AWS provider configured for `us-east-1` region with "root" profile (see `providers.tf`)

**Security Groups**: Defined centrally in `locals.tf` using a nested map structure for dynamic ingress rule creation

**Lifecycle Management**: Resources use `create_before_destroy = true` for safe updates. ASG ignores `desired_capacity` changes to prevent drift from auto-scaling events.

## Common Terraform Commands

Initialize and download providers:
```bash
terraform init
```

Validate configuration syntax:
```bash
terraform validate
```

Preview changes before applying:
```bash
terraform plan
```

Apply infrastructure changes:
```bash
terraform apply
```

Apply without confirmation prompt:
```bash
terraform apply -auto-approve
```

Destroy all resources:
```bash
terraform destroy
```

Format all Terraform files:
```bash
terraform fmt -recursive
```

View current state:
```bash
terraform show
```

List all resources in state:
```bash
terraform state list
```

Get ALB DNS endpoint:
```bash
terraform output alb_endpoint
```

## Testing the Deployment

After successful apply, test the path-based routing:
- `http://<alb_endpoint>/` - Routes to static EC2 instances (home page)
- `http://<alb_endpoint>/products/` - Routes to ASG instances (products page)

## Important Notes

- AMI ID must be specified as a variable (no default provided) - use Amazon Linux 2 AMI for the region
- ASG sizing (min/max/desired) must be provided via variables
- VPC CIDR and public subnet CIDRs must be provided (4 subnets required)
- Commented code in files indicates previous implementation attempts (e.g., `aws_security_group_rule`, `aws_autoscaling_attachment`)
