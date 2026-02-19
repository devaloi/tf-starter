package tests

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestRdsModule(t *testing.T) {
	t.Parallel()

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../modules/rds",
		Vars: map[string]interface{}{
			"identifier":                 "test-db",
			"engine_version":             "16.1",
			"instance_class":             "db.t3.micro",
			"allocated_storage":          20,
			"db_name":                    "testdb",
			"master_username":            "dbadmin",
			"vpc_id":                     "vpc-12345678",
			"subnet_ids":                 []string{"subnet-priv1", "subnet-priv2"},
			"allowed_security_group_ids": []string{"sg-app1"},
			"multi_az":                   false,
			"backup_retention_days":      7,
			"tags": map[string]string{
				"Project":     "tf-starter",
				"Environment": "test",
				"ManagedBy":   "terraform",
			},
		},
		NoColor: true,
	})

	planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)

	// Assert RDS instance is created with encryption
	db := planStruct.ResourcePlannedValuesMap["aws_db_instance.this"]
	assert.NotNil(t, db, "RDS instance should be planned")
	assert.Equal(t, true, db.AttributeValues["storage_encrypted"])
	assert.Equal(t, "postgres", db.AttributeValues["engine"])
	assert.Equal(t, "db.t3.micro", db.AttributeValues["instance_class"])

	// Assert security group is created
	sg := planStruct.ResourcePlannedValuesMap["aws_security_group.rds"]
	assert.NotNil(t, sg, "RDS security group should be planned")

	// Assert DB subnet group
	subnetGroup := planStruct.ResourcePlannedValuesMap["aws_db_subnet_group.this"]
	assert.NotNil(t, subnetGroup, "DB subnet group should be planned")

	// Assert parameter group
	paramGroup := planStruct.ResourcePlannedValuesMap["aws_db_parameter_group.this"]
	assert.NotNil(t, paramGroup, "Parameter group should be planned")
}
