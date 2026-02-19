package tests

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestEcsModule(t *testing.T) {
	t.Parallel()

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../modules/ecs",
		Vars: map[string]interface{}{
			"cluster_name":       "test-cluster",
			"service_name":       "test-service",
			"container_image":    "nginx:latest",
			"container_port":     8080,
			"cpu":                256,
			"memory":             512,
			"desired_count":      2,
			"vpc_id":             "vpc-12345678",
			"public_subnet_ids":  []string{"subnet-pub1", "subnet-pub2"},
			"private_subnet_ids": []string{"subnet-priv1", "subnet-priv2"},
			"health_check_path":  "/health",
			"tags": map[string]string{
				"Project":     "tf-starter",
				"Environment": "test",
				"ManagedBy":   "terraform",
			},
		},
		NoColor: true,
	})

	planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)

	// Assert ECS cluster is created
	cluster := planStruct.ResourcePlannedValuesMap["aws_ecs_cluster.this"]
	assert.NotNil(t, cluster, "ECS cluster should be planned")
	assert.Equal(t, "test-cluster", cluster.AttributeValues["name"])

	// Assert ECS service is created
	service := planStruct.ResourcePlannedValuesMap["aws_ecs_service.this"]
	assert.NotNil(t, service, "ECS service should be planned")
	assert.Equal(t, "test-service", service.AttributeValues["name"])

	// Assert ALB is created
	alb := planStruct.ResourcePlannedValuesMap["aws_lb.this"]
	assert.NotNil(t, alb, "ALB should be planned")

	// Assert task definition has correct CPU and memory
	taskDef := planStruct.ResourcePlannedValuesMap["aws_ecs_task_definition.this"]
	assert.NotNil(t, taskDef, "Task definition should be planned")
	assert.Equal(t, "256", taskDef.AttributeValues["cpu"])
	assert.Equal(t, "512", taskDef.AttributeValues["memory"])

	// Assert security groups are created
	albSg := planStruct.ResourcePlannedValuesMap["aws_security_group.alb"]
	assert.NotNil(t, albSg, "ALB security group should be planned")

	taskSg := planStruct.ResourcePlannedValuesMap["aws_security_group.tasks"]
	assert.NotNil(t, taskSg, "Task security group should be planned")
}
