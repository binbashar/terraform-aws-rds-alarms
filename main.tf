#
# Aurora PostgreSQL Cluster CloudWatch Alarms Module
# Cluster-level alarms plus per-instance alarms for specified instances
#

locals {
  alarm_actions = length(var.alarm_actions) > 0 ? var.alarm_actions : (
    var.sns_topic_arn != null && var.sns_topic_arn != "" ? [var.sns_topic_arn] : []
  )
  ok_actions = length(var.ok_actions) > 0 ? var.ok_actions : (
    var.sns_topic_arn != null && var.sns_topic_arn != "" ? [var.sns_topic_arn] : []
  )
}

# CPU Utilization (Cluster-wide)
resource "aws_cloudwatch_metric_alarm" "aurora_cpu_utilization" {
  count               = var.create_cluster_cpu_alarm ? 1 : 0

  alarm_name          = "${var.cluster_identifier}-cpu-utilization-high"
  alarm_description   = "Aurora cluster CPU utilization is high."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.cpu_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = var.cpu_period
  statistic           = "Average"
  threshold           = var.cpu_utilization_threshold

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBClusterIdentifier = var.cluster_identifier
  }

  tags = var.tags
}

# Free Storage Space (Aurora cluster volume bytes left)
resource "aws_cloudwatch_metric_alarm" "aurora_storage_space" {
  count               = var.create_cluster_storage_left_alarm ? 1 : 0

  alarm_name          = "${var.cluster_identifier}-free-storage-low"
  alarm_description   = "Aurora cluster is low on free storage space."
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = var.storage_left_evaluation_periods
  metric_name         = "AuroraVolumeBytesLeftTotal"
  namespace           = "AWS/RDS"
  period              = var.storage_left_period
  statistic           = "Minimum"
  threshold           = var.storage_left_threshold_bytes
  unit                = "Bytes"

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBClusterIdentifier = var.cluster_identifier
  }

  tags = var.tags
}

# DML Latency (cluster)
resource "aws_cloudwatch_metric_alarm" "aurora_dml_latency" {
  count               = var.create_cluster_dml_latency_alarm ? 1 : 0

  alarm_name          = "${var.cluster_identifier}-dml-latency-high"
  alarm_description   = "Aurora cluster DML (write) latency is high."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.dml_latency_evaluation_periods
  metric_name         = "DMLLatency"
  namespace           = "AWS/RDS"
  period              = var.dml_latency_period
  statistic           = "Average"
  threshold           = var.dml_latency_threshold_seconds
  unit                = "Seconds"

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBClusterIdentifier = var.cluster_identifier
  }

  tags = var.tags
}

# Select Latency (cluster)
resource "aws_cloudwatch_metric_alarm" "aurora_select_latency" {
  count               = var.create_cluster_select_latency_alarm ? 1 : 0

  alarm_name          = "${var.cluster_identifier}-select-latency-high"
  alarm_description   = "Aurora cluster SELECT (read) latency is high."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.select_latency_evaluation_periods
  metric_name         = "SelectLatency"
  namespace           = "AWS/RDS"
  period              = var.select_latency_period
  statistic           = "Average"
  threshold           = var.select_latency_threshold_seconds
  unit                = "Seconds"

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBClusterIdentifier = var.cluster_identifier
  }

  tags = var.tags
}

#
# --- Instance-level alarms (per instance in the cluster) ---
#

# Freeable Memory (per instance)
resource "aws_cloudwatch_metric_alarm" "aurora_freeable_memory" {
  for_each            = var.create_instance_freeable_memory_alarm ? toset(var.instance_identifiers) : toset([])

  alarm_name          = "${each.key}-freeable-memory-low"
  alarm_description   = "Aurora instance ${each.key} is low on freeable memory."
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = var.freeable_memory_evaluation_periods
  metric_name         = "FreeableMemory"
  namespace           = "AWS/RDS"
  period              = var.freeable_memory_period
  statistic           = "Average"
  threshold           = var.freeable_memory_threshold_bytes
  unit                = "Bytes"

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBInstanceIdentifier = each.key
  }

  tags = var.tags
}

# Disk Utilization
resource "aws_cloudwatch_metric_alarm" "aurora_disk_queue_depth" {
  for_each            = var.create_instance_disk_queue_depth_alarm ? toset(var.instance_identifiers) : toset([])

  alarm_name          = "${each.key}-disk-queue-depth-high"
  alarm_description   = "Average database disk queue depth is too high, performance may be negatively impacted."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.disk_queue_depth_evaluation_periods
  metric_name         = "DiskQueueDepth"
  namespace           = "AWS/RDS"
  period              = var.disk_queue_depth_period
  statistic           = "Average"
  threshold           = var.disk_queue_depth_threshold
  
  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBInstanceIdentifier = each.key
  }
  
  tags = var.tags
}

# Database Connections (per instance)
resource "aws_cloudwatch_metric_alarm" "aurora_database_connections" {
  for_each            = var.create_instance_connections_alarm ? toset(var.instance_identifiers) : toset([])

  alarm_name          = "${each.key}-database-connections-high"
  alarm_description   = "Aurora instance ${each.key} has a high number of database connections."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.database_connections_evaluation_periods
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = var.database_connections_period
  statistic           = "Average"
  threshold           = var.database_connections_threshold

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  dimensions = {
    DBInstanceIdentifier = each.key
  }

  tags = var.tags
}

# Connection Count
resource "aws_cloudwatch_metric_alarm" "aurora_database_connection_count_anomalous" {
  for_each            = var.create_instance_connection_count_anomalous_alarm ? toset(var.instance_identifiers) : toset([])

  alarm_name          = "${each.key}-database-connection-count-anomalous"
  alarm_description   = "Anomalous database connection count detected. Something unusual is happening."
  comparison_operator = "GreaterThanUpperThreshold"
  evaluation_periods  = var.connection_count_anomalous_evaluation_periods
  threshold_metric_id = "e1"

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  metric_query {
    id          = "e1"
    expression  = "ANOMALY_DETECTION_BAND(m1, ${var.connection_count_anomalous_band_width})"
    label       = "DatabaseConnections (Expected)"
    return_data = "true"
  }

  metric_query {
    id          = "m1"
    return_data = "true"
    metric {
      metric_name = "DatabaseConnections"
      namespace   = "AWS/RDS"
      period      = var.connection_count_anomalous_period
      stat        = "Average"
      unit        = "Count"

      dimensions = {
        DBInstanceIdentifier = each.key
      }
    }
  }

  tags = var.tags
}

# Early Warning System for Transaction ID Wraparound
# https://aws.amazon.com/blogs/database/implement-an-early-warning-system-for-transaction-id-wraparound-in-amazon-rds-for-postgresql/
resource "aws_cloudwatch_metric_alarm" "aurora_maximum_used_transaction_ids" {
  count               = var.create_instance_maximum_used_transaction_ids_alarm ? 1 : 0
  
  alarm_name          = "${var.cluster_identifier}-maximum-used-transaction-ids-high"
  alarm_description   = "Nearing a possible critical transaction ID wraparound."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.maximum_used_transaction_ids_evaluation_periods
  metric_name         = "MaximumUsedTransactionIDs"
  namespace           = "AWS/RDS"
  period              = var.maximum_used_transaction_ids_period
  statistic           = "Average"
  threshold           = var.maximum_used_transaction_ids_threshold

  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  insufficient_data_actions = var.insufficient_data_actions

  tags = var.tags
}
