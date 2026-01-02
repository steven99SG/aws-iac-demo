# aws-iac-demo

Terraform example to provision a multi-region AWS network:

- VPCs in Singapore (ap-southeast-1) and Hong Kong (ap-east-1)
- Transit Gateways per region with TGW peering
- VPC peering between regions
- Security services: GuardDuty, Security Hub, AWS Config guardrails

Quick start
-----------
1. Copy example vars and update values:

   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # edit terraform/terraform.tfvars and set `aws_profile` and any other options

2. Initialize and preview the plan (no apply):

   cd terraform
   export AWS_PROFILE=default
   terraform init
   terraform plan -var-file="terraform.tfvars"

Notes
-----
- Direct Connect: see commented DX association placeholders in `terraform/main.tf`. To enable, set:
  - `enable_dx = true`
  - `dx_gateway_id` and `dx_gateway_owner_account_id` in `terraform.tfvars`

- AWS Config: to enable config recording, set `enable_aws_config = true` and provide
  a unique `config_s3_bucket_name` in `terraform.tfvars`.

- Security Hub org-wide enablement: set `enable_securityhub_org = true` and provide
  `securityhub_admin_account_id` (run from the management account).

- Review all resources and IAM permissions before running in production.

Contributing
------------
PRs welcome. Optionally add a GitHub Actions job to run `terraform init && terraform plan` on PRs.
