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
- This is a template: review all resources and IAM permissions before running in prod.
