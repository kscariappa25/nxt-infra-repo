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
