# resource "aws_eks_addon" "cluster_ebs_csi_addon" {
#   cluster_name                = var.cluster_name
#   addon_name                  = "aws-ebs-csi-driver"
#   addon_version               = "v1.37.0-eksbuild.1"
#   resolve_conflicts_on_create = "OVERWRITE"
#   resolve_conflicts_on_update = "PRESERVE"
#   service_account_role_arn    = var.cluster_ebs_csi_add_on_role_arn
# }
