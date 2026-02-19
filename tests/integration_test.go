package tests

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestIntegrationFullStack(t *testing.T) {
	t.Parallel()

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/complete",
		Vars: map[string]interface{}{
			"aws_region":               "us-east-1",
			"project_name":             "tf-starter",
			"environment":              "test",
			"cost_center":              "engineering",
			"vpc_cidr":                 "10.0.0.0/16",
			"az_count":                 2,
			"enable_nat":               true,
			"single_nat":               true,
			"container_image":          "nginx:latest",
			"container_port":           8080,
			"ecs_cpu":                  256,
			"ecs_memory":               512,
			"ecs_desired_count":        2,
			"health_check_path":        "/health",
			"enable_autoscaling":       false,
			"db_engine_version":        "16.1",
			"db_instance_class":        "db.t3.micro",
			"db_allocated_storage":     20,
			"db_name":                  "appdb",
			"db_master_username":       "dbadmin",
			"db_multi_az":              false,
			"db_backup_retention_days": 7,
			"s3_versioning":            true,
			"s3_lifecycle_days":        90,
			"s3_force_destroy":         true,
		},
		NoColor: true,
	})

	planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)

	// Assert all modules are composed without errors
	assert.NotNil(t, planStruct, "Plan should succeed")

	// VPC outputs wired correctly
	vpc := planStruct.ResourcePlannedValuesMap["module.vpc.aws_vpc.this"]
	assert.NotNil(t, vpc, "VPC should be planned in full stack")

	// ECS cluster
	cluster := planStruct.ResourcePlannedValuesMap["module.ecs.aws_ecs_cluster.this"]
	assert.NotNil(t, cluster, "ECS cluster should be planned in full stack")

	// RDS instance
	db := planStruct.ResourcePlannedValuesMap["module.rds.aws_db_instance.this"]
	assert.NotNil(t, db, "RDS instance should be planned in full stack")

	// S3 bucket
	bucket := planStruct.ResourcePlannedValuesMap["module.s3.aws_s3_bucket.this"]
	assert.NotNil(t, bucket, "S3 bucket should be planned in full stack")

	// IAM role
	role := planStruct.ResourcePlannedValuesMap["module.ecs_task_role.aws_iam_role.this"]
	assert.NotNil(t, role, "IAM role should be planned in full stack")

	// Tags propagation — check VPC tags
	if vpc != nil {
		tags := vpc.AttributeValues["tags"].(map[string]interface{})
		assert.Equal(t, "tf-starter", tags["Project"])
		assert.Equal(t, "test", tags["Environment"])
		assert.Equal(t, "terraform", tags["ManagedBy"])
	}
}
