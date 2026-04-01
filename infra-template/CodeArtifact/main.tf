module "codeartifact_domain" {
  source             = "./modules/codeartifact_domain"
  domain_name        = var.domain_name
  domain_description = var.domain_description
}

module "codeartifact_repo" {
  source                 = "./modules/codeartifact_repository"
  domain_name            = var.domain_name
  repository_name        = var.repository_name
  repository_description = var.repository_description
  external_connections   = var.external_connections
  authorized_accounts    = var.authorized_accounts
  dev_account_id         = var.dev_account_id
  region                 = var.region
}
