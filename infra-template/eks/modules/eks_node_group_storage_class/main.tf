# Storage class module - currently commented out, managed via eks_storage module instead
# data "aws_caller_identity" "current" {}
# data "aws_eks_cluster" "eks_cluster" { name = var.cluster_name }
# data "aws_eks_cluster_auth" "eks_cluster_auth" { name = var.cluster_name }
# provider "kubernetes" { ... }
# resource "kubernetes_storage_class" "cluster_node_group_storage_class" { ... }
