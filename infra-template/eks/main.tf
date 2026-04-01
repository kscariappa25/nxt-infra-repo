data "aws_caller_identity" "current" {}

locals {
  account_id             = data.aws_caller_identity.current.account_id
  service_tags           = { "environment" = "${var.cluster_environment}" }
  cluster_ebs_csi_addon_namespace = "kube-system"
  storage_class_name     = "${var.cluster_name}-storage-class"
}

module "ngem_ops_eks_cluster_logs_group" {
  source                   = "./modules/cloudwatch/log_group"
  log_group_name           = "${var.cluster_name}-log-group"
  log_types                = var.cloudwatch_log_group_log_types
  retention_period_in_days = var.cloudwatch_log_group_retention_period
  log_group_tags           = local.service_tags
  log_storage_class        = var.cloudwatch_log_group_log_storage_class
}

module "ngem_ops_app_cluster" {
  source                                = "./modules/eks_cluster"
  cluster_name                          = var.cluster_name
  cluster_tags                          = { "environment" = "${var.cluster_environment}" }
  cluster_kubernetes_version            = var.cluster_kubernetes_version
  enabled_cluster_log_types             = var.cloudwatch_log_group_log_types
  bootstrap_self_managed_addons_enabled = true
  cluster_security_group_ids            = var.cluster_security_group_ids
  cluster_endpoint_private_access       = false
  cluster_endpoint_public_access        = true
}

module "cluster_node_group" {
  source                                = "./modules/eks_node_groups"
  cluster_name                          = var.cluster_name
  cluster_role_arn                      = module.ngem_ops_app_cluster.cluster_role_arn
  cluster_node_group_subnet_id          = module.ngem_ops_app_cluster.ngem_ops_cluster_private_subnet_ids[0]
  cluster_kubernetes_version            = var.cluster_version
  ec2_ami_id                            = var.ec2_ami_id
  ec2_disk_size                         = var.ec2_disk_size
  cluster_tags                          = local.service_tags
  cluster_node_group_name               = var.cluster_node_group_name
  cluster_node_group_manager_role_name  = var.cluster_node_group_manager_role_name
  cluster_node_group_role_policy_arns   = var.cluster_node_group_role_policy_arns
  cluster_node_group_ec2_instance_types = var.node_group_ec2_instance_types
}

module "ngem_ops_cluster_ebs_storage" {
  source                                    = "./modules/eks_storage"
  cluster_name                              = var.cluster_name
  storage_class_availability_zones          = var.cluster_node_group_ebs_availability_zones
  ebs_csi_service_account_name             = var.cluster_ebs_csi_addon_service_account_name
  ebs_csi_service_account_role_name        = var.cluster_ebs_csi_add_on_role_name
  ebs_csi_service_account_role_iam_policies = var.cluster_ebs_csi_add_on_iam_policies
  ebs_csi_service_account_namespace        = var.cluster_ebs_csi_addon_namespace
  ebs_storage_class_name                   = local.storage_class_name
}

module "cluster_load_balancer_controller_sa_role_policy" {
  source       = "./modules/iam/policies"
  cluster_name = var.cluster_name
}

module "cluster_amp_stack" {
  source       = "./modules/managed_prometheus"
  cluster_name = var.cluster_name
}

module "ngem_ops_cluster_external_secrets_irsa" {
  source                                 = "./modules/eks_irsa/external_secrets"
  cluster_name                           = var.cluster_name
  service_account_name                   = "external-secrets-sa"
  service_account_role_name              = var.cluster_external_secrets_add_on_role_name
  service_account_namespace              = "default"
  cluster_openid_connect_provider_url    = module.ngem_ops_app_cluster.cluster_openid_connect_provider_url
  cluster_endpoint                       = module.ngem_ops_app_cluster.cluster_endpoint
  service_account_helm_release_name      = "external-secrets"
  service_account_helm_release_namespace = "default"
}

module "ngem_ops_cluster_external_secrets_irsa_backend" {
  source                                 = "./modules/eks_irsa/external_secrets"
  cluster_name                           = var.cluster_name
  service_account_name                   = "backend-external-secrets-sa"
  service_account_role_name              = "backend-${var.cluster_external_secrets_add_on_role_name}"
  service_account_namespace              = "backend"
  cluster_openid_connect_provider_url    = module.ngem_ops_app_cluster.cluster_openid_connect_provider_url
  cluster_endpoint                       = module.ngem_ops_app_cluster.cluster_endpoint
  service_account_helm_release_name      = "external-secrets"
  service_account_helm_release_namespace = "backend"
}

module "ngem_ops_cluster_external_secrets_irsa_frontend" {
  source                                 = "./modules/eks_irsa/external_secrets"
  cluster_name                           = var.cluster_name
  service_account_name                   = "frontend-external-secrets-sa"
  service_account_role_name              = "frontend-${var.cluster_external_secrets_add_on_role_name}"
  service_account_namespace              = "frontend"
  cluster_openid_connect_provider_url    = module.ngem_ops_app_cluster.cluster_openid_connect_provider_url
  cluster_endpoint                       = module.ngem_ops_app_cluster.cluster_endpoint
  service_account_helm_release_name      = "external-secrets"
  service_account_helm_release_namespace = "frontend"
}
