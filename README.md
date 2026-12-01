# Phazeight Systems: portfolio

Terraform and AWS infrastructure work by Phazeight Systems LLC. This repo holds small, working examples of the kind of work I deliver: what a buyer gets, how it is checked, and how much is in scope.

**All code here is fictional and written from scratch for this repo. Nothing is applied to a real AWS account.**

## What I offer

| Package | What you get | Sample |
|---|---|---|
| Basic | Review of one module or configuration: ranked findings, fixed version | [01-review-and-fix](terraform/01-review-and-fix) |
| Standard | One small piece of infrastructure, built, tested and documented | [02-s3-module](terraform/02-s3-module) |

Every package has a fixed scope and a stated list of what is not included. Anything bigger, such as importing or refactoring an existing setup into modules, is a custom offer.

## Samples

- **[Review and fix](terraform/01-review-and-fix):** a flawed config (open SSH, wildcard IAM policy, no public access block) with a written review and the fix. 15 failed Checkov checks before; after, 9 fixed, 6 skipped with documented reasons, 0 failing.
- **[S3 module](terraform/02-s3-module):** a reusable bucket module with secure defaults, an IAM policy output, tests and generated docs.

## How the work is checked

Every push runs [pre-commit](.pre-commit-config.yaml) (`terraform fmt`, `validate`, `tflint`, `terraform-docs`, Checkov) and the module tests (`terraform test` with a mocked AWS provider: no credentials, no cost). See [`.github/workflows/ci.yml`](.github/workflows/ci.yml).

To run it yourself you need:

- Terraform 1.9 or later
- [tflint](https://github.com/terraform-linters/tflint) and [terraform-docs](https://terraform-docs.io/) on your `PATH`
- Python 3.12 for pre-commit and Checkov

Then:

```sh
pip install pre-commit==4.7.0 checkov==3.4.5
pre-commit run --all-files
cd terraform/02-s3-module && terraform init -backend=false && terraform test
```

The `before/` folder of the review sample is excluded from the checks on purpose.
