variable "bucket_name" {
  description = "Globally unique bucket name: 3 to 63 characters, lowercase letters, digits and hyphens."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3 to 63 characters of lowercase letters, digits and hyphens, starting and ending with a letter or digit."
  }

  validation {
    condition = !(
      anytrue([for p in ["xn--", "sthree-", "amzn-s3-demo-"] : startswith(var.bucket_name, p)]) ||
      anytrue([for s in ["-s3alias", "--ol-s3", "--x-s3", "--table-s3"] : endswith(var.bucket_name, s)])
    )
    error_message = "bucket_name must not use a prefix (xn--, sthree-, amzn-s3-demo-) or suffix (-s3alias, --ol-s3, --x-s3, --table-s3) that AWS reserves."
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption. When null, the bucket uses AES256 (SSE-S3)."
  type        = string
  default     = null
}

variable "versioning_enabled" {
  description = "Keep object versions. Setting false suspends versioning: existing versions are kept, new objects are not versioned. S3 cannot turn versioning fully off once it has been on."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow destroying a non-empty bucket. Leave false for anything that matters."
  type        = bool
  default     = false
}
