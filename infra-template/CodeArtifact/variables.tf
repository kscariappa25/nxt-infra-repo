variable "dev_account_id" {
  description = "AWS Account ID of the Development account"
  type        = string
}

variable "domain_name" {
  description = "Name of the CodeArtifact domain"
  type        = string
  default     = "nrp-domain"
}

variable "domain_description" {
  description = "Description of the CodeArtifact domain"
  type        = string
  default     = "Domain for NRP Development CodeArtifact packages"
}

variable "authorized_accounts" {
  description = "List of AWS Account IDs allowed to access this repository (e.g., Build Accounts)"
  type        = list(string)
  default     = []
}

variable "region" {
  description = "region where Code repo to be created"
  type        = string
  default     = "us-east-1"
}

variable "repository_name" {
  type        = string
  description = "Name of the CodeArtifact repository"
}

variable "repository_description" {
  type        = string
  description = "Optional description of the repository"
  default     = "CodeArtifact repository for NPM and NuGet"
}

variable "external_connections" {
  type        = list(string)
  description = "List of external connection strings (e.g., ['public:npmjs', 'public:nuget-org'])."
  default     = []
}
