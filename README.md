# Aurora PostgreSQL Cluster CloudWatch Alarms Module

This Terraform module creates CloudWatch alarms for Amazon Aurora PostgreSQL clusters. It includes cluster-level alarms (CPU, storage left, DML/SELECT latency) and per-instance alarms (FreeableMemory, DatabaseConnections, DiskQueueDepth). It also supports anomaly detection on connection counts and an early warning for transaction ID wraparound.

## Features

- **Cluster CPU Utilization**: Alerts when cluster CPU usage is high
- **Cluster Storage Left**: Alerts when `AuroraVolumeBytesLeftTotal` is low
- **Cluster Latency**: Alerts on `DMLLatency` and `SelectLatency`
- **Per-instance Freeable Memory**: `FreeableMemory` alarms for each instance
- **Per-instance Database Connections**: `DatabaseConnections` alarms per instance
- **Per-instance Disk Queue Depth**: `DiskQueueDepth` alarms to flag saturated storage IO
- **Connection Count Anomaly Detection**: Highlights unusual connection spikes using `ANOMALY_DETECTION_BAND`
- **Early Warning for Transaction ID Wraparound**: Optional alarm on `MaximumUsedTransactionIDs`
- **Flexible Configuration**: Enable/disable individual alarms as needed
- **Customizable Thresholds**: Configurable thresholds and evaluation periods
- **Action Integration**: Support for SNS topics, Lambda functions, and other alarm actions

## Usage

### Basic Usage (cluster + per-instance)

```hcl
module "aurora_pg_alarms" {
  source = "./"

  cluster_identifier   = "aurora-pg-prod"
  instance_identifiers = ["aurora-pg-prod-writer", "aurora-pg-prod-reader-1"]

  # Optional: single-topic fallback if alarm_actions/ok_actions are not provided
  sns_topic_arn = "arn:aws:sns:us-east-1:123456789012:alerts-topic"
  
  tags = {
    Environment = "production"
    Service     = "database"
  }
}
```

### Advanced Usage with Custom Thresholds

