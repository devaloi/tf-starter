# tf-starter

[![CI](https://github.com/devaloi/tf-starter/actions/workflows/ci.yml/badge.svg)](https://github.com/devaloi/tf-starter/actions/workflows/ci.yml)

Reusable, tested Terraform modules for AWS infrastructure — VPC, ECS Fargate, RDS PostgreSQL, S3, and IAM — composed into a full production stack with Terratest integration tests and multi-environment examples.

## Architecture

```
                    ┌─────────────────────────────────────────────────────┐
                    │                      VPC                           │
                    │  ┌──────────────────┐  ┌──────────────────┐       │
                    │  │  Public Subnet    │  │  Public Subnet    │       │
                    │  │  ┌────────────┐  │  │  ┌────────────┐  │       │
                    │  │  │    ALB     │  │  │  │  NAT GW    │  │       │
                    │  │  └─────┬──────┘  │  │  └─────┬──────┘  │       │
                    │  └────────┼─────────┘  └────────┼─────────┘       │
                    │           │                      │                 │
                    │  ┌────────┼─────────┐  ┌────────┼─────────┐       │
                    │  │  Private Subnet   │  │  Private Subnet   │       │
                    │  │  ┌────────────┐  │  │  ┌────────────┐  │       │
                    │  │  │ ECS Fargate│  │  │  │    RDS     │  │       │
                    │  │  │  Service   │  │  │  │ PostgreSQL │  │       │
                    │  │  └────────────┘  │  │  └────────────┘  │       │
                    │  └──────────────────┘  └──────────────────┘       │
                    └─────────────────────────────────────────────────────┘
                                        │
                                  ┌─────┴─────┐
                                  │    S3     │
                                  │  Bucket   │
                                  └───────────┘
```

## Modules

| Module | Description | Key Resources |
|--------|-------------|---------------|
| [vpc](modules/vpc/) | VPC with public/private subnets and NAT | VPC, Subnets, IGW, NAT GW, Route Tables |
| [ecs](modules/ecs/) | ECS Fargate with ALB and auto-scaling | ECS Cluster, Service, Task Def, ALB, SGs |
| [rds](modules/rds/) | RDS PostgreSQL with encryption | RDS Instance, Subnet Group, Parameter Group, SG |
| [s3](modules/s3/) | S3 bucket with versioning and encryption | S3 Bucket, Policy, Lifecycle, Public Access Block |
| [iam](modules/iam/) | IAM roles with configurable trust | IAM Role, Policy Attachments, Instance Profile |

## Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.9.0
- AWS CLI configured with credentials
- [Go](https://golang.org/dl/) >= 1.21 (for tests)

### Deploy to Dev

```bash
# 1. Set up remote state backend (one-time)
./scripts/setup-backend.sh

# 2. Initialize and deploy
cd environments/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### Deploy to Other Environments

```bash
# Staging
cd environments/staging
terraform init
terraform plan -var-file=terraform.tfvars

# Production
cd environments/prod
terraform init
terraform plan -var-file=terraform.tfvars
```

## Remote State Setup

State is stored in S3 with DynamoDB locking:

```bash
./scripts/setup-backend.sh [region] [bucket-name] [table-name]
```

Each environment has its own state path (`dev/`, `staging/`, `prod/`) in the same bucket.

## Testing

Tests use [Terratest](https://terratest.gruntwork.io/) to validate module plans:

```bash
cd tests
go test -v -count=1 -timeout 30m ./...
```

Individual module tests:

```bash
go test -v -run TestVpcModule
go test -v -run TestEcsModule
go test -v -run TestRdsModule
go test -v -run TestS3Module
go test -v -run TestIntegrationFullStack
```

## Linting

```bash
# Format check
make fmt-check

# tflint + Checkov
make lint
```

## Environment Comparison

| Setting | Dev | Staging | Prod |
|---------|-----|---------|------|
| AZ Count | 2 | 2 | 3 |
| NAT Gateway | Single | Single | Per-AZ |
| ECS CPU/Memory | 256/512 | 512/1024 | 1024/2048 |
| ECS Tasks | 1 | 2 | 3 |
| Auto-scaling | Off | Off | On |
| RDS Instance | db.t3.micro | db.t3.small | db.r6g.large |
| RDS Multi-AZ | No | No | Yes |
| RDS Backups | 3 days | 7 days | 30 days |
| S3 Force Destroy | Yes | No | No |
| S3 Lifecycle | 30 days | 60 days | 90 days |

## Cost Estimation

Approximate monthly costs (us-east-1, on-demand pricing):

| Component | Dev | Staging | Prod |
|-----------|-----|---------|------|
| VPC + NAT | ~$35 | ~$35 | ~$105 |
| ECS Fargate | ~$10 | ~$35 | ~$110 |
| RDS | ~$15 | ~$25 | ~$200 |
| ALB | ~$20 | ~$20 | ~$20 |
| S3 | ~$1 | ~$1 | ~$5 |
| **Total** | **~$81** | **~$116** | **~$440** |

## Makefile Targets

```bash
make init          # terraform init (ENV=dev by default)
make plan          # terraform plan
make apply         # terraform apply
make destroy       # terraform destroy
make fmt           # terraform fmt -recursive
make fmt-check     # terraform fmt -recursive -check
make validate      # terraform validate all modules
make lint          # tflint + checkov
make test          # run Terratest suite
make docs          # generate module docs with terraform-docs
make clean         # remove .terraform dirs and lock files
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feat/my-feature`)
3. Make changes and ensure `make fmt-check` passes
4. Run tests (`make test`)
5. Commit with conventional commit messages
6. Open a pull request

## Requirements

| Name | Version |
|------|---------|
| Terraform | >= 1.9.0 |
| AWS Provider | ~> 5.0 |
| Random Provider | ~> 3.0 |

## License

[MIT](LICENSE)
