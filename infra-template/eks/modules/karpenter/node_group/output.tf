output "karpenter_interruption_queue_arn" {
  value = aws_sqs_queue.karpenter_interruption_queue.arn
}
