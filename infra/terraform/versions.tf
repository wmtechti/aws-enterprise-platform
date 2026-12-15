terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state is NOT configured on purpose (no real backend in this repo).
  # Local validation uses `terraform init -backend=false`.
  # To use remote state later (Sub-atividade 4 / CI), uncomment and supply
  # real values at init time, e.g.:
  #
  # backend "s3" {
  #   bucket         = "tfstate-aws-enterprise-platform" # TODO: create first
  #   key            = "aws-enterprise-platform/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "tfstate-lock"                    # TODO: create first (lock)
  #   encrypt        = true
  # }
  #
  # The S3 bucket + DynamoDB lock table must exist BEFORE the first
  # `terraform init` with this backend enabled (chicken-and-egg bootstrap).
}
