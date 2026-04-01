output "codeartifact_repository_arn" {
  description = "AWS CodeArtifact repository ARN"
  value       = aws_codeartifact_repository.ngem_ops_python_repository.arn
}
