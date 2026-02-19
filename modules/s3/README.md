# S3 Module

Creates an S3 bucket with versioning, encryption, public access block, lifecycle rules, and SSL-only bucket policy.

## Usage

```hcl
module "s3" {
  source = "../../modules/s3"

  bucket_name    = "my-app-assets"
  versioning     = true
  encryption     = true
  lifecycle_days = 90
  force_destroy  = false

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
| `bucket_name` | `string` | — | Globally unique bucket name (3-63 chars, lowercase) |
| `versioning` | `bool` | `true` | Enable versioning |
| `encryption` | `bool` | `true` | Enable SSE-S3 encryption |
| `lifecycle_days` | `number` | `90` | Days before transition to IA (0 = disable) |
| `cors_origins` | `list(string)` | `[]` | Allowed CORS origins |
| `force_destroy` | `bool` | `false` | Allow destroy with objects (for dev) |
| `tags` | `map(string)` | `{}` | Additional tags |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `bucket_id` | `string` | Bucket name |
| `bucket_arn` | `string` | Bucket ARN |
| `bucket_domain_name` | `string` | Bucket domain name |
| `bucket_regional_domain` | `string` | Regional domain (for CloudFront) |

## Dependencies

None — this module is standalone.

## Notes

- All four public access block settings are enabled by default.
- Bucket policy denies all non-SSL (HTTP) access.
- Lifecycle rule transitions objects to Standard-IA and expires noncurrent versions.
- Set `force_destroy = true` in dev environments for easy cleanup.
- Bucket name validation ensures AWS naming rules compliance.
