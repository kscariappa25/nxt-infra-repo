resource "aws_s3_bucket" "s3_bucket" {
  bucket = var.bucket_name
  lifecycle {
    prevent_destroy = true
  }
  tags = var.bucket_tags
}

resource "aws_s3_bucket_versioning" "s3_bucket_state_state" {
  bucket = aws_s3_bucket.s3_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "s3_bucket_encryption" {
  bucket = aws_s3_bucket.s3_bucket.id
  rule {
    bucket_key_enabled = true
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
