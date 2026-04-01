output "arn" {
  description = "Amazon Resource Name (ARN) of the MSK cluster"
  value       = try(aws_msk_cluster.ngem_ops_msk_cluster.arn, null)
}

output "bootstrap_brokers" {
  description = "Comma separated list of one or more hostname:port pairs of kafka brokers"
  value = compact([
    try(aws_msk_cluster.ngem_ops_msk_cluster.bootstrap_brokers, null),
    try(aws_msk_cluster.ngem_ops_msk_cluster.bootstrap_brokers_sasl_iam, null),
    try(aws_msk_cluster.ngem_ops_msk_cluster.bootstrap_brokers_sasl_scram, null),
    try(aws_msk_cluster.ngem_ops_msk_cluster.bootstrap_brokers_tls, null),
  ])
}

output "bootstrap_brokers_sasl_iam" {
  description = "One or more DNS names and SASL IAM port pairs"
  value       = try(aws_msk_cluster.ngem_ops_msk_cluster.bootstrap_brokers_sasl_iam, null)
}

output "bootstrap_brokers_tls" {
  description = "One or more DNS names and TLS port pairs"
  value       = try(aws_msk_cluster.ngem_ops_msk_cluster.bootstrap_brokers_tls, null)
}

output "cluster_uuid" {
  description = "UUID of the MSK cluster, for use in IAM policies"
  value       = try(aws_msk_cluster.ngem_ops_msk_cluster.cluster_uuid, null)
}

output "current_version" {
  description = "Current version of the MSK Cluster used for updates"
  value       = try(aws_msk_cluster.ngem_ops_msk_cluster.current_version, null)
}

output "zookeeper_connect_string" {
  description = "A comma separated list of one or more hostname:port pairs to connect to Apache Zookeeper"
  value       = try(aws_msk_cluster.ngem_ops_msk_cluster.zookeeper_connect_string, null)
}
