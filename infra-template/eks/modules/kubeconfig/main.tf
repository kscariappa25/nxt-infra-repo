locals {
  kubeconfig = templatefile("./kubeconfig.tpl", {
    kubeconfig_name                   = var.cluster_arn
    endpoint                          = var.cluster_endpoint
    cluster_auth_base64               = var.cluster_auth_base64_data
    aws_authenticator_command         = "aws"
    aws_authenticator_command_args    = ["--region", var.region, "eks", "get-token", "--cluster-name", var.cluster_name, "--output", "json"]
    aws_authenticator_additional_args = []
    aws_authenticator_env_variables   = {}
  })
}
