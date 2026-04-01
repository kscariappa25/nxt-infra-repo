#!/bin/bash

REPOS=$(aws ecr describe-repositories --query 'repositories[*].repositoryName' --output text)

POLICY_DOCUMENT=$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowPullForAccountA",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::$DESTINATION_AWS_ACCOUNT_ID:role/$DESTINATION_EKS_NODE_ATTACHED_ROLE_NAME"
      },
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:BatchGetImage",
        "ecr:GetDownloadUrlForLayer"
      ]
    },
    {
      "Sid": "AllowPushPull",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::$DESTINATION_AWS_ACCOUNT_ID:root"
      },
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:BatchGetImage",
        "ecr:CompleteLayerUpload",
        "ecr:GetDownloadUrlForLayer",
        "ecr:InitiateLayerUpload",
        "ecr:PutImage",
        "ecr:UploadLayerPart"
      ]
    }
  ]
}
EOF
)

for REPO in $REPOS; do
  echo "Updating policy for repository: $REPO"
  aws ecr set-repository-policy \
    --repository-name "$REPO" \
    --policy-text "$POLICY_DOCUMENT"
  if [ $? -eq 0 ]; then
    echo "Successfully updated policy for $REPO"
  else
    echo "Failed to update policy for $REPO"
  fi
done

echo "Completed updating ECR repository permissions."
