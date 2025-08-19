#
# Aurora PostgreSQL Cluster Alarms - Outputs
#

output "cluster_cpu_alarm_arn" {
  description = "ARN of the cluster CPU utilization alarm"
  value       = var.create_cluster_cpu_alarm ? aws_cloudwatch_metric_alarm.aurora_cpu_utilization[0].arn : null
}

output "cluster_cpu_alarm_name" {
  description = "Name of the cluster CPU utilization alarm"
  value       = var.create_cluster_cpu_alarm ? aws_cloudwatch_metric_alarm.aurora_cpu_utilization[0].alarm_name : null
}

output "cluster_storage_left_alarm_arn" {
  description = "ARN of the cluster storage left alarm"
  value       = var.create_cluster_storage_left_alarm ? aws_cloudwatch_metric_alarm.aurora_storage_space[0].arn : null
}

output "cluster_storage_left_alarm_name" {
  description = "Name of the cluster storage left alarm"
  value       = var.create_cluster_storage_left_alarm ? aws_cloudwatch_metric_alarm.aurora_storage_space[0].alarm_name : null
}

output "cluster_dml_latency_alarm_arn" {
  description = "ARN of the cluster DML latency alarm"
  value       = var.create_cluster_dml_latency_alarm ? aws_cloudwatch_metric_alarm.aurora_dml_latency[0].arn : null
}

output "cluster_dml_latency_alarm_name" {
  description = "Name of the cluster DML latency alarm"
  value       = var.create_cluster_dml_latency_alarm ? aws_cloudwatch_metric_alarm.aurora_dml_latency[0].alarm_name : null
}

output "cluster_select_latency_alarm_arn" {
  description = "ARN of the cluster SELECT latency alarm"
  value       = var.create_cluster_select_latency_alarm ? aws_cloudwatch_metric_alarm.aurora_select_latency[0].arn : null
}

output "cluster_select_latency_alarm_name" {
  description = "Name of the cluster SELECT latency alarm"
  value       = var.create_cluster_select_latency_alarm ? aws_cloudwatch_metric_alarm.aurora_select_latency[0].alarm_name : null
}

output "instance_freeable_memory_alarm_arns" {
  description = "Map of instance identifier to FreeableMemory alarm ARN"
  value       = { for k, v in aws_cloudwatch_metric_alarm.aurora_freeable_memory : k => v.arn }
}

output "instance_database_connections_alarm_arns" {
  description = "Map of instance identifier to DatabaseConnections alarm ARN"
  value       = { for k, v in aws_cloudwatch_metric_alarm.aurora_database_connections : k => v.arn }
}

output "instance_disk_queue_depth_alarm_arns" {
  description = "Map of instance identifier to DiskQueueDepth alarm ARN"
  value       = { for k, v in aws_cloudwatch_metric_alarm.aurora_disk_queue_depth : k => v.arn }
}

output "instance_connection_count_anomalous_alarm_arns" {
  description = "Map of instance identifier to anomalous DatabaseConnections alarm ARN"
  value       = { for k, v in aws_cloudwatch_metric_alarm.aurora_database_connection_count_anomalous : k => v.arn }
}

output "maximum_used_transaction_ids_alarm_arn" {
  description = "ARN of the MaximumUsedTransactionIDs alarm"
  value       = var.create_instance_maximum_used_transaction_ids_alarm ? aws_cloudwatch_metric_alarm.aurora_maximum_used_transaction_ids[0].arn : null
}

output "maximum_used_transaction_ids_alarm_name" {
  description = "Name of the MaximumUsedTransactionIDs alarm"
  value       = var.create_instance_maximum_used_transaction_ids_alarm ? aws_cloudwatch_metric_alarm.aurora_maximum_used_transaction_ids[0].alarm_name : null
}

output "all_alarm_arns" {
  description = "List of ARNs for all created alarms"
  value = concat(
    var.create_cluster_cpu_alarm ? [aws_cloudwatch_metric_alarm.aurora_cpu_utilization[0].arn] : [],
    var.create_cluster_storage_left_alarm ? [aws_cloudwatch_metric_alarm.aurora_storage_space[0].arn] : [],
    var.create_cluster_dml_latency_alarm ? [aws_cloudwatch_metric_alarm.aurora_dml_latency[0].arn] : [],
    var.create_cluster_select_latency_alarm ? [aws_cloudwatch_metric_alarm.aurora_select_latency[0].arn] : [],
    values({ for k, v in aws_cloudwatch_metric_alarm.aurora_freeable_memory : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.aurora_database_connections : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.aurora_disk_queue_depth : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.aurora_database_connection_count_anomalous : k => v.arn }),
    var.create_instance_maximum_used_transaction_ids_alarm ? [aws_cloudwatch_metric_alarm.aurora_maximum_used_transaction_ids[0].arn] : []
  )
}
