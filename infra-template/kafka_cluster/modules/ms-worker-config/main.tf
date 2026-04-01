resource "aws_mskconnect_worker_configuration" "ngem_ops_msk_worker_config" {
  name                    = var.worker_configuration_name
  description             = "MSK Connect worker configuration example"
  properties_file_content = file(var.worker_properties_file)
  tags                    = var.tags
}
