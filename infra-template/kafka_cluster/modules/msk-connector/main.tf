locals {
  connector_config = jsondecode(file("${path.module}/connector_config.json"))
}

resource "aws_mskconnect_connector" "ngem-ops-msk-dev-msk-connector" {
  name                 = var.aws_mskconnect_connector_name
  kafkaconnect_version = "3.7.x"

  capacity {
    autoscaling {
      mcu_count        = 1
      min_worker_count = 1
      max_worker_count = 2
      scale_in_policy {
        cpu_utilization_percentage = 20
      }
      scale_out_policy {
        cpu_utilization_percentage = 80
      }
    }
  }

  connector_configuration = local.connector_config

  kafka_cluster {
    apache_kafka_cluster {
      bootstrap_servers = var.msk_cluster_bootstrap_servers
      vpc {
        subnets         = var.subnet_ids
        security_groups = var.security_group_ids
      }
    }
  }

  kafka_cluster_client_authentication {
    authentication_type = "IAM"
  }

  kafka_cluster_encryption_in_transit {
    encryption_type = "TLS"
  }

  plugin {
    custom_plugin {
      arn      = aws_mskconnect_custom_plugin.ngem_msk_custom_plugin.arn
      revision = aws_mskconnect_custom_plugin.ngem_msk_custom_plugin.latest_revision
    }
  }

  service_execution_role_arn = aws_iam_role.msk_connect_exec_role.arn

  worker_configuration {
    arn      = aws_mskconnect_worker_configuration.ngem_ops_msk_worker_config.arn
    revision = aws_mskconnect_worker_configuration.ngem_ops_msk_worker_config.latest_revision
  }
}
