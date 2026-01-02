# Multi-region AWS Terraform Skeleton

This workspace provides a starting point to build:
- VPCs in Singapore (ap-southeast-1) and Hong Kong (ap-east-1)
- Transit Gateways (one per region) + TGW peering
- VPC peering between regions
- Security services: Security Hub, GuardDuty, Config rules

How to use:
1. Populate `terraform.tfvars` with credentials/regions/cidrs.
2. `terraform init` → `terraform plan` → `terraform apply` in a sandbox account.

Notes:
- Replace the DX/Gateway placeholders with your real DX IDs and owner account info.
- To associate a Direct Connect Gateway with the transit gateways, set `enable_dx = true` and
  provide `dx_gateway_id` and `dx_gateway_owner_account_id` in `terraform.tfvars`. The repo includes
  commented example resources in `main.tf` for guidance.
- To enable AWS Config delivery: set `enable_aws_config = true` and provide a unique
  `config_s3_bucket_name` in `terraform.tfvars` (the bucket will be created). The module will
  create the necessary IAM role and start recording.
- For organization-wide Security Hub, set `enable_securityhub_org = true` and supply
  `securityhub_admin_account_id` (run from the management account). Review AWS Organizations
  and Security Hub docs before enabling org-wide controls.
- This is a template: review all resources and IAM permissions before running in prod.
