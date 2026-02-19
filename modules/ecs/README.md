# ECS Fargate Module

Creates an ECS Fargate cluster with service, task definition, ALB, security groups, and optional auto-scaling.

## Usage

```hcl
module "ecs" {
  source = "../../modules/ecs"

  cluster_name       = "my-cluster"
  service_name       = "my-service"
  container_image    = "nginx:latest"
  container_port     = 8080
  cpu                = 256
  memory             = 512
  desired_count      = 2
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  health_check_path  = "/health"
  enable_autoscaling = false

  environment = {
    APP_ENV = "production"
  }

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
| `cluster_name` | `string` | — | ECS cluster name |
| `service_name` | `string` | — | Service name |
| `container_image` | `string` | — | Docker image URI |
| `container_port` | `number` | `8080` | Container port |
| `cpu` | `number` | `256` | Task CPU (Fargate units) |
| `memory` | `number` | `512` | Task memory (MB) |
| `desired_count` | `number` | `2` | Number of tasks |
| `vpc_id` | `string` | — | VPC ID for ALB |
| `public_subnet_ids` | `list(string)` | — | Subnets for ALB |
| `private_subnet_ids` | `list(string)` | — | Subnets for tasks |
| `health_check_path` | `string` | `"/health"` | ALB health check path |
| `environment` | `map(string)` | `{}` | Container environment variables |
| `enable_autoscaling` | `bool` | `false` | Enable ECS service auto-scaling |
| `autoscaling_min` | `number` | `1` | Minimum tasks for auto-scaling |
| `autoscaling_max` | `number` | `4` | Maximum tasks for auto-scaling |
| `tags` | `map(string)` | `{}` | Additional tags |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `cluster_id` | `string` | ECS cluster ID |
| `service_name` | `string` | ECS service name |
| `alb_dns_name` | `string` | ALB DNS name |
| `alb_zone_id` | `string` | ALB hosted zone ID (for Route53) |
| `target_group_arn` | `string` | ALB target group ARN |
| `task_security_group_id` | `string` | Task security group ID |

## Dependencies

- **VPC module** — requires `vpc_id`, `public_subnet_ids`, `private_subnet_ids`

## Notes

- Container Insights is enabled on the ECS cluster.
- Deployment circuit breaker with rollback is enabled.
- ALB listens on port 80 (HTTP). Add HTTPS listener with ACM certificate for production.
- Tasks run in private subnets; ALB is in public subnets.
- IAM roles (execution + task) are created in `iam.tf` within this module.
