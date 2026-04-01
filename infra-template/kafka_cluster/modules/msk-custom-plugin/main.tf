resource "aws_s3_bucket" "ngem_msk_custom_plugin" {
  bucket = var.aws_s3_bucket_name
  tags   = var.tags
}

resource "aws_s3_object" "ngem_msk_custom_plugin_object" {
  bucket = aws_s3_bucket.ngem_msk_custom_plugin.id
  key    = "debezium-connector-sqlserver-custom-plugin.zip"
  source = "debezium-connector-sqlserver-custom-plugin.zip"
  etag   = filemd5("debezium-connector-sqlserver-custom-plugin.zip")
}

resource "aws_mskconnect_custom_plugin" "ngem_msk_custom_plugin" {
  name         = var.aws_mskconnect_custom_plugin
  content_type = "ZIP"

  location {
    s3 {
      bucket_arn = aws_s3_bucket.ngem_msk_custom_plugin.arn
      file_key   = aws_s3_object.ngem_msk_custom_plugin_object.key
    }
  }
  tags = var.tags
}
