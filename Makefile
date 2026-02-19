.PHONY: init plan apply destroy fmt validate lint test docs clean

ENV ?= dev

init:
	cd environments/$(ENV) && terraform init

plan:
	cd environments/$(ENV) && terraform plan -var-file=terraform.tfvars

apply:
	cd environments/$(ENV) && terraform apply -var-file=terraform.tfvars

destroy:
	cd environments/$(ENV) && terraform destroy -var-file=terraform.tfvars

fmt:
	terraform fmt -recursive

fmt-check:
	terraform fmt -recursive -check

validate:
	@for dir in modules/vpc modules/ecs modules/rds modules/s3 modules/iam examples/complete; do \
		echo "Validating $$dir..."; \
		cd $$dir && terraform init -backend=false > /dev/null 2>&1 && terraform validate && cd -; \
	done

lint:
	tflint --recursive
	checkov -d .

test:
	cd tests && go test -v -count=1 -timeout 30m ./...

docs:
	@for dir in modules/vpc modules/ecs modules/rds modules/s3 modules/iam; do \
		echo "Generating docs for $$dir..."; \
		terraform-docs markdown table $$dir > $$dir/README.md; \
	done

clean:
	find . -type d -name ".terraform" -exec rm -rf {} + 2>/dev/null || true
	find . -name ".terraform.lock.hcl" -delete 2>/dev/null || true
