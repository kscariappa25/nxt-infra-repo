module "ngem_ops_kafka" {
  source                              = "./modules/kafka"
  region                              = "${var.region}"
  number_of_broker_nodes              = var.number_of_broker_nodes
  msk_cluster_name                    = "${var.msk_cluster_name}"
  msk_cluster_kafka_version           = "${var.msk_cluster_kafka_version}"
  msk_vpc_id                          = "${var.msk_vpc_id}"
  msk_private_subnet_ids              = var.msk_private_subnet_ids
  msk_private_cidr_blocks             = var.msk_private_cidr_blocks
  msk_cluster_instance_type           = "${var.msk_cluster_server_instance_type}"
  msk_cluster_ebs_storage_volume_size = "${var.msk_cluster_ebs_storage_volume_size}"
  tags                                = var.tags
}
