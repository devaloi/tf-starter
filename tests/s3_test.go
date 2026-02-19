package tests

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestS3Module(t *testing.T) {
	t.Parallel()

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../modules/s3",
		Vars: map[string]interface{}{
			"bucket_name":    "tf-starter-test-bucket",
			"versioning":     true,
			"encryption":     true,
			"lifecycle_days": 90,
			"force_destroy":  true,
			"tags": map[string]string{
				"Project":     "tf-starter",
				"Environment": "test",
				"ManagedBy":   "terraform",
			},
		},
		NoColor: true,
	})

	planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)

	// Assert S3 bucket is created
	bucket := planStruct.ResourcePlannedValuesMap["aws_s3_bucket.this"]
	assert.NotNil(t, bucket, "S3 bucket should be planned")
	assert.Equal(t, "tf-starter-test-bucket", bucket.AttributeValues["bucket"])

	// Assert versioning is enabled
	versioning := planStruct.ResourcePlannedValuesMap["aws_s3_bucket_versioning.this"]
	assert.NotNil(t, versioning, "Versioning should be planned")

	// Assert encryption is enabled
	encryption := planStruct.ResourcePlannedValuesMap["aws_s3_bucket_server_side_encryption_configuration.this[0]"]
	assert.NotNil(t, encryption, "Encryption should be planned")

	// Assert public access block
	publicBlock := planStruct.ResourcePlannedValuesMap["aws_s3_bucket_public_access_block.this"]
	assert.NotNil(t, publicBlock, "Public access block should be planned")
	assert.Equal(t, true, publicBlock.AttributeValues["block_public_acls"])
	assert.Equal(t, true, publicBlock.AttributeValues["block_public_policy"])
	assert.Equal(t, true, publicBlock.AttributeValues["restrict_public_buckets"])

	// Assert lifecycle configuration
	lifecycle := planStruct.ResourcePlannedValuesMap["aws_s3_bucket_lifecycle_configuration.this[0]"]
	assert.NotNil(t, lifecycle, "Lifecycle configuration should be planned")

	// Assert bucket policy (SSL-only)
	policy := planStruct.ResourcePlannedValuesMap["aws_s3_bucket_policy.this"]
	assert.NotNil(t, policy, "Bucket policy should be planned")
}
