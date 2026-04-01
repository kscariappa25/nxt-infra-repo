output "karpenter_interruption_queue_arn" {
  value = aws_sqs_queue.karpenter_interruption_queue.arn
}

output "karpenter_iam_fargate_pods_execution_role_arn" {
  value = module.karpenter_iam_fargate_pods_execution_role.iam_role_arn
}
