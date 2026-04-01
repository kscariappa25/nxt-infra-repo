resource "aws_eks_addon" "coredns_amazon_eks_addon" {
  cluster_name                = var.cluster_name
  addon_name                  = "coredns"
  addon_version               = "v1.11.3-eksbuild.1"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"
  configuration_values = jsonencode({
    computeType = "Fargate"
  })
  depends_on = [
    var.coredns_fargate_profile
  ]
}

resource "aws_eks_addon" "pod_identity_agent_eks_addon" {
  cluster_name                = var.cluster_name
  addon_name                  = "eks-pod-identity-agent"
  addon_version               = "v1.3.4-eksbuild.1"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  depends_on = [
    var.coredns_fargate_profile
  ]
}

resource "aws_eks_addon" "vpc_cni_eks_addon" {
  cluster_name                = var.cluster_name
  addon_name                  = "vpc-cni"
  addon_version               = "v1.19.0-eksbuild.1"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  depends_on = [
    var.coredns_fargate_profile
  ]
}

resource "aws_eks_addon" "kube_proxy_eks_addon" {
  cluster_name                = var.cluster_name
  addon_name                  = "kube-proxy"
  addon_version               = "v1.31.2-eksbuild.3"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  depends_on = [
    var.coredns_fargate_profile
  ]
}
