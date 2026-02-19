terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Repository  = "github.com/devaloi/tf-starter"
      CostCenter  = var.cost_center
    }
  }
}

# ------------------------------------------------------------------------------
# VPC
# ------------------------------------------------------------------------------

module "vpc" {
  source = "../../modules/vpc"

  cidr_block = var.vpc_cidr
  az_count   = var.az_count
  enable_nat = var.enable_nat
  single_nat = var.single_nat

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# IAM — ECS Task Roles
# ------------------------------------------------------------------------------

module "ecs_task_role" {
  source = "../../modules/iam"

  role_name        = "${var.project_name}-${var.environment}-ecs-task"
  trusted_services = ["ecs-tasks.amazonaws.com"]

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# ECS Fargate
# ------------------------------------------------------------------------------

module "ecs" {
  source = "../../modules/ecs"

  cluster_name       = "${var.project_name}-${var.environment}"
  service_name       = "${var.project_name}-${var.environment}-app"
  container_image    = var.container_image
  container_port     = var.container_port
  cpu                = var.ecs_cpu
  memory             = var.ecs_memory
  desired_count      = var.ecs_desired_count
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  health_check_path  = var.health_check_path
  enable_autoscaling = var.enable_autoscaling

  environment = {
    DB_HOST     = module.rds.endpoint
    DB_NAME     = var.db_name
    BUCKET_NAME = module.s3.bucket_id
  }

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# RDS PostgreSQL
# ------------------------------------------------------------------------------

module "rds" {
  source = "../../modules/rds"

  identifier                 = "${var.project_name}-${var.environment}"
  engine_version             = var.db_engine_version
  instance_class             = var.db_instance_class
  allocated_storage          = var.db_allocated_storage
  db_name                    = var.db_name
  master_username            = var.db_master_username
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.ecs.task_security_group_id]
  multi_az                   = var.db_multi_az
  backup_retention_days      = var.db_backup_retention_days

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# ------------------------------------------------------------------------------
# S3
# ------------------------------------------------------------------------------

module "s3" {
  source = "../../modules/s3"

  bucket_name    = "${var.project_name}-${var.environment}-assets"
  versioning     = var.s3_versioning
  encryption     = true
  lifecycle_days = var.s3_lifecycle_days
  force_destroy  = var.s3_force_destroy

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
