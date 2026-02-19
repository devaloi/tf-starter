variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
}

variable "service_name" {
  description = "ECS service name"
  type        = string
}

variable "container_image" {
  description = "Docker image URI"
  type        = string
}

variable "container_port" {
  description = "Container port"
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Task CPU in Fargate units"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Task memory in MB"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of tasks"
  type        = number
  default     = 2
}

variable "vpc_id" {
  description = "VPC ID for ALB and security groups"
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnets for ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Subnets for ECS tasks"
  type        = list(string)
}

variable "health_check_path" {
  description = "ALB health check path"
  type        = string
  default     = "/health"
}

variable "environment" {
  description = "Container environment variables"
  type        = map(string)
  default     = {}
}

variable "enable_autoscaling" {
  description = "Enable ECS service auto-scaling"
  type        = bool
  default     = false
}

variable "autoscaling_min" {
  description = "Minimum number of tasks for auto-scaling"
  type        = number
  default     = 1
}

variable "autoscaling_max" {
  description = "Maximum number of tasks for auto-scaling"
  type        = number
  default     = 4
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}
