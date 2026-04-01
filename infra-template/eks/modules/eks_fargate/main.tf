module "cluster_iam_fargate_pods_execution_role" {
  source                      = "../iam/roles"
  role_name                   = "${var.cluster_name}-fargate-pods-execution-role"
  assume_service              = ["eks-fargate-pods.amazonaws.com"]
  iam_service_role_policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
}

resource "aws_eks_fargate_profile" "ngem_ops_eks_cluster_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "${var.cluster_name}-fargate-profile"
  pod_execution_role_arn = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = var.fargate_profile_selector_namespace
  }
  selector {
    namespace = "default"
  }
  tags       = var.cluster_tags
  depends_on = [var.resource_depends_on]
}

resource "aws_eks_fargate_profile" "ngem_ops_argocd_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "argocd-fargate-profile"
  pod_execution_role_arn = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = "argocd"
  }
  selector {
    namespace = "default"
  }
  tags       = var.cluster_tags
  depends_on = [var.resource_depends_on]
}

resource "aws_eks_fargate_profile" "aws_ingress_controller_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "aws-ingress-controller-fargate-profile"
  pod_execution_role_arn = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = "aws-ingress-controller"
  }
  tags       = var.cluster_tags
  depends_on = [var.resource_depends_on]
}

resource "aws_eks_fargate_profile" "coredns_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "coredns-fargate-profile"
  pod_execution_role_arn = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = "kube-system"
    labels = {
      k8s-app = "kube-dns"
    }
  }
  tags       = var.cluster_tags
  depends_on = [var.resource_depends_on]
}

resource "aws_eks_fargate_profile" "pod_identity_agent_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "pod-identity-agent-profile"
  pod_execution_role_arn = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = "kube-system"
    labels = {
      k8s-app = "kube-dns"
    }
  }
  tags       = var.cluster_tags
  depends_on = [var.resource_depends_on]
}

resource "aws_iam_role_policy_attachment" "iam_service_role_inline_policy_attachment" {
  for_each   = toset(var.fargate_pod_manager_policies)
  policy_arn = each.key
  role       = module.cluster_iam_fargate_pods_execution_role.iam_role_name
}

resource "aws_eks_fargate_profile" "system_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "system-fargate-profile"
  pod_execution_role_arn = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = "kube-system"
  }
  tags       = var.cluster_tags
  depends_on = [var.resource_depends_on]
}
