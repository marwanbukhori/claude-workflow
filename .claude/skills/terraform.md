---
paths:
  - "infra/**/*.tf"
  - "terraform/**"
  - "modules/**/*.tf"
  - "*.tfvars"
---
# Skill: Terraform (AWS Provider)

## When This Applies
Terraform IaC files, module development, state management, plan/apply workflows.

## Core Patterns
- Use modules for reusable infrastructure components
- Remote state in S3 with DynamoDB locking
- Separate tfvars per environment (dev.tfvars, staging.tfvars, prod.tfvars)
- Use data sources to reference existing resources, never hardcode ARNs
- Pin provider and module versions exactly (`= 5.31.0` not `~> 5.0`)
- Use `terraform fmt` and `terraform validate` in CI
- Tag every resource: Name, Environment, Team, ManagedBy=terraform

## Anti-Patterns
- Hardcoded AMI IDs (use data source or SSM parameter)
- Using `count` for conditional resources (prefer `for_each` with maps)
- Storing secrets in tfvars (use AWS Secrets Manager + data source)
- Giant monolithic root modules (split by domain: networking, compute, data)
- `terraform apply` without plan file in CI

## Gotchas
- `prevent_destroy` lifecycle doesn't prevent `terraform destroy`
- S3 bucket names are globally unique — use naming convention with account ID
- Security group rules: `self = true` means the SG references itself
- `depends_on` on modules forces full module recreation — avoid if possible
- State file contains secrets in plaintext — encrypt the S3 bucket

## Testing Patterns
- `terraform plan` diff review for every MR
- Terratest for module integration tests
- tflint for static analysis
- checkov or tfsec for security scanning

## Security Considerations
- Enable S3 bucket versioning for state files
- Restrict state bucket access with IAM policies
- Use assume_role for cross-account access
- Never commit .tfstate files

## Reference Commands
- `terraform init -backend-config=backend.hcl`
- `terraform plan -var-file=dev.tfvars -out=plan.out`
- `terraform apply plan.out`
- `terraform state list` / `terraform state show <resource>`
- `terraform import <resource> <id>`
