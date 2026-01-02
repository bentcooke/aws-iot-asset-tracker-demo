#!/usr/bin/env bash
# Deployment script for Asset Tracker Uplink Infrastructure with AWS IoT Core Device Location
# 
# This version uses AWS IoT Core's native Device Location capabilities instead of custom Lambda functions.
# The IoT Rule subscribes to position_resolved events and routes them to the application tracker topic.
#
# Prerequisites:
# - AWS CLI configured with appropriate credentials
# - Amazon Sidewalk devices configured with Device Location resolver enabled
# - Backend infrastructure already deployed (CDK stack with Location Service tracker)

#Assume current default region.  Update this to the region where the API will be deployed
AWS_REGION=$(aws configure get region)
#Bucket name where artifacts will be deployed
BUCKET_NAME="at-uplink-cf-$(date +%Y%m%d%M%s)"

echo "Deploying Asset Tracker Uplink Infrastructure to region: $AWS_REGION"
echo "This deployment creates:"
echo "  - DynamoDB tables for device configuration and events"
echo "  - IoT Rules for AWS IoT Core Device Location integration"
echo "  - IAM roles for IoT Rules"
echo ""

# Make the bucket
aws s3 mb s3://$BUCKET_NAME --region $AWS_REGION

# Upload the required artifacts for deployment and package the cloudformation template.
aws cloudformation package --template template.yml --s3-bucket $BUCKET_NAME --output-template-file packaged-template.yaml

# Deploy stack
aws cloudformation deploy --template-file packaged-template.yaml --stack-name AssetTrackerUplinkDecode --capabilities CAPABILITY_NAMED_IAM --region $AWS_REGION

#Display outputs
echo ""
echo "Stack deployment complete. Outputs:"
aws cloudformation describe-stacks --stack-name AssetTrackerUplinkDecode --region $AWS_REGION --query "Stacks[0].Outputs"

echo ""
echo "Next steps:"
echo "1. Ensure your Amazon Sidewalk destination is configured to use AWS IoT Core Device Location"
echo "2. The IoT Rule 'at_uplink_location' will automatically process position_resolved events"
echo "3. Location data will flow to topic 'iot/assettracker' for backend processing"
