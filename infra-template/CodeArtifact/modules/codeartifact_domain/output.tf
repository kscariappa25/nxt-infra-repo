output "domain_name" {
  description = "CodeArtifact domain name"
  value       = aws_codeartifact_domain.nrp-domain.domain
}

output "domain_arn" {
  description = "CodeArtifact domain ARN"
  value       = aws_codeartifact_domain.nrp-domain.arn
}
