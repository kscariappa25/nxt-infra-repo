variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    application = "ngem-ops-dev"
  }
}

variable "aws_s3_bucket_name" {
  type = string
}

variable "aws_mskconnect_custom_plugin" {
  type = string
}
