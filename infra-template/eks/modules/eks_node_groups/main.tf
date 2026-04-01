resource "aws_iam_role" "cluster_node_group_manager_role" {
  name = var.cluster_node_group_manager_role_name

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "cluster_node_group_role_policy_attachment" {
  for_each   = toset(var.cluster_node_group_role_policy_arns)
  policy_arn = each.key
  role       = aws_iam_role.cluster_node_group_manager_role.name
}

resource "aws_eks_node_group" "cluster_node_group" {
  cluster_name    = var.cluster_name
  node_group_name = var.cluster_node_group_name
  node_role_arn   = aws_iam_role.cluster_node_group_manager_role.arn
  subnet_ids      = [var.cluster_node_group_subnet_id]

  scaling_config {
    desired_size = 2
    max_size     = 5
    min_size     = 2
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    "node-group-instance" = "true"
  }

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  disk_size      = 100
  instance_types = var.cluster_node_group_ec2_instance_types

  depends_on = [
    aws_iam_role_policy_attachment.cluster_node_group_role_policy_attachment
  ]
}
