resource "aws_sqs_queue" "cluster_queue" {
  name                      = "${var.cluster_name}-queue"
  delay_seconds             = 90
  max_message_size          = 2048
  message_retention_seconds = 86400
  receive_wait_time_seconds = 10
  tags                      = var.queue_tags
}
