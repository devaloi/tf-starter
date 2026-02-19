aws_region     = "us-east-1"
project_name   = "tf-starter"
environment    = "dev"
cost_center    = "engineering"

# VPC — small, single NAT
vpc_cidr   = "10.0.0.0/16"
az_count   = 2
enable_nat = true
single_nat = true

# ECS — minimal resources
container_image    = "nginx:latest"
container_port     = 8080
ecs_cpu            = 256
ecs_memory         = 512
ecs_desired_count  = 1
health_check_path  = "/health"
enable_autoscaling = false

# RDS — small, no HA
db_engine_version        = "16.1"
db_instance_class        = "db.t3.micro"
db_allocated_storage     = 20
db_name                  = "appdb"
db_master_username       = "dbadmin"
db_multi_az              = false
db_backup_retention_days = 3

# S3 — force destroy for easy cleanup
s3_versioning     = true
s3_lifecycle_days = 30
s3_force_destroy  = true