```hcl
module "aurora_pg_alarms" {
  source = "./"

  cluster_identifier   = "aurora-pg-prod"
  instance_identifiers = ["aurora-pg-prod-writer", "aurora-pg-prod-reader-1", "aurora-pg-prod-reader-2"]
  
  # Cluster CPU monitoring - alert if > 70% for 2 consecutive periods
  cpu_utilization_threshold = 70
  cpu_evaluation_periods    = 2
  cpu_period                = 300
  
  # Cluster storage left - alert if < 20 GB free
  storage_left_threshold_bytes = 21474836480 # 20 GB in bytes
  
  # Cluster latency
  dml_latency_threshold_seconds    = 0.5
  select_latency_threshold_seconds = 0.3
  
  # Per-instance thresholds
  freeable_memory_threshold_bytes = 2147483648 # 2 GiB
  database_connections_threshold  = 400
  
  # Notification actions
  alarm_actions = [
    "arn:aws:sns:us-east-1:123456789012:critical-alerts",
    "arn:aws:lambda:us-east-1:123456789012:function:alert-handler"
  ]
  
  ok_actions = [
    "arn:aws:sns:us-east-1:123456789012:ok-notifications"
  ]
  
  tags = {
    Environment = "production"
    Service     = "database"
    Owner       = "DBA Team"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 4.0 |

## Inputs

### Required Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| cluster_identifier | Aurora DB cluster identifier to monitor | `string` | n/a |
| instance_identifiers | List of Aurora DB instance identifiers to monitor | `list(string)` | `[]` |

### Cluster CPU Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_cluster_cpu_alarm | Whether to create cluster CPU utilization alarm | `bool` | `true` |
| cpu_utilization_threshold | CPU utilization threshold percentage | `number` | `80` |
| cpu_evaluation_periods | Number of evaluation periods for CPU alarm | `number` | `5` |
| cpu_period | Evaluation period in seconds for CPU alarm | `number` | `60` |

### Cluster Storage Left Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_cluster_storage_left_alarm | Whether to create cluster storage left alarm | `bool` | `true` |
| storage_left_threshold_bytes | Free storage left threshold in bytes | `number` | `10737418240` |
| storage_left_evaluation_periods | Evaluation periods for storage left alarm | `number` | `5` |
| storage_left_period | Evaluation period in seconds for storage left alarm | `number` | `60` |

### Cluster Latency Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_cluster_dml_latency_alarm | Whether to create DML latency alarm | `bool` | `true` |
| dml_latency_threshold_seconds | DML latency threshold in seconds | `number` | `0.5` |
| dml_latency_evaluation_periods | Number of evaluation periods for DML latency alarm | `number` | `10` |
| dml_latency_period | Evaluation period in seconds for DML latency alarm | `number` | `60` |
| create_cluster_select_latency_alarm | Whether to create SELECT latency alarm | `bool` | `true` |
| select_latency_threshold_seconds | SELECT latency threshold in seconds | `number` | `0.5` |
| select_latency_evaluation_periods | Number of evaluation periods for SELECT latency alarm | `number` | `10` |
| select_latency_period | Evaluation period in seconds for SELECT latency alarm | `number` | `60` |

### Per-instance Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_instance_freeable_memory_alarm | Create per-instance FreeableMemory alarms | `bool` | `true` |
| freeable_memory_threshold_bytes | Freeable memory threshold in bytes | `number` | `1073741824` |
| freeable_memory_evaluation_periods | Evaluation periods for freeable memory alarm | `number` | `5` |
| freeable_memory_period | Evaluation period in seconds for freeable memory alarm | `number` | `60` |
| create_instance_connections_alarm | Create per-instance DatabaseConnections alarms | `bool` | `true` |
| database_connections_threshold | Database connections threshold | `number` | `100` |
| database_connections_evaluation_periods | Evaluation periods for database connections alarm | `number` | `5` |
| database_connections_period | Evaluation period in seconds for database connections alarm | `number` | `60` |

### Per-instance Disk Queue Depth Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_instance_disk_queue_depth_alarm | Create per-instance DiskQueueDepth alarms | `bool` | `true` |
| disk_queue_depth_threshold | Disk queue depth threshold per instance | `number` | `64` |
| disk_queue_depth_evaluation_periods | Evaluation periods for disk queue depth alarm | `number` | `5` |
| disk_queue_depth_period | Evaluation period in seconds for disk queue depth metric | `number` | `60` |

### Per-instance Connection Count Anomaly Detection Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_instance_connection_count_anomalous_alarm | Create per-instance anomalous connection count alarms | `bool` | `true` |
| connection_count_anomalous_evaluation_periods | Evaluation periods for anomalous connection count alarm | `number` | `3` |
| connection_count_anomalous_period | Period (seconds) for anomalous connection count metric | `number` | `600` |
| connection_count_anomalous_band_width | Band width for anomaly detection band | `number` | `2` |

### Maximum Used Transaction IDs Warning Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_instance_maximum_used_transaction_ids_alarm | Enable MaximumUsedTransactionIDs alarm | `bool` | `true` |
| maximum_used_transaction_ids_evaluation_periods | Evaluation periods for MaximumUsedTransactionIDs alarm | `number` | `5` |
| maximum_used_transaction_ids_period | Period (seconds) for MaximumUsedTransactionIDs metric | `number` | `60` |
| maximum_used_transaction_ids_threshold | Threshold for MaximumUsedTransactionIDs | `number` | `1000000000` |

### Latency Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_read_latency_alarm | Whether to create read latency alarm | `bool` | `false` |
| read_latency_threshold | Read latency threshold in seconds | `number` | `1.0` |
| create_write_latency_alarm | Whether to create write latency alarm | `bool` | `false` |
| write_latency_threshold | Write latency threshold in seconds | `number` | `1.0` |

### Replica Lag Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_replica_lag_alarm | Whether to create replica lag alarm | `bool` | `false` |
| replica_lag_threshold | Replica lag threshold in seconds | `number` | `300` |

### Common Alarm Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| alarm_actions | List of ARNs to notify when alarm state is ALARM | `list(string)` | `[]` |
| ok_actions | List of ARNs to notify when alarm state is OK | `list(string)` | `[]` |
| insufficient_data_actions | List of ARNs to notify when alarm state is INSUFFICIENT_DATA | `list(string)` | `[]` |
| sns_topic_arn | Fallback SNS topic used for both alarm and OK actions if specific actions are not provided | `string` | `null` |
| tags | A mapping of tags to assign to the CloudWatch alarms | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| cluster_cpu_alarm_arn | ARN of the cluster CPU utilization alarm |
| cluster_cpu_alarm_name | Name of the cluster CPU utilization alarm |
| cluster_storage_left_alarm_arn | ARN of the cluster storage left alarm |
| cluster_storage_left_alarm_name | Name of the cluster storage left alarm |
| cluster_dml_latency_alarm_arn | ARN of the cluster DML latency alarm |
| cluster_dml_latency_alarm_name | Name of the cluster DML latency alarm |
| cluster_select_latency_alarm_arn | ARN of the cluster SELECT latency alarm |
| cluster_select_latency_alarm_name | Name of the cluster SELECT latency alarm |
| instance_freeable_memory_alarm_arns | Map of instance identifier to FreeableMemory alarm ARN |
| instance_database_connections_alarm_arns | Map of instance identifier to DatabaseConnections alarm ARN |
| all_alarm_arns | List of ARNs for all created alarms |

## Examples

### Production Aurora PostgreSQL with Comprehensive Monitoring

```hcl
module "production_aurora_pg_alarms" {
  source = "./modules/rds-alarms"

