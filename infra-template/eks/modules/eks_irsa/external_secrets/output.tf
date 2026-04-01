output "service_account_role_arn" {
  description = "AWS EKS service account role ARN"
  value       = aws_iam_role.service_account_role.arn
}
