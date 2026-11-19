terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "artifacts" {
  source = "../.."

  bucket_name = "example-company-build-artifacts"
  tags = {
    environment = "demo"
    owner       = "platform"
  }
}

output "policy_json" {
  value = module.artifacts.read_write_policy_json
}
