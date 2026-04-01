variable "cluster_iam_openid_connect_provider_url" {
  type        = string
  description = "AWS EKS cluster provider url"
}

variable "cluster_iam_cert_cert_sha1_fingerprint" {
  type        = list(string)
  description = "AWS EKS cluster cert sha1 fingerprint"
}
