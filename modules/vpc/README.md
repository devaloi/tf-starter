# VPC Module

Creates a VPC with public and private subnets, internet gateway, and optional NAT gateway(s) across multiple availability zones.

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  cidr_block = "10.0.0.0/16"
  az_count   = 2
  enable_nat = true
  single_nat = true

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
| `cidr_block` | `string` | `"10.0.0.0/16"` | VPC CIDR block |
| `az_count` | `number` | `2` | Number of availability zones (1-4) |
| `enable_nat` | `bool` | `true` | Create NAT gateway for private subnets |
| `single_nat` | `bool` | `true` | Single NAT (cost savings) vs one per AZ |
| `tags` | `map(string)` | `{}` | Additional tags for all resources |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `vpc_id` | `string` | VPC identifier |
| `public_subnet_ids` | `list(string)` | Public subnet IDs |
| `private_subnet_ids` | `list(string)` | Private subnet IDs |
| `nat_gateway_ips` | `list(string)` | NAT gateway public IPs |
| `vpc_cidr` | `string` | VPC CIDR block |

## Dependencies

None — this is a foundational module.

## Notes

- Public subnets auto-assign public IPs and route through the Internet Gateway.
- Private subnets route through NAT Gateway(s) when `enable_nat = true`.
- CIDR calculation uses `cidrsubnet()` — public subnets get `x.x.0-3.0/24`, private get `x.x.100-103.0/24`.
- Set `single_nat = false` for production HA (one NAT per AZ).