  cluster_identifier   = "aurora-pg-prod"
  instance_identifiers = ["aurora-pg-prod-writer", "aurora-pg-prod-reader-1"]

  # Aggressive CPU monitoring
  cpu_utilization_threshold = 60
  cpu_evaluation_periods    = 1

  # Storage left with 15 GB threshold
  storage_left_threshold_bytes = 16106127360

  # Cluster latency
  dml_latency_threshold_seconds    = 0.5
  select_latency_threshold_seconds = 0.3
  
  # Critical notifications
  alarm_actions = [
    "arn:aws:sns:us-east-1:123456789012:critical-alerts",
    "arn:aws:lambda:us-east-1:123456789012:function:page-dba"
  ]
  
  tags = {
    Environment = "production"
    Service     = "aurora-postgresql"
    Criticality = "high"
  }
}
```

### Development Aurora PostgreSQL with Basic Monitoring

```hcl
module "dev_aurora_pg_alarms" {
  source = "./modules/rds-alarms"

  cluster_identifier   = "aurora-pg-dev"
  instance_identifiers = ["aurora-pg-dev-writer"]

  # Only basic monitoring for dev
  cpu_utilization_threshold   = 90
  storage_left_threshold_bytes = 5368709120 # 5 GB
  
  # Simple notification
  alarm_actions = ["arn:aws:sns:us-east-1:123456789012:dev-alerts"]
  
  tags = {
    Environment = "development"
    Service     = "aurora-postgresql"
  }
}
```

## Best Practices

1. **Threshold Tuning**: Start with conservative thresholds and adjust based on your application's performance characteristics
2. **Evaluation Periods**: Use at least a couple of evaluation periods to avoid false positives from temporary spikes
3. **Action Integration**: Integrate with your existing notification systems (SNS, Slack, PagerDuty, etc.)
4. **Tagging**: Use consistent tagging for cost allocation and resource management
5. **Monitoring Coverage**: Enable IOPS and latency monitoring for performance-critical databases
6. **Multi-AZ**: Enable replica lag monitoring for Multi-AZ deployments

## Troubleshooting

### Common Issues

1. **Alarms not triggering**: Check that the RDS instance ID matches exactly
2. **High false positive rate**: Increase evaluation periods or adjust thresholds
3. **Missing metrics**: Some metrics may not be available for all RDS instance types
4. **Permission errors**: Ensure the Terraform execution role has CloudWatch and RDS permissions

### Required IAM Permissions

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "cloudwatch:PutMetricAlarm",
        "cloudwatch:DeleteAlarms",
        "cloudwatch:DescribeAlarms",
        "rds:DescribeDBInstances"
      ],
      "Resource": "*"
    }
  ]
}
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

<a href="https://opensource.org/licenses/Apache-2.0"><img src="https://img.shields.io/badge/License-Apache%202.0-blue.svg?style=for-the-badge" alt="License"></a>

<details>
<summary>Preamble to the Apache License, Version 2.0</summary>
<br/>
<br/>

Complete license is available in the [`LICENSE`](LICENSE) file.

```text
Licensed to the Apache Software Foundation (ASF) under one
or more contributor license agreements.  See the NOTICE file
distributed with this work for additional information
regarding copyright ownership.  The ASF licenses this file
to you under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License.  You may obtain a copy of the License at

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied.  See the License for the
specific language governing permissions and limitations
under the License.
```
</details>
