# D03: tf-starter — Reusable Terraform Modules for AWS

**Catalog ID:** D03 | **Size:** M | **Language:** Terraform / HCL
**Repo name:** `tf-starter`
**One-liner:** Reusable, tested Terraform modules for AWS infrastructure — VPC, ECS Fargate, RDS PostgreSQL, S3, and IAM — composed into a full production stack with Terratest integration tests and multi-environment examples.

---

## Why This Stands Out

- **Modular architecture** — each AWS resource is a self-contained, reusable module with its own variables, outputs, and README
- **Full stack composition** — root module wires VPC → ECS → RDS → S3 → IAM into a complete, deployable architecture
- **Terratest integration tests** — real Go tests that plan/apply/destroy infrastructure in an AWS sandbox
- **Variable validation** — every variable has a `description`, sensible `default`, and `validation` block where applicable
- **Multi-environment tfvars** — dev, staging, prod examples showing how to scale the same modules across environments
- **Policy compliance** — tflint rules + Checkov scans for security best practices out of the box
- **Cost-aware tagging** — every resource tagged with `Environment`, `Project`, `ManagedBy`, `CostCenter` for billing visibility
- **Terraform 1.9+ features** — `moved` blocks for refactoring, `import` blocks for adoption, `check` blocks for assertions
- **Remote state** — S3 backend example with DynamoDB locking, ready for team use
- **Clear documentation** — ASCII architecture diagram, per-module README, input/output reference tables

---

## Architecture

```
tf-starter/
├── modules/
│   ├── vpc/
│   │   ├── main.tf                 # VPC, subnets (public/private), NAT gateway, IGW
│   │   ├── variables.tf            # CIDR, AZ count, enable_nat, tags
│   │   ├── outputs.tf              # vpc_id, public_subnet_ids, private_subnet_ids
│   │   ├── versions.tf             # Required providers + Terraform version
│   │   └── README.md
│   ├── ecs/
│   │   ├── main.tf                 # ECS cluster, Fargate service, task definition, ALB
│   │   ├── iam.tf                  # Task execution role, task role
│   │   ├── alb.tf                  # Application Load Balancer, target group, listener
│   │   ├── variables.tf            # Image, CPU, memory, desired_count, health_check
│   │   ├── outputs.tf              # cluster_id, service_name, alb_dns, target_group_arn
│   │   ├── versions.tf
│   │   └── README.md
│   ├── rds/
│   │   ├── main.tf                 # RDS PostgreSQL instance, subnet group, parameter group
│   │   ├── security.tf             # Security group (allow from app SG only)
│   │   ├── variables.tf            # Engine version, instance class, storage, credentials
│   │   ├── outputs.tf              # endpoint, port, db_name, security_group_id
│   │   ├── versions.tf
│   │   └── README.md
│   ├── s3/
│   │   ├── main.tf                 # S3 bucket, versioning, encryption, lifecycle rules
│   │   ├── policy.tf               # Bucket policy (optional CloudFront OAC, public access block)
│   │   ├── variables.tf            # Bucket name, versioning, lifecycle_days, cors_origins
│   │   ├── outputs.tf              # bucket_id, bucket_arn, bucket_domain_name
│   │   ├── versions.tf
│   │   └── README.md
│   └── iam/
│       ├── main.tf                 # IAM roles, policies, instance profiles
│       ├── policies.tf             # Policy documents (ECS, S3 access, RDS connect)
│       ├── variables.tf            # Role name prefix, policy_arns, trusted_services
│       ├── outputs.tf              # role_arn, role_name, instance_profile_arn
│       ├── versions.tf
│       └── README.md
├── environments/
│   ├── dev/
│   │   ├── main.tf                 # Root module invocation for dev
│   │   ├── terraform.tfvars        # Dev-specific values (small instances, single NAT)
│   │   ├── backend.tf              # S3 backend with dev state path
│   │   └── outputs.tf
│   ├── staging/
│   │   ├── main.tf
│   │   ├── terraform.tfvars        # Staging values (medium instances, multi-AZ)
│   │   ├── backend.tf
│   │   └── outputs.tf
│   └── prod/
│       ├── main.tf
│       ├── terraform.tfvars        # Prod values (large instances, multi-AZ, encryption)
│       ├── backend.tf
│       └── outputs.tf
├── examples/
│   └── complete/
│       ├── main.tf                 # Full stack example composing all modules
│       ├── variables.tf
│       ├── outputs.tf
│       └── terraform.tfvars
├── tests/
│   ├── vpc_test.go                 # Terratest: plan + validate VPC module
│   ├── ecs_test.go                 # Terratest: plan + validate ECS module
│   ├── rds_test.go                 # Terratest: plan + validate RDS module
│   ├── s3_test.go                  # Terratest: plan + validate S3 module
│   ├── integration_test.go         # Terratest: full stack plan (all modules composed)
│   ├── go.mod
│   └── go.sum
├── scripts/
│   ├── setup-backend.sh            # Create S3 bucket + DynamoDB table for state
│   └── cleanup.sh                  # Destroy all resources in an environment
├── .tflint.hcl                     # tflint rules configuration
├── .checkov.yml                    # Checkov policy config
├── Makefile                        # init, plan, apply, destroy, test, lint, fmt, docs
├── .gitignore                      # .terraform/, *.tfstate*, .terraform.lock.hcl
├── LICENSE
└── README.md
```

