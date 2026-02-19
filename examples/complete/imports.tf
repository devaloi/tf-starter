# ------------------------------------------------------------------------------
# Moved Block Example
# Shows how to rename a module without destroying and recreating resources.
# Uncomment when refactoring module names.
# ------------------------------------------------------------------------------

# moved {
#   from = module.s3
#   to   = module.assets_bucket
# }

# moved {
#   from = module.ecs
#   to   = module.app_service
# }

# ------------------------------------------------------------------------------
# Import Block Example
# Shows how to adopt an existing S3 bucket into Terraform management.
# Replace the id with your actual bucket name.
# ------------------------------------------------------------------------------

# import {
#   to = module.s3.aws_s3_bucket.this
#   id = "my-existing-bucket-name"
# }

# import {
#   to = module.vpc.aws_vpc.this
#   id = "vpc-0123456789abcdef0"
# }
