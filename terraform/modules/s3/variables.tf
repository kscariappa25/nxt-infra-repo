variable "bucket_name" {
  description = "S3 bucket name"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "bucket_tags" {
  description = "Tags to be applied to resources"
  type        = map(string)
}
