# IAM Module

Creates an IAM role with configurable trust policy, managed policy attachments, optional inline policy, and optional instance profile.

## Usage

```hcl
module "ecs_task_role" {
  source = "../../modules/iam"

  role_name        = "my-ecs-task-role"
  trusted_services = ["ecs-tasks.amazonaws.com"]
  policy_arns      = ["arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"]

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
| `role_name` | `string` | — | IAM role name (alphanumeric + hyphens, max 64 chars) |
| `trusted_services` | `list(string)` | — | Services that can assume role |
| `policy_arns` | `list(string)` | `[]` | Managed policy ARNs to attach |
| `inline_policy` | `string` | `""` | Inline policy JSON (optional) |
| `create_instance_profile` | `bool` | `false` | Create instance profile |
| `tags` | `map(string)` | `{}` | Additional tags |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `role_arn` | `string` | IAM role ARN |
| `role_name` | `string` | IAM role name |
| `instance_profile_arn` | `string` | Instance profile ARN (empty if not created) |

## Dependencies

None — this module is standalone.

## Notes

- Supports multiple trusted services (ECS, Lambda, EC2, etc.).
- Managed policies are attached by ARN — supports any number.
- Inline policy is optional; pass a JSON string when needed.
- Instance profile is only created when `create_instance_profile = true`.
- `policies.tf` contains reusable policy document data sources for common patterns (S3, RDS, CloudWatch).
