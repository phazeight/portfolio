variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "uploads_bucket_name" {
  description = "Name of the uploads bucket."
  type        = string
  default     = "acme-app-uploads"
}

variable "admin_cidr" {
  description = "CIDR allowed to reach the app over HTTPS. Never 0.0.0.0/0 for admin access."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && !endswith(var.admin_cidr, "/0")
    error_message = "admin_cidr must be a valid IPv4 CIDR and must not be open to the internet (/0)."
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default = {
    app         = "acme-app"
    environment = "demo"
    managed_by  = "terraform"
  }
}

variable "vpc_id" {
  description = "VPC the security group belongs to. Required: the original relied on the default VPC."
  type        = string
}
