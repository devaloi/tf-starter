# RDS PostgreSQL Module

Creates an RDS PostgreSQL instance with encryption, parameter group, subnet group, and security group.

## Usage

```hcl
module "rds" {
  source = "../../modules/rds"

  identifier                 = "my-database"
  engine_version             = "16.1"
  instance_class             = "db.t3.micro"
  allocated_storage          = 20
  db_name                    = "appdb"
  master_username            = "dbadmin"
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.ecs.task_security_group_id]
  multi_az                   = false
  backup_retention_days      = 7

  tags = {
    Project     = "my-project"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `identifier` | `string` | — | DB instance identifier |
| `engine_version` | `string` | `"16.1"` | PostgreSQL version |
| `instance_class` | `string` | `"db.t3.micro"` | Instance type (must start with `db.`) |
| `allocated_storage` | `number` | `20` | Storage in GB (20-1000) |
| `db_name` | `string` | — | Database name |
| `master_username` | `string` | `"dbadmin"` | Master username |
| `vpc_id` | `string` | — | VPC ID |
| `subnet_ids` | `list(string)` | — | Private subnet IDs |
| `allowed_security_group_ids` | `list(string)` | — | SGs allowed to connect |
| `multi_az` | `bool` | `false` | Multi-AZ deployment |
| `backup_retention_days` | `number` | `7` | Backup retention period |
| `tags` | `map(string)` | `{}` | Additional tags |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `endpoint` | `string` | RDS endpoint (host:port) |
| `port` | `number` | Database port |
| `db_name` | `string` | Database name |
| `security_group_id` | `string` | RDS security group ID |
| `instance_id` | `string` | RDS instance identifier |

## Dependencies

- **VPC module** — requires `vpc_id`, private `subnet_ids`
- **ECS module** (optional) — `task_security_group_id` for `allowed_security_group_ids`

## Notes

- Password is auto-generated using `random_password` with `lifecycle { ignore_changes }`.
- Encryption at rest is always enabled (`storage_encrypted = true`).
- Security group allows PostgreSQL port (5432) only from specified security groups.
- `check` block validates the engine version is in a known-supported list.
- Max allocated storage is set to 2x the initial allocation for auto-scaling.