---

## Module Interface Reference

### modules/vpc

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `cidr_block` | `string` | `"10.0.0.0/16"` | VPC CIDR block |
| `az_count` | `number` | `2` | Number of availability zones |
| `enable_nat` | `bool` | `true` | Create NAT gateway for private subnets |
| `single_nat` | `bool` | `true` | Single NAT (cost savings) vs one per AZ |
| `tags` | `map(string)` | `{}` | Additional tags for all resources |

| Output | Type | Description |
|--------|------|-------------|
| `vpc_id` | `string` | VPC identifier |
| `public_subnet_ids` | `list(string)` | Public subnet IDs |
| `private_subnet_ids` | `list(string)` | Private subnet IDs |
| `nat_gateway_ips` | `list(string)` | NAT gateway public IPs |
| `vpc_cidr` | `string` | VPC CIDR block |

### modules/ecs

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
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
| `tags` | `map(string)` | `{}` | Additional tags |

| Output | Type | Description |
|--------|------|-------------|
| `cluster_id` | `string` | ECS cluster ID |
| `service_name` | `string` | ECS service name |
| `alb_dns_name` | `string` | ALB DNS name |
| `alb_zone_id` | `string` | ALB hosted zone ID (for Route53) |
| `target_group_arn` | `string` | ALB target group ARN |
| `task_security_group_id` | `string` | Task security group ID |

### modules/rds

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `identifier` | `string` | — | DB instance identifier |
| `engine_version` | `string` | `"16.1"` | PostgreSQL version |
| `instance_class` | `string` | `"db.t3.micro"` | Instance type |
| `allocated_storage` | `number` | `20` | Storage in GB |
| `db_name` | `string` | — | Database name |
| `master_username` | `string` | `"dbadmin"` | Master username |
| `vpc_id` | `string` | — | VPC ID |
| `subnet_ids` | `list(string)` | — | Private subnet IDs |
| `allowed_security_group_ids` | `list(string)` | — | SGs allowed to connect |
| `multi_az` | `bool` | `false` | Multi-AZ deployment |
| `backup_retention_days` | `number` | `7` | Backup retention period |
| `tags` | `map(string)` | `{}` | Additional tags |

| Output | Type | Description |
|--------|------|-------------|
| `endpoint` | `string` | RDS endpoint (host:port) |
| `port` | `number` | Database port |
| `db_name` | `string` | Database name |
| `security_group_id` | `string` | RDS security group ID |
| `instance_id` | `string` | RDS instance identifier |

### modules/s3

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `bucket_name` | `string` | — | Globally unique bucket name |
| `versioning` | `bool` | `true` | Enable versioning |
| `encryption` | `bool` | `true` | Enable SSE-S3 encryption |
| `lifecycle_days` | `number` | `90` | Days before transition to IA (0 = disable) |
| `cors_origins` | `list(string)` | `[]` | Allowed CORS origins |
| `force_destroy` | `bool` | `false` | Allow destroy with objects (for dev) |
| `tags` | `map(string)` | `{}` | Additional tags |

| Output | Type | Description |
|--------|------|-------------|
| `bucket_id` | `string` | Bucket name |
| `bucket_arn` | `string` | Bucket ARN |
| `bucket_domain_name` | `string` | Bucket domain name |
| `bucket_regional_domain` | `string` | Regional domain (for CloudFront) |

### modules/iam

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `role_name` | `string` | — | IAM role name |
| `trusted_services` | `list(string)` | — | Services that can assume role |
| `policy_arns` | `list(string)` | `[]` | Managed policy ARNs to attach |
| `inline_policy` | `string` | `""` | Inline policy JSON (optional) |
| `create_instance_profile` | `bool` | `false` | Create instance profile |
| `tags` | `map(string)` | `{}` | Additional tags |

| Output | Type | Description |
|--------|------|-------------|
| `role_arn` | `string` | IAM role ARN |
| `role_name` | `string` | IAM role name |
| `instance_profile_arn` | `string` | Instance profile ARN (if created) |

