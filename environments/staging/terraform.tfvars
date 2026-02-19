aws_region     = "us-east-1"
project_name   = "tf-starter"
environment    = "staging"
cost_center    = "engineering"

# VPC — medium, single NAT
vpc_cidr   = "10.1.0.0/16"
az_count   = 2
enable_nat = true
single_nat = true

# ECS — medium resources
container_image    = "nginx:latest"
container_port     = 8080
ecs_cpu            = 512
ecs_memory         = 1024
ecs_desired_count  = 2
health_check_path  = "/health"
enable_autoscaling = false

# RDS — medium, no Multi-AZ
db_engine_version        = "16.1"
db_instance_class        = "db.t3.small"
db_allocated_storage     = 50
db_name                  = "appdb"
db_master_username       = "dbadmin"
db_multi_az              = false
db_backup_retention_days = 7

# S3 — standard settings
s3_versioning     = true
s3_lifecycle_days = 60
s3_force_destroy  = false
