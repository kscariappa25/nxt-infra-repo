resource "aws_iam_openid_connect_provider" "cluster_iam_openid_connect_provider" {
  url             = var.cluster_iam_openid_connect_provider_url
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = var.cluster_iam_cert_cert_sha1_fingerprint
}
