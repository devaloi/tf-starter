aws_region     = "us-east-1"
project_name   = "tf-starter"
environment    = "prod"
cost_center    = "engineering"

# VPC — full HA, NAT per AZ
vpc_cidr   = "10.2.0.0/16"
az_count   = 3
enable_nat = true
single_nat = false

# ECS — production resources with auto-scaling
container_image    = "nginx:latest"
container_port     = 8080
ecs_cpu            = 1024
ecs_memory         = 2048
ecs_desired_count  = 3
health_check_path  = "/health"
enable_autoscaling = true

# RDS — large, Multi-AZ, long backups
db_engine_version        = "16.1"
db_instance_class        = "db.r6g.large"
db_allocated_storage     = 100
db_name                  = "appdb"
db_master_username       = "dbadmin"
db_multi_az              = true
db_backup_retention_days = 30

# S3 — strict, no force destroy
s3_versioning     = true
s3_lifecycle_days = 90
s3_force_destroy  = false
