variable "bucket_name" {
  description = "Globally unique bucket name: 3 to 63 characters, lowercase letters, digits and hyphens."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3 to 63 characters of lowercase letters, digits and hyphens, starting and ending with a letter or digit."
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
  description = "Keep object versions."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow destroying a non-empty bucket. Leave false for anything that matters."
  type        = bool
  default     = false
}
