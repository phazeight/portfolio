# Review and fix (Basic package sample)

A fictional Terraform configuration with realistic flaws, a written review, and the fixed version.

- `before/`: the starting point. It passes `terraform validate` and fails 15 Checkov checks on purpose.
- `REVIEW.md`: the deliverable a buyer receives: findings ranked by risk, the fix for each, and what needs a decision.
- `after/`: the fixed configuration. 0 failing Checkov checks: 9 of the 15 fixed, 6 skipped with a documented reason (see `REVIEW.md`).

## Scope and what is not included

- Included: review of one configuration (a security group, a bucket, an IAM policy), a ranked findings list, a fixed version.
- Not included: new infrastructure, a migration or import of existing state, a review of more than one module or environment, and applying changes to your AWS account. Each can be added as a custom offer.
- Typical effort for a configuration of this size: about 2 to 3 hours.

`before/` is excluded from the repo's checks on purpose, so CI stays green.
