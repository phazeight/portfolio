# Review: `acme-app` Terraform configuration

A fictional config, reviewed the way a Basic-package order would be: findings ranked by risk, each with the fix and the Checkov check that catches it. The original is in `before/`, the fixed version in `after/`.

## Summary

The configuration works, but three things should be fixed before it goes near production: SSH is open to the whole internet, the IAM policy grants every S3 action on every bucket, and the bucket has no public access block. The rest is hygiene: no pinned versions, no tags, hardcoded values.

Checkov result: **15 failed checks before, 0 failed after** (6 documented skips, listed at the bottom).

## Findings

| # | Risk | Finding | Fix in `after/` | Checks |
|---|------|---------|-----------------|--------|
| 1 | High | Security group allows SSH (22) from `0.0.0.0/0` | Ingress is HTTPS (443) from one CIDR set by `admin_cidr`, which rejects `/0`; reach hosts through SSM or a bastion instead of SSH | CKV_AWS_24 |
| 2 | High | IAM policy allows `s3:*` on `Resource = "*"` | Scoped to list on the one bucket, get and put on its objects | CKV_AWS_288, 289, 290, 355 |
| 3 | High | Bucket has no public access block | All four public access block flags on | CKV2_AWS_6 |
| 4 | Medium | Egress allows all protocols to everywhere | HTTPS (443) out only; widen only if the app needs it | CKV_AWS_382 |
| 5 | Medium | Bucket versioning off | Versioning enabled | CKV_AWS_21 |
| 6 | Medium | Encryption left implicit | AES256 set explicitly (S3 encrypts new buckets by default, but explicit config is auditable); a KMS key is the upgrade path | n/a (CKV_AWS_19 already passes; CKV_AWS_145, which requires KMS, is skipped) |
| 7 | Low | Security group has no description on the group or its rules | Descriptions added | CKV_AWS_23 |
| 8 | Low | Provider not version-pinned, no `required_version` | `versions.tf` sets a minimum Terraform of `>= 1.9` and pins the AWS provider to `~> 6.0` | n/a |
| 9 | Low | Region and bucket name hardcoded, no tags | Variables with defaults, `default_tags` on the provider | n/a |
| 10 | Low | Security group uses the default VPC implicitly | `vpc_id` is now a required variable | n/a |

## Not changed (needs your input)

- Replication, access logging, lifecycle rules and event notifications for the bucket. Whether you need them depends on the data; each is a small add-on.
- A KMS key instead of AES256, if the data requires customer-managed keys.
- What actually uses the security group. Nothing attaches to it here.

## Documented skips in `after/`

Checkov skips are inline in `after/main.tf`, each with a reason: CKV_AWS_144 (replication), CKV_AWS_145 (KMS), CKV_AWS_18 (access logging), CKV2_AWS_61 (lifecycle), CKV2_AWS_62 (event notifications), CKV2_AWS_5 (nothing attached to the group in this sample).

## How this was checked

`terraform validate` on both folders, and `checkov` on `before/` and `after/`. Nothing was applied to any AWS account.