---

## Tagging Strategy

All resources are tagged with:

```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Repository  = "github.com/devaloi/tf-starter"
    CostCenter  = var.cost_center
  }
}
```

---

## Remote State Configuration

```hcl
# backend.tf (per environment)
terraform {
  backend "s3" {
    bucket         = "tf-starter-state"
    key            = "dev/terraform.tfstate"   # changes per env
    region         = "us-east-1"
    dynamodb_table = "tf-starter-locks"
    encrypt        = true
  }
}
```

---

## Tech Stack

| Component | Choice |
|-----------|--------|
| IaC | Terraform 1.9+ |
| Provider | AWS (hashicorp/aws ~> 5.0) |
| Testing | Terratest (Go) |
| Linting | tflint (with AWS plugin) |
| Security | Checkov (static analysis) |
| State | S3 + DynamoDB locking |
| Docs | terraform-docs (auto-generated) |

---

## Phased Build Plan

### Phase 1: VPC Module

**1.1 — Project setup**
- Root directory structure, `.gitignore` (`.terraform/`, `*.tfstate*`, `.terraform.lock.hcl`)
- Makefile: `init`, `plan`, `apply`, `destroy`, `fmt`, `validate`, `lint`, `test`, `docs`
- `.tflint.hcl` with AWS plugin rules
- `.checkov.yml` with relevant checks enabled
- `tests/go.mod` with Terratest dependency

**1.2 — VPC module**
- VPC with DNS support and DNS hostnames enabled
- Public subnets: one per AZ, auto-assign public IP, internet gateway route
- Private subnets: one per AZ, NAT gateway route
- Internet Gateway attached to VPC
- NAT Gateway: single (cost-saving) or per-AZ (HA) based on variable
- Route tables: public (→ IGW), private (→ NAT)
- Subnet CIDR calculation: `cidrsubnet()` based on AZ count
- Variable validation: `cidr_block` must be valid CIDR, `az_count` must be 1-4
- All resources tagged with common tags + `Name`

**1.3 — VPC Terratest**
- `tests/vpc_test.go`: plan VPC module with test vars
- Assert: correct number of subnets, VPC CIDR matches input
- Use `terraform.InitAndPlan` (no actual infrastructure created)
- Helper: shared test fixtures in `tests/` directory

### Phase 2: ECS Fargate Module

**2.1 — ECS cluster and service**
- ECS cluster with Container Insights enabled
- Task definition: Fargate, configurable CPU/memory, container image, port mapping
- Service: desired count, deployment circuit breaker, deployment configuration
- CloudWatch log group for container logs
- Auto-scaling target (optional, based on variable)

**2.2 — ALB integration**
- Application Load Balancer in public subnets
- Target group with health check (configurable path, interval)
- HTTP listener (port 80) → target group
- HTTPS listener placeholder (port 443, requires ACM cert variable)
- Security groups: ALB (allow 80/443 from internet), tasks (allow from ALB only)

**2.3 — ECS IAM roles**
- Task execution role: pull image from ECR, write to CloudWatch Logs
- Task role: custom permissions for app (S3 access, RDS connect, etc.)
- Roles defined in `iam.tf` within ECS module (keeps IAM close to consumer)

**2.4 — ECS Terratest**
- `tests/ecs_test.go`: plan ECS module with mock VPC outputs
- Assert: service created, ALB created, security groups configured
- Verify task definition has correct CPU/memory

### Phase 3: RDS & S3 Modules

**3.1 — RDS module**
- DB subnet group from private subnets
- Parameter group with sensible PostgreSQL defaults
- RDS instance: configurable engine version, instance class, storage
- Encryption at rest enabled by default
- Security group: allow PostgreSQL port from specified security groups only
- Variable validation: `instance_class` must start with `db.`, storage between 20-1000
- Password handling: `random_password` resource with `lifecycle { ignore_changes }`
- `check` block: verify engine version is supported

**3.2 — S3 module**
- Bucket with public access block (all four settings blocked by default)
- Versioning: configurable, enabled by default
- Server-side encryption: AES256 by default
- Lifecycle rule: transition to IA after configurable days, expire noncurrent versions
- CORS configuration: optional, from variable
- Bucket policy: deny non-SSL access
- `force_destroy` variable for dev environments (default false)
- Variable validation: `bucket_name` must be 3-63 chars, lowercase alphanumeric + hyphens

**3.3 — RDS + S3 Terratest**
- `tests/rds_test.go`: plan RDS module, assert encryption, security group rules
- `tests/s3_test.go`: plan S3 module, assert versioning, encryption, public access block

