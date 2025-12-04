# ElastiCache Redis Module

This module creates an AWS ElastiCache Redis cluster with support for replication, automatic failover, and encryption.

## Features

- Redis 7.x engine with latest features
- Configurable node type and replica count
- Automatic failover for high availability
- Encryption at rest and in transit
- Custom parameter group for Redis optimization
- Automatic backups with configurable retention
- Multi-AZ deployment support
- AUTH token support for enhanced security

## Usage

### Basic Usage (Development)

```hcl
module "cache" {
  source = "./modules/cache"

  environment        = "dev"
  node_type          = "cache.t3.micro"
  num_cache_nodes    = 1
  subnet_ids         = module.networking.private_subnet_ids
  security_group_ids = [module.security.cache_security_group_id]

  # Disable high availability features for cost savings
  automatic_failover_enabled = false
  multi_az_enabled          = false
  snapshot_retention_limit  = 0

  tags = {
    Project   = "winno8"
    ManagedBy = "terraform"
  }
}
```

### Production Usage

```hcl
module "cache" {
  source = "./modules/cache"

  environment        = "prod"
  node_type          = "cache.t3.small"
  num_cache_nodes    = 2  # 1 primary + 1 replica
  subnet_ids         = module.networking.private_subnet_ids
  security_group_ids = [module.security.cache_security_group_id]

  # Enable high availability features
  automatic_failover_enabled = true
  multi_az_enabled          = true
  snapshot_retention_limit  = 7

  # Enable AUTH token for security
  auth_token_enabled = true
  auth_token         = data.aws_secretsmanager_secret_version.redis_token.secret_string

  tags = {
    Project   = "winno8"
    ManagedBy = "terraform"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.6.0 |
| aws | ~> 6.0 |

## Providers

| Name | Version |
|------|---------|
| aws | ~> 6.0 |

## Resources

| Name | Type |
|------|------|
| aws_elasticache_subnet_group.redis | resource |
| aws_elasticache_parameter_group.redis | resource |
| aws_elasticache_replication_group.redis | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev, staging, prod) | `string` | n/a | yes |
| node_type | ElastiCache node type | `string` | `"cache.t3.micro"` | no |
| num_cache_nodes | Number of cache nodes (replicas + 1 for primary) | `number` | `1` | no |
| subnet_ids | List of subnet IDs for ElastiCache subnet group | `list(string)` | n/a | yes |
| security_group_ids | List of security group IDs | `list(string)` | n/a | yes |
| engine_version | Redis engine version | `string` | `"7.1"` | no |
| port | Port number for Redis | `number` | `6379` | no |
| parameter_group_family | Redis parameter group family | `string` | `"redis7"` | no |
| automatic_failover_enabled | Enable automatic failover for multi-node clusters | `bool` | `false` | no |
| multi_az_enabled | Enable Multi-AZ deployment | `bool` | `false` | no |
| at_rest_encryption_enabled | Enable encryption at rest | `bool` | `true` | no |
| transit_encryption_enabled | Enable encryption in transit (TLS) | `bool` | `true` | no |
| auth_token_enabled | Enable Redis AUTH token | `bool` | `false` | no |
| auth_token | Redis AUTH token (required if auth_token_enabled is true) | `string` | `""` | no |
| snapshot_retention_limit | Number of days to retain automatic snapshots | `number` | `5` | no |
| snapshot_window | Daily time range for automatic snapshots (UTC) | `string` | `"03:00-05:00"` | no |
| maintenance_window | Weekly time range for maintenance (UTC) | `string` | `"sun:05:00-sun:07:00"` | no |
| notification_topic_arn | ARN of SNS topic for ElastiCache notifications | `string` | `""` | no |
| apply_immediately | Apply changes immediately instead of during maintenance window | `bool` | `false` | no |
| tags | Common tags to apply to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| redis_endpoint | Redis primary endpoint address |
| redis_port | Redis port number |
| redis_configuration_endpoint | Redis configuration endpoint (for cluster mode) |
| redis_reader_endpoint | Redis reader endpoint address (for read replicas) |
| replication_group_id | ElastiCache replication group ID |
| replication_group_arn | ElastiCache replication group ARN |
| subnet_group_name | ElastiCache subnet group name |
| parameter_group_name | ElastiCache parameter group name |
| member_clusters | List of member cluster IDs |

## Parameter Group Configuration

The module creates a custom parameter group with the following optimizations:

- **maxmemory-policy**: `allkeys-lru` - Evicts least recently used keys when memory limit is reached
- **timeout**: `300` - Closes idle client connections after 5 minutes
- **notify-keyspace-events**: `Ex` - Enables notifications for expired keys

## Security Considerations

1. **Encryption**: Both at-rest and in-transit encryption are enabled by default
2. **Network Isolation**: Deploy in private subnets only
3. **Security Groups**: Restrict access to backend application security group only
4. **AUTH Token**: Enable for production environments with transit encryption
5. **Subnet Group**: Use private subnets across multiple AZs

## High Availability

For production environments:
- Set `num_cache_nodes` to 2 or more (1 primary + replicas)
- Enable `automatic_failover_enabled` for automatic failover
- Enable `multi_az_enabled` to distribute nodes across availability zones
- Configure appropriate backup retention

## Backup and Recovery

- Automatic daily snapshots during the configured snapshot window
- Configurable retention period (0-35 days)
- Snapshots stored in S3 (managed by AWS)
- Manual snapshots can be created via AWS Console or CLI

## Monitoring

Monitor these key metrics in CloudWatch:
- **CPUUtilization**: Should stay below 80%
- **DatabaseMemoryUsagePercentage**: Monitor memory pressure
- **Evictions**: High evictions indicate insufficient memory
- **CurrConnections**: Monitor connection count
- **NetworkBytesIn/Out**: Monitor network throughput
- **ReplicationLag**: Monitor replication delay (multi-node)

## Cost Optimization

Development:
- Use `cache.t3.micro` node type
- Set `num_cache_nodes` to 1
- Disable automatic failover and Multi-AZ
- Set `snapshot_retention_limit` to 0

Production:
- Use appropriate node type based on workload
- Enable automatic failover and Multi-AZ for reliability
- Configure reasonable snapshot retention
- Consider Reserved Nodes for long-term cost savings

## Connection String

Connect to Redis using the primary endpoint:

```bash
# Without AUTH token
redis-cli -h <redis_endpoint> -p <redis_port>

# With AUTH token and TLS
redis-cli -h <redis_endpoint> -p <redis_port> --tls --cacert /path/to/ca-cert.pem -a <auth_token>
```

From Node.js application:

```javascript
const redis = require('redis');

const client = redis.createClient({
  socket: {
    host: process.env.REDIS_ENDPOINT,
    port: process.env.REDIS_PORT,
    tls: true
  },
  password: process.env.REDIS_AUTH_TOKEN  // If AUTH enabled
});

await client.connect();
```

## Troubleshooting

### Connection Issues
- Verify security group allows traffic from backend on port 6379
- Ensure backend instances are in the same VPC
- Check subnet group includes correct private subnets

### Performance Issues
- Monitor CPU and memory metrics
- Check for high eviction rates (increase node size if needed)
- Review application connection pooling
- Consider adding read replicas for read-heavy workloads

### Failover Issues
- Ensure `num_cache_nodes` is at least 2
- Verify `automatic_failover_enabled` is true
- Check Multi-AZ is enabled for cross-AZ failover

## Examples

See the `examples/` directory for complete usage examples.

## License

This module is part of the Winno8 infrastructure project.
