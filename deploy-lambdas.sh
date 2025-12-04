#!/bin/bash

# Set AWS credentials for LocalStack
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

echo "Deploying Lambda functions to LocalStack..."

# Create deployment packages
echo "Creating deployment packages..."

# SQS Handler
echo "Packaging SQS Handler..."
cd lambda_functions/sqs_handler
zip -r ../../sqs-handler.zip .
cd ../..

# Core Processor
echo "Packaging Core Processor..."
cd lambda_functions/core_processor
zip -r ../../core-processor.zip .
cd ../..

# Delete existing functions if they exist
echo "Checking for existing functions..."
aws --endpoint-url=http://localhost:4566 lambda delete-function --function-name sqs-handler 2>/dev/null || echo "SQS Handler function not found, will create new one"
aws --endpoint-url=http://localhost:4566 lambda delete-function --function-name core-processor 2>/dev/null || echo "Core Processor function not found, will create new one"

echo "Deploying SQS Handler Lambda..."
aws --endpoint-url=http://localhost:4566 lambda create-function \
    --function-name sqs-handler \
    --runtime python3.11 \
    --role arn:aws:iam::000000000000:role/lambda-role \
    --handler handler.lambda_handler \
    --zip-file fileb://sqs-handler.zip

echo "Deploying Core Processor Lambda..."
aws --endpoint-url=http://localhost:4566 lambda create-function \
    --function-name core-processor \
    --runtime python3.11 \
    --role arn:aws:iam::000000000000:role/lambda-role \
    --handler handler.lambda_handler \
    --zip-file fileb://core-processor.zip

echo "Lambda functions deployed successfully!"
