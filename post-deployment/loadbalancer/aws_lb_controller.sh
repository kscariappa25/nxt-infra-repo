#!/bin/bash

set -xe

SERVICE_ACCOUNT_NAME="aws-load-balancer-controller"
NAMESPACE="kube-system"
HELM_RELEASE_NAME="aws-load-balancer-controller"
HELM_CHART="aws/aws-load-balancer-controller"
TRUST_POLICY_FILE="trust-policy.json"
CLUSTER_NAME="ngem-ops-qa-cluster"
AWS_REGION="us-east-1"

VPC_ID=$(aws eks describe-cluster --name $CLUSTER_NAME --query "cluster.resourcesVpcConfig.vpcId" --output text)
EKS_ROLE_ARN=$(aws eks describe-cluster --name $CLUSTER_NAME --query "cluster.roleArn" --output text)

required_vars=("DESTINATION_AWS_ACCOUNT_ID" "CLUSTER_NAME" "AWS_REGION")
for var in "${required_vars[@]}"; do
  if [ -z "${!var}" ]; then
    echo "Error: $var is not set"
    exit 1
  fi
done

OIDC_URL=$(aws eks describe-cluster --name "$CLUSTER_NAME" --query "cluster.identity.oidc.issuer" --output text)
OIDC_HOST=$(echo "$OIDC_URL" | sed -E 's#https?://##')
EXISTING_PROVIDER=$(aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, '$OIDC_HOST')]" --output text)

if [ -n "$EXISTING_PROVIDER" ]; then
    echo "OIDC provider already exists: $EXISTING_PROVIDER"
else
    echo "OIDC $OIDC_HOST does not exist, creating..."
    eksctl utils associate-iam-oidc-provider --cluster $CLUSTER_NAME --approve
    if [ $? -eq 0 ]; then
        echo "OIDC provider created successfully."
    else
        echo "Failed to create OIDC provider."
        exit 1
    fi
fi

POLICY_ARN=$(aws iam list-policies --scope Local --query "Policies[?PolicyName=='${CLUSTER_NAME}-lb-controller-policy'].Arn" --output text)

if [ -n "$POLICY_ARN" ]; then
    echo "Policy '$POLICY_ARN' already exists: $POLICY_ARN"
else
    echo "Policy '$POLICY_ARN' does not exist. Creating..."
    curl -o iam_policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json
    aws iam create-policy --policy-name ${CLUSTER_NAME}-lb-controller-policy --policy-document file://iam_policy.json
    if [ $? -eq 0 ]; then
        echo "$POLICY_ARN created successfully."
    else
        echo "Failed to create $POLICY_ARN."
        exit 1
    fi
fi

cat <<EOF > $TRUST_POLICY_FILE
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::$DESTINATION_AWS_ACCOUNT_ID:oidc-provider/$OIDC_HOST"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringEquals": {
                    "$OIDC_HOST:aud": "sts.amazonaws.com",
                    "$OIDC_HOST:sub": "system:serviceaccount:kube-system:aws-load-balancer-controller"
                }
            }
        }
    ]
}
EOF

if aws iam get-role --role-name "${CLUSTER_NAME}-lb-controller-role" --query "Role.RoleName" --output text 2>&1 | grep -q "cannot be found"; then
    echo "Creating IAM Role '${CLUSTER_NAME}-lb-controller-role'..."
    aws iam create-role --role-name "${CLUSTER_NAME}-lb-controller-role" --assume-role-policy-document file://"$TRUST_POLICY_FILE"
    if [ $? -eq 0 ]; then
        echo "IAM Role '${CLUSTER_NAME}-lb-controller-role' created successfully."
    else
        echo "Error creating IAM Role '${CLUSTER_NAME}-lb-controller-role'."
        exit 1
    fi
else
    echo "IAM Role '${CLUSTER_NAME}-lb-controller-role' already exists."
fi

ATTACHED_POLICIES=$(aws iam list-attached-role-policies --role-name "${CLUSTER_NAME}-lb-controller-role" --query "AttachedPolicies[?PolicyArn=='$POLICY_ARN'].PolicyArn" --output text)

if [ -n "$ATTACHED_POLICIES" ]; then
    echo "Policy '$POLICY_ARN' is already attached to the role '${CLUSTER_NAME}-lb-controller-role'. Skipping."
else
    echo "Attaching policy '$POLICY_ARN' to role '${CLUSTER_NAME}-lb-controller-role'..."
    aws iam attach-role-policy --role-name "${CLUSTER_NAME}-lb-controller-role" --policy-arn "$POLICY_ARN"
    if [ $? -eq 0 ]; then
        echo "Policy successfully attached to the role: ${CLUSTER_NAME}-lb-controller-role"
    else
        echo "Failed to attach policy."
        exit 1
    fi
fi

IAM_ROLE_ARN=$(aws iam get-role --role-name "${CLUSTER_NAME}-lb-controller-role" --query "Role.Arn" --output text)
aws eks update-kubeconfig --region $AWS_REGION --name $CLUSTER_NAME

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  annotations:
    eks.amazonaws.com/role-arn: ${IAM_ROLE_ARN}
  labels:
    app.kubernetes.io/managed-by: eksctl
  name: ${SERVICE_ACCOUNT_NAME}
  namespace: ${NAMESPACE}
EOF

helm repo add aws https://aws.github.io/eks-charts
helm repo update

helm upgrade --install ${HELM_RELEASE_NAME} ${HELM_CHART} \
  --namespace ${NAMESPACE} \
  --set serviceAccount.create=false \
  --set serviceAccount.name=${SERVICE_ACCOUNT_NAME} \
  --set clusterName=${CLUSTER_NAME} \
  --set vpcId=${VPC_ID}

echo "Service Account and AWS Load Balancer Controller installed successfully!"
