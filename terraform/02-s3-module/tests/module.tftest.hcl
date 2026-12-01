mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }
}

variables {
  bucket_name = "acme-demo-artifacts"
}

run "defaults_are_secure" {
  command = plan

  assert {
    condition = one([
      for r in aws_s3_bucket_server_side_encryption_configuration.this.rule :
      one(r.apply_server_side_encryption_by_default).sse_algorithm
    ]) == "AES256"
    error_message = "Default encryption must be AES256."
  }

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "Versioning must be on by default."
  }

  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.this.block_public_acls,
      aws_s3_bucket_public_access_block.this.block_public_policy,
      aws_s3_bucket_public_access_block.this.ignore_public_acls,
      aws_s3_bucket_public_access_block.this.restrict_public_buckets,
    ])
    error_message = "All four public access block flags must be true."
  }

  assert {
    condition = (
      jsondecode(aws_s3_bucket_policy.this.policy).Statement[0].Effect == "Deny" &&
      jsondecode(aws_s3_bucket_policy.this.policy).Statement[0].Principal == "*" &&
      jsondecode(aws_s3_bucket_policy.this.policy).Statement[0].Condition.Bool["aws:SecureTransport"] == "false"
    )
    error_message = "Bucket policy must deny every principal when the request is not over TLS."
  }

  assert {
    condition     = !strcontains(output.read_write_policy_json, "kms:")
    error_message = "Without a KMS key the IAM policy must not mention KMS."
  }

  assert {
    condition = (
      jsondecode(output.read_write_policy_json).Statement[0].Action == ["s3:ListBucket"] &&
      jsondecode(output.read_write_policy_json).Statement[0].Resource == ["arn:aws:s3:::acme-demo-artifacts"]
    )
    error_message = "The IAM policy must allow s3:ListBucket on the bucket itself only."
  }

  assert {
    condition = (
      toset(jsondecode(output.read_write_policy_json).Statement[1].Action) == toset(["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]) &&
      jsondecode(output.read_write_policy_json).Statement[1].Resource == ["arn:aws:s3:::acme-demo-artifacts/*"]
    )
    error_message = "The IAM policy must allow get, put and delete on the bucket's objects only."
  }

  assert {
    condition     = length(jsondecode(output.read_write_policy_json).Statement) == 2
    error_message = "Without a KMS key the IAM policy must have exactly two statements."
  }
}

run "arns_follow_partition" {
  command = plan

  override_data {
    target = data.aws_partition.current
    values = {
      partition = "aws-us-gov"
    }
  }

  assert {
    condition     = jsondecode(output.read_write_policy_json).Statement[0].Resource == ["arn:aws-us-gov:s3:::acme-demo-artifacts"]
    error_message = "Bucket ARNs must use the current partition, not a hardcoded arn:aws."
  }
}

run "versioning_can_be_suspended" {
  command = plan

  variables {
    versioning_enabled = false
  }

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Suspended"
    error_message = "versioning_enabled = false must suspend versioning."
  }
}

run "kms_key_switches_algorithm" {
  command = plan

  variables {
    kms_key_arn = "arn:aws:kms:us-east-1:000000000000:key/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition = one([
      for r in aws_s3_bucket_server_side_encryption_configuration.this.rule :
      one(r.apply_server_side_encryption_by_default).sse_algorithm
    ]) == "aws:kms"
    error_message = "A KMS key must switch encryption to aws:kms."
  }

  assert {
    condition = one([
      for r in aws_s3_bucket_server_side_encryption_configuration.this.rule :
      one(r.apply_server_side_encryption_by_default).kms_master_key_id
    ]) == var.kms_key_arn
    error_message = "The configured KMS key must be the one used for encryption."
  }

  assert {
    condition = alltrue([
      strcontains(output.read_write_policy_json, "kms:Decrypt"),
      strcontains(output.read_write_policy_json, "kms:GenerateDataKey"),
      strcontains(output.read_write_policy_json, var.kms_key_arn),
    ])
    error_message = "With a KMS key the IAM policy must allow kms:Decrypt and kms:GenerateDataKey on that key."
  }
}

run "rejects_uppercase_name" {
  command = plan

  variables {
    bucket_name = "Bad_Name"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_short_name" {
  command = plan

  variables {
    bucket_name = "ab"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_reserved_prefix" {
  command = plan

  variables {
    bucket_name = "xn--acme-artifacts"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_reserved_suffix" {
  command = plan

  variables {
    bucket_name = "acme-artifacts-s3alias"
  }

  expect_failures = [var.bucket_name]
}
