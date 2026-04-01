#!/bin/bash

AWS_ACCOUNT_ID=$1
AWS_REGION=$2
ECR_REPO_NAME="devops/code-artifact-token-manager"
LAMBDA_FUNCTION_NAME="ngem-ops-codeartifact-token-refresh-function"
ECR_REPO_IMAGE_TAG="latest"

REPO_URL="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
IMAGE_NAME="${ECR_REPO_NAME}:${ECR_REPO_IMAGE_TAG}"

find . | grep -E "(/__pycache__$|\.pyc$|\.pyo$)" | xargs rm -rf

aws ecr get-login-password --region "${AWS_REGION}" | docker login --username AWS --password-stdin "${REPO_URL}"

docker build -t "${ECR_REPO_NAME}" .

docker tag "${IMAGE_NAME}" "${REPO_URL}/${IMAGE_NAME}"

docker push "${REPO_URL}/${IMAGE_NAME}"

echo "Updating lambda image.."
aws lambda update-function-code --function-name $LAMBDA_FUNCTION_NAME --image-uri "${REPO_URL}/${IMAGE_NAME}"
