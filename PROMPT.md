# Build tf-starter — Reusable Terraform Modules for AWS

You are building a **portfolio project** for a Senior AI Engineer's public GitHub. It must be impressive, clean, and production-grade. Read these docs before writing any code:

1. **`D03-terraform-modules.md`** — Complete project spec: module architecture, variable/output interfaces, testing strategy, environment configs, commit plan. This is your primary blueprint. Follow it phase by phase.
2. **`github-portfolio.md`** — Portfolio goals and Definition of Done (Level 1 + Level 2). Understand the quality bar.
3. **`github-portfolio-checklist.md`** — Pre-publish checklist. Every item must pass before you're done.

---

## Instructions

### Read first, build second
Read all three docs completely before writing any HCL. Understand the modular architecture, how modules reference each other through outputs, the Terratest testing approach, and the multi-environment pattern. Each module must be independently usable AND composable into a full stack.

### Follow the phases in order
The project spec has 5 phases. Do them in order:
1. **VPC Module** — project scaffold, VPC with public/private subnets, NAT gateway, IGW, Terratest
2. **ECS Fargate Module** — cluster, service, task definition, ALB, security groups, IAM roles, Terratest
3. **RDS & S3 Modules** — RDS PostgreSQL with encryption and security groups, S3 with versioning/encryption/lifecycle, Terratest
4. **IAM Module & Stack Composition** — IAM roles/policies, root module composing all modules, environment configs (dev/staging/prod), integration Terratest
5. **Compliance, Scripts & Documentation** — tflint + Checkov, backend setup script, per-module READMEs, root README with architecture diagram

### Commit frequently
Follow the commit plan in the spec. Use **conventional commits** (`feat:`, `test:`, `refactor:`, `docs:`, `ci:`, `chore:`). Each commit should be a logical unit.

### Quality non-negotiables
- **Every module is self-contained.** Each module has its own `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, and `README.md`. A user can use any module independently.
- **Every variable has a description.** No variable without `description`. Add `validation` blocks for inputs that have constraints (CIDRs, instance classes, bucket names).
- **Every output has a description.** Outputs are the module's public API. Document them clearly.
- **Terratest for every module.** Each module has a Go test that runs `terraform init` + `terraform plan` and validates the plan output. Integration test plans the full stack.
- **No hardcoded values.** No AWS account IDs, no hardcoded regions, no hardcoded ARNs. Everything comes from variables or data sources.
- **Security by default.** RDS encrypted at rest. S3 public access blocked. Security groups follow least-privilege. IAM roles scoped to minimum permissions.
- **Cost-aware tagging.** Every resource gets `Project`, `Environment`, `ManagedBy`, `CostCenter` tags. Use `default_tags` in provider config + module-level `tags` variable.
- **Terraform 1.9+ features.** Use `moved` blocks (show refactoring), `import` blocks (show adoption), `check` blocks (runtime assertions). These demonstrate you know the latest features.
- **tflint + Checkov pass.** `tflint --recursive` and `checkov -d .` must pass cleanly (or exceptions explicitly documented).
- **`terraform fmt` + `terraform validate`** must pass for all modules and environments.

### What NOT to do
- Don't hardcode any AWS account IDs, regions, or resource ARNs. Use variables and data sources.
- Don't put all resources in a single flat directory. Each module is a subdirectory under `modules/`.
- Don't skip Terratest. The tests are what prove the modules actually work.
- Don't use deprecated Terraform syntax (e.g., `template_file` data source — use `templatefile()` function).
- Don't commit `.terraform/` directories, `*.tfstate` files, or `.terraform.lock.hcl`.
- Don't leave `# TODO` or `# FIXME` comments anywhere.

---

## GitHub Username

The GitHub username is **devaloi**. For any GitHub URLs in READMEs and tags, use `github.com/devaloi/tf-starter`. For Terratest Go module, use `github.com/devaloi/tf-starter/tests`.

## Start

Read the three docs. Then begin Phase 1 from `D03-terraform-modules.md`.
