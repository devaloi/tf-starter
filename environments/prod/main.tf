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

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "az_count" {
  description = "Number of availability zones"
  type        = number
}

variable "enable_nat" {
  description = "Enable NAT gateway"
  type        = bool
}

variable "single_nat" {
  description = "Use single NAT gateway"
  type        = bool
}

variable "container_image" {
  description = "Docker image URI"
  type        = string
}

variable "container_port" {
  description = "Container port"
  type        = number
}

variable "ecs_cpu" {
  description = "ECS task CPU"
  type        = number
}

variable "ecs_memory" {
  description = "ECS task memory"
  type        = number
}

variable "ecs_desired_count" {
  description = "Number of ECS tasks"
  type        = number
}

variable "health_check_path" {
  description = "ALB health check path"
  type        = string
}

variable "enable_autoscaling" {
  description = "Enable ECS auto-scaling"
  type        = bool
}

variable "db_engine_version" {
  description = "PostgreSQL engine version"
  type        = string
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "db_allocated_storage" {
  description = "RDS storage in GB"
  type        = number
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_master_username" {
  description = "Database master username"
  type        = string
}

variable "db_multi_az" {
  description = "Enable Multi-AZ"
  type        = bool
}

variable "db_backup_retention_days" {
  description = "Backup retention days"
  type        = number
}

variable "s3_versioning" {
  description = "Enable S3 versioning"
  type        = bool
}

variable "s3_lifecycle_days" {
  description = "S3 lifecycle transition days"
  type        = number
}

variable "s3_force_destroy" {
  description = "Allow S3 force destroy"
  type        = bool
}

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
