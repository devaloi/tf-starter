package tests

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestVpcModule(t *testing.T) {
	t.Parallel()

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../modules/vpc",
		Vars: map[string]interface{}{
			"cidr_block": "10.0.0.0/16",
			"az_count":   2,
			"enable_nat": true,
			"single_nat": true,
			"tags": map[string]string{
				"Project":     "tf-starter",
				"Environment": "test",
				"ManagedBy":   "terraform",
			},
		},
		NoColor: true,
	})

	planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)

	// Assert VPC is created
	vpcResource := planStruct.ResourcePlannedValuesMap["aws_vpc.this"]
	assert.NotNil(t, vpcResource, "VPC resource should be planned")
	assert.Equal(t, "10.0.0.0/16", vpcResource.AttributeValues["cidr_block"])
	assert.Equal(t, true, vpcResource.AttributeValues["enable_dns_support"])
	assert.Equal(t, true, vpcResource.AttributeValues["enable_dns_hostnames"])

	// Assert correct number of public subnets
	publicSubnets := planStruct.ResourcePlannedValuesMap["aws_subnet.public[0]"]
	assert.NotNil(t, publicSubnets, "Public subnet 0 should be planned")
	publicSubnets1 := planStruct.ResourcePlannedValuesMap["aws_subnet.public[1]"]
	assert.NotNil(t, publicSubnets1, "Public subnet 1 should be planned")

	// Assert correct number of private subnets
	privateSubnets := planStruct.ResourcePlannedValuesMap["aws_subnet.private[0]"]
	assert.NotNil(t, privateSubnets, "Private subnet 0 should be planned")
	privateSubnets1 := planStruct.ResourcePlannedValuesMap["aws_subnet.private[1]"]
	assert.NotNil(t, privateSubnets1, "Private subnet 1 should be planned")

	// Assert single NAT gateway
	nat := planStruct.ResourcePlannedValuesMap["aws_nat_gateway.this[0]"]
	assert.NotNil(t, nat, "NAT gateway should be planned")
	nat1 := planStruct.ResourcePlannedValuesMap["aws_nat_gateway.this[1]"]
	assert.Nil(t, nat1, "Second NAT gateway should not exist with single_nat=true")

	// Assert internet gateway
	igw := planStruct.ResourcePlannedValuesMap["aws_internet_gateway.this"]
	assert.NotNil(t, igw, "Internet gateway should be planned")
}
