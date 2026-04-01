output "npm_endpoint" {
  description = "The endpoint for npm (use with npm config)"
  value       = data.aws_codeartifact_repository_endpoint.npm.repository_endpoint
}

output "nuget_endpoint" {
  description = "The endpoint for NuGet (use with dotnet nuget add source)"
  value       = data.aws_codeartifact_repository_endpoint.nuget.repository_endpoint
}

output "repository_arn" {
  value = aws_codeartifact_repository.main.arn
}
