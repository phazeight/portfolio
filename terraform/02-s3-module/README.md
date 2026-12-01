# S3 module (Standard package sample)

A small, reusable S3 bucket module with secure defaults: encryption on, versioning on, public access blocked, HTTPS-only access, and a ready-made least-privilege IAM policy for the bucket.

## What the buyer gets

- A tested module, written to your naming and tagging conventions.
- An example that shows how to call it.
- Generated input and output docs.
- Checks on every push: `terraform fmt`, `validate`, `tflint`, Checkov and `terraform test` with a mocked AWS provider (no credentials, no cost).

## Scope and what is not included

- Included: one bucket, its encryption, versioning, public access block, TLS-only policy, an IAM policy output.
- Not included: replication, access logging, lifecycle rules, event notifications, CloudFront, cross-account access. Each can be added as a custom offer.
- Typical effort for a module of this size: about 3 to 4 hours.

## Usage

```hcl
module "artifacts" {
  source = "git::https://github.com/phazeight/portfolio.git//terraform/02-s3-module?ref=v1.0.0"

  bucket_name = "example-company-build-artifacts"
  tags        = { environment = "demo" }
}
```

Pin `ref` to a release tag so the module only changes when you choose. See `examples/basic` for a complete example. Run the tests with `terraform init -backend=false && terraform test`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.73.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | Globally unique bucket name: 3 to 63 characters, lowercase letters, digits and hyphens. | `string` | n/a | yes |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Allow destroying a non-empty bucket. Leave false for anything that matters. | `bool` | `false` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | KMS key ARN for encryption. When null, the bucket uses AES256 (SSE-S3). | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource. | `map(string)` | `{}` | no |
| <a name="input_versioning_enabled"></a> [versioning\_enabled](#input\_versioning\_enabled) | Keep object versions. Setting false suspends versioning: existing versions are kept, new objects are not versioned. S3 cannot turn versioning fully off once it has been on. | `bool` | `true` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_arn"></a> [bucket\_arn](#output\_bucket\_arn) | Bucket ARN. |
| <a name="output_bucket_id"></a> [bucket\_id](#output\_bucket\_id) | Bucket name. |
| <a name="output_read_write_policy_json"></a> [read\_write\_policy\_json](#output\_read\_write\_policy\_json) | Least-privilege IAM policy document: list this bucket and read, write and delete its objects, plus use of the KMS key when one is set. Attach it to a role. |
<!-- END_TF_DOCS -->
