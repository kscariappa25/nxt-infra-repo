#!/bin/bash

POLICY_NAME="ngem-ops-build-account-ecr-policy"
POLICY_DOCUMENT="policy.json"

POLICY_ARN=$(aws iam list-policies --scope Local --query "Policies[?PolicyName=='$POLICY_NAME'].Arn" --output text)

if [ -n "$POLICY_ARN" ]; then
    echo "Policy '$POLICY_NAME' already exists: $POLICY_ARN"
else
    echo "Policy '$POLICY_NAME' does not exist. Creating..."

cat <<EOF > $POLICY_DOCUMENT
{
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ecr:BatchCheckLayerAvailability",
                "ecr:BatchGetImage",
                "ecr:GetDownloadUrlForLayer"
            ],
            "Resource": "arn:aws:ecr:us-east-1:$SOURCE_AWS_ACCOUNT_ID:repository/nextgen-*"
        },
        {
            "Effect": "Allow",
            "Action": "ecr:GetAuthorizationToken",
            "Resource": "*"
        }
    ],
    "Version": "2012-10-17"
}
EOF

    POLICY_ARN=$(aws iam create-policy --policy-name "$POLICY_NAME" --policy-document file://$POLICY_DOCUMENT --query "Policy.Arn" --output text)

    if [ -z "$POLICY_ARN" ]; then
        echo "Failed to create policy."
        exit 1
    fi

    echo "Policy created: $POLICY_ARN"
    rm -f $POLICY_DOCUMENT
fi

ATTACHED_POLICIES=$(aws iam list-attached-role-policies --role-name "$FARGATE_ROLE_NAME" --query "AttachedPolicies[?PolicyArn=='$POLICY_ARN'].PolicyArn" --output text)

if [ -n "$ATTACHED_POLICIES" ]; then
    echo "Policy '$POLICY_NAME' is already attached to the role '$FARGATE_ROLE_NAME'. Skipping."
else
    echo "Attaching policy '$POLICY_NAME' to role '$FARGATE_ROLE_NAME'..."
    aws iam attach-role-policy --role-name "$FARGATE_ROLE_NAME" --policy-arn "$POLICY_ARN"

    if [ $? -eq 0 ]; then
        echo "Policy successfully attached to the role: $FARGATE_ROLE_NAME"
    else
        echo "Failed to attach policy."
        exit 1
    fi
fi