### Phase 4: IAM Module & Stack Composition

**4.1 — IAM module**
- IAM role with configurable trust policy (assume role document)
- Support multiple trusted services (ECS, Lambda, EC2, etc.)
- Attach managed policies by ARN
- Optional inline policy (JSON string)
- Optional instance profile
- Variable validation: `role_name` must be alphanumeric + hyphens, max 64 chars

**4.2 — Root module composition**
- `examples/complete/main.tf` wires all modules together:
  - VPC → feeds subnet IDs to ECS and RDS
  - IAM → creates ECS task roles, feeds ARNs to ECS
  - ECS → uses VPC outputs, IAM role ARNs
  - RDS → uses VPC private subnets, ECS task SG for access
  - S3 → standalone, IAM policy grants ECS access
- Cross-module references via outputs (no hardcoding)
- `moved` block example: show how to rename a module without destroying resources
- `import` block example: show how to adopt an existing S3 bucket

**4.3 — Environment configs**
- `environments/dev/`: small instances, single NAT, `force_destroy = true`, shorter backups
- `environments/staging/`: medium instances, multi-AZ off, standard backups
- `environments/prod/`: large instances, multi-AZ on, encryption, long backups, no `force_destroy`
- Each environment has its own `backend.tf` with unique state path

**4.4 — Integration Terratest**
- `tests/integration_test.go`: plan complete stack
- Assert: all modules compose without errors
- Verify outputs from each module are correctly wired
- Check tag propagation across all resources

### Phase 5: Compliance, Scripts & Documentation

**5.1 — tflint + Checkov**
- `.tflint.hcl`: enable AWS plugin, enforce naming conventions, deprecated syntax checks
- `.checkov.yml`: enable CKV_AWS checks for S3, RDS, VPC security
- `make lint` runs both: `tflint --recursive && checkov -d .`
- Fix any violations found during scan

**5.2 — Backend setup script**
- `scripts/setup-backend.sh`: create S3 bucket for state with versioning + encryption
- Create DynamoDB table for state locking
- Idempotent (safe to run multiple times)
- Requires only `AWS_PROFILE` or `AWS_ACCESS_KEY_ID` + `AWS_SECRET_ACCESS_KEY`

**5.3 — README.md**
- ASCII architecture diagram showing VPC → subnets → ECS/RDS/S3 topology
- Module reference: table with module name, description, key inputs/outputs
- Quick start:
  ```
  cd environments/dev
  terraform init
  terraform plan -var-file=terraform.tfvars
  terraform apply -var-file=terraform.tfvars
  ```
- Per-module usage examples
- Remote state setup instructions
- Testing: how to run Terratest (`cd tests && go test -v`)
- Linting: `make lint` (tflint + checkov)
- Environment comparison table (dev vs staging vs prod)
- Cost estimation: approximate monthly cost per environment
- Contributing guidelines
- Terraform version requirements

**5.4 — Per-module READMEs**
- Each module directory has a `README.md` with:
  - Description
  - Usage example (HCL snippet)
  - Inputs table (from variables.tf)
  - Outputs table
  - Dependencies (what other modules/resources it needs)
  - Notes on customization

**5.5 — Final checks**
- `terraform fmt -recursive -check` passes (all files formatted)
- `terraform validate` passes for all modules and examples
- `tflint --recursive` passes
- `checkov -d .` passes (or exceptions documented)
- `cd tests && go test -v -count=1 ./...` passes
- All variables have descriptions
- All outputs have descriptions
- No hardcoded AWS account IDs, regions, or ARNs
- `.gitignore` covers all Terraform artifacts

---

## Commit Plan

1. `chore: scaffold project with directory structure, Makefile, and lint config`
2. `feat: add VPC module with public/private subnets and NAT gateway`
3. `test: add Terratest for VPC module`
4. `feat: add ECS Fargate module with ALB and auto-scaling`
5. `feat: add ECS IAM roles for task execution and task`
6. `test: add Terratest for ECS module`
7. `feat: add RDS PostgreSQL module with encryption and security group`
8. `test: add Terratest for RDS module`
9. `feat: add S3 module with versioning, encryption, and lifecycle`
10. `test: add Terratest for S3 module`
11. `feat: add IAM module with configurable trust and policies`
12. `feat: add complete stack example composing all modules`
13. `feat: add environment configs (dev, staging, prod)`
14. `feat: add moved and import block examples`
15. `test: add integration Terratest for full stack`
16. `feat: add backend setup script and remote state config`
17. `chore: add tflint and Checkov compliance checks`
18. `docs: add per-module READMEs with usage examples`
19. `docs: add root README with architecture diagram and guide`
