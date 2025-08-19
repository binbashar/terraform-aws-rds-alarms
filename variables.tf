#
# Aurora PostgreSQL Cluster Alarms - Variables
#
variable "cluster_identifier" {
  description = "Aurora DB cluster identifier to monitor"
  type        = string
}

variable "instance_identifiers" {
  description = "List of Aurora DB instance identifiers (writer/reader) for per-instance alarms"
  type        = list(string)
  default     = []
}

#
# Optional single-topic fallback for actions
#
variable "sns_topic_arn" {
  description = "SNS topic ARN used for both alarm and OK actions when explicit actions are not provided"
  type        = string
  default     = null
}

#
# Cluster CPU
#
variable "create_cluster_cpu_alarm" {
  description = "Create cluster-level CPU utilization alarm"
  type        = bool
  default     = true
}

variable "cpu_utilization_threshold" {
  description = "CPU utilization threshold percentage"
  type        = number
  default     = 80
}

variable "cpu_evaluation_periods" {
  description = "Number of evaluation periods for CPU alarm"
  type        = number
  default     = 5
}

variable "cpu_period" {
  description = "Evaluation period in seconds for CPU alarm"
  type        = number
  default     = 60
}

#
# Cluster storage left (AuroraVolumeBytesLeftTotal)
#
variable "create_cluster_storage_left_alarm" {
  description = "Create cluster-level storage left alarm"
  type        = bool
  default     = true
}

variable "storage_left_threshold_bytes" {
  description = "Threshold for AuroraVolumeBytesLeftTotal in bytes"
  type        = number
  default     = 10737418240 // 10 GiB
}

variable "storage_left_evaluation_periods" {
  description = "Evaluation periods for storage left alarm"
  type        = number
  default     = 5
}

variable "storage_left_period" {
  description = "Period (seconds) for storage left metric"
  type        = number
  default     = 60
}

#
# DML latency (cluster)
#
variable "create_cluster_dml_latency_alarm" {
  description = "Create cluster-level DML latency alarm"
  type        = bool
  default     = true
}

variable "dml_latency_threshold_seconds" {
  description = "DML latency threshold in seconds"
  type        = number
  default     = 0.5
}

variable "dml_latency_evaluation_periods" {
  description = "Evaluation periods for DML latency alarm"
  type        = number
  default     = 10
}

variable "dml_latency_period" {
  description = "Period (seconds) for DML latency metric"
  type        = number
  default     = 60
}

#
# SELECT latency (cluster)
#
variable "create_cluster_select_latency_alarm" {
  description = "Create cluster-level SELECT latency alarm"
  type        = bool
  default     = true
}

variable "select_latency_threshold_seconds" {
  description = "SELECT latency threshold in seconds"
  type        = number
  default     = 0.5
}

variable "select_latency_evaluation_periods" {
  description = "Evaluation periods for SELECT latency alarm"
  type        = number
  default     = 10
}

variable "select_latency_period" {
  description = "Period (seconds) for SELECT latency metric"
  type        = number
  default     = 60
}

#
# Per-instance: Freeable memory
#
variable "create_instance_freeable_memory_alarm" {
  description = "Create per-instance FreeableMemory alarms"
  type        = bool
  default     = true
}

variable "freeable_memory_threshold_bytes" {
  description = "Freeable memory threshold per instance in bytes"
  type        = number
  default     = 1073741824 // 1 GiB
}

variable "freeable_memory_evaluation_periods" {
  description = "Evaluation periods for freeable memory alarm"
  type        = number
  default     = 5
}

variable "freeable_memory_period" {
  description = "Period (seconds) for freeable memory metric"
  type        = number
  default     = 60
}

#
# Per-instance: Disk queue depth
#
variable "create_instance_disk_queue_depth_alarm" {
  description = "Create per-instance DiskQueueDepth alarms"
  type        = bool
  default     = true
}

variable "disk_queue_depth_threshold" {
  description = "Disk queue depth threshold per instance"
  type        = number
  default     = 64
}

variable "disk_queue_depth_evaluation_periods" {
  description = "Evaluation periods for disk queue depth alarm"
  type        = number
  default     = 5
}

variable "disk_queue_depth_period" {
  description = "Period (seconds) for disk queue depth metric"
  type        = number
  default     = 60
}

#
# Per-instance: Database connections
#
variable "create_instance_connections_alarm" {
  description = "Create per-instance DatabaseConnections alarms"
  type        = bool
  default     = true
}

variable "database_connections_threshold" {
  description = "Database connections threshold per instance"
  type        = number
  default     = 100
}

variable "database_connections_evaluation_periods" {
  description = "Evaluation periods for database connections alarm"
  type        = number
  default     = 5
}

variable "database_connections_period" {
  description = "Period (seconds) for database connections metric"
  type        = number
  default     = 60
}

#
# Per-instance: Database connection count anomalous
#
variable "create_instance_connection_count_anomalous_alarm" {
  description = "Create per-instance DatabaseConnectionCountAnomalous alarms"
  type        = bool
  default     = true
}

variable "connection_count_anomalous_evaluation_periods" {
  description = "Evaluation periods for database connection count anomalous alarm"
  type        = number
  default     = 3
}

variable "connection_count_anomalous_period" {
  description = "Period (seconds) for database connection count anomalous metric"
  type        = number
  default     = 600
}

variable "connection_count_anomalous_band_width" {
  description = "Band width for anomaly detection"
  type        = number
  default     = 2
}

#
# Per-instance: Maximum used transaction IDs
#
variable "create_instance_maximum_used_transaction_ids_alarm" {
  description = "Create per-instance MaximumUsedTransactionIDs alarms"
  type        = bool
  default     = true
}

variable "maximum_used_transaction_ids_evaluation_periods" {
  description = "Evaluation periods for maximum used transaction IDs alarm"
  type        = number
  default     = 5
}

variable "maximum_used_transaction_ids_period" {
  description = "Period (seconds) for maximum used transaction IDs metric"
  type        = number
  default     = 60
}

variable "maximum_used_transaction_ids_threshold" {
  description = "Threshold for maximum used transaction IDs alarm"
  type        = number
  default     = 1000000000
}

#
# Common Alarm Variables
#
variable "alarm_actions" {
  description = "List of ARNs to notify when alarm state is ALARM"
  type        = list(string)
  default     = []
}

variable "ok_actions" {
  description = "List of ARNs to notify when alarm state is OK"
  type        = list(string)
  default     = []
}

variable "insufficient_data_actions" {
  description = "List of ARNs to notify when alarm state is INSUFFICIENT_DATA"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "A mapping of tags to assign to the CloudWatch alarms"
  type        = map(string)
  default     = {}
}
