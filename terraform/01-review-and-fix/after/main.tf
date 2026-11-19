provider "aws" {
  region = var.region

  default_tags {
    tags = var.tags
  }
}

resource "aws_security_group" "app" {
  #checkov:skip=CKV2_AWS_5:The instance or load balancer that uses this group is outside the scope of this sample.
  name        = "app-sg"
  description = "App access: HTTPS from the admin CIDR, HTTPS out only"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from the admin CIDR"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "HTTPS out"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_s3_bucket" "uploads" {
  #checkov:skip=CKV_AWS_144:Cross-region replication is out of scope for this sample.
  #checkov:skip=CKV_AWS_145:AES256 is acceptable here; use a KMS key if the data requires it.
  #checkov:skip=CKV2_AWS_62:Event notifications are out of scope for this sample.
  #checkov:skip=CKV_AWS_18:Access logging needs a separate log bucket; out of scope for this sample.
  #checkov:skip=CKV2_AWS_61:Lifecycle rules depend on the data; add per use case.
  bucket = var.uploads_bucket_name
}

resource "aws_s3_bucket_server_side_encryption_configuration" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "uploads" {
  bucket                  = aws_s3_bucket.uploads.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_policy" "app" {
  name        = "app-policy"
  description = "Read and write objects in the uploads bucket only"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [aws_s3_bucket.uploads.arn]
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = ["${aws_s3_bucket.uploads.arn}/*"]
      }
    ]
  })
}
