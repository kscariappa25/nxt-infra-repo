resource "aws_cloudwatch_log_group" "ngem_ops_eks_cloudwatch_log_group" {
  name              = var.log_group_name
  retention_in_days = var.retention_period_in_days
  tags              = var.log_group_tags
  log_group_class   = var.log_storage_class
}
