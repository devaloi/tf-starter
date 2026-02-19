#!/usr/bin/env bash
set -euo pipefail

# Destroy all resources in a given environment.
#
# Usage: ./scripts/cleanup.sh <environment>
# Example: ./scripts/cleanup.sh dev

ENV="${1:?Usage: $0 <environment> (dev|staging|prod)}"

if [[ ! -d "environments/${ENV}" ]]; then
  echo "Error: Environment '${ENV}' not found in environments/"
  exit 1
fi

echo "==> WARNING: This will destroy ALL resources in the '${ENV}' environment!"
read -r -p "Are you sure? (yes/no): " CONFIRM

if [[ "${CONFIRM}" != "yes" ]]; then
  echo "Aborted."
  exit 0
fi

cd "environments/${ENV}"

echo "==> Initializing Terraform..."
terraform init

echo "==> Destroying all resources in '${ENV}'..."
terraform destroy -var-file=terraform.tfvars -auto-approve

echo "==> Cleanup complete for '${ENV}'!"
