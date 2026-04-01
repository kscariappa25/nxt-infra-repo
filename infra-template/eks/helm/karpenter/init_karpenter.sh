#!/bin/bash

CLUSTER_NAME=$1
AWS_DEFAULT_REGION=$2

KARPENTER_NAMESPACE="karpenter"
KARPENTER_VERSION="1.1.1"
K8S_VERSION="1.31"

AWS_PARTITION="aws"
AWS_ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
TEMPOUT="$(mktemp)"
AMD_AMI_ID="$(aws ssm get-parameter --name /aws/service/eks/optimized-ami/${K8S_VERSION}/amazon-linux-2/recommended/image_id --query Parameter.Value --output text)"
KARPENTER_NODE_ROLE_NAME="${CLUSTER_NAME}-karpenter-node-role"
KARPENTER_NODE_INSTANCE_PROFILE_NAME="KarpenterNodeInstanceProfile-${CLUSTER_NAME}"
KARPENTER_SA_CONTROLLER_ROLE_NAME="${CLUSTER_NAME}-karpenter-controller-role"
KARPENTER_NODE_ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${KARPENTER_NODE_ROLE_NAME}"
KARPENTER_SA_CONTROLLER_ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${KARPENTER_SA_CONTROLLER_ROLE_NAME}"
KARPENTER_SERVICE_ACCOUNT_NAME="${CLUSTER_NAME}-karpenter-sa"
SQS_QUEUE_NAME="${CLUSTER_NAME}-karpenter-interruption-queue"

CLUSTER_ENDPOINT=$(aws eks describe-cluster --name ${CLUSTER_NAME} --query "cluster.endpoint" --output text)

echo "Cluster Endpoint: ${CLUSTER_ENDPOINT}"

NODE_CLASS="default"

docker logout public.ecr.aws
helm upgrade -i \
    karpenter \
    oci://public.ecr.aws/karpenter/karpenter \
    --version ${KARPENTER_VERSION} \
    --namespace karpenter \
    --set serviceAccount.annotations."eks\.amazonaws\.com/role-arn"=${KARPENTER_SA_CONTROLLER_ROLE_ARN} \
    --set serviceAccount.name=${KARPENTER_SERVICE_ACCOUNT_NAME} \
    --set settings.clusterName=${CLUSTER_NAME} \
    --set settings.clusterEndpoint=${CLUSTER_ENDPOINT} \
    --set settings.defaultInstanceProfile=${KARPENTER_NODE_ROLE_ARN} \
    --set settings.interruptionQueueName=${SQS_QUEUE_NAME} \
    --set nodeSelector."eks\.amazonaws\.com/compute-type"=fargate

cat <<EOF | envsubst | kubectl apply -f -
apiVersion: karpenter.k8s.aws/v1
kind: EC2NodeClass
metadata:
    name: ${NODE_CLASS}
spec:
    amiFamily: AL2
    instanceProfile: "${KARPENTER_NODE_INSTANCE_PROFILE_NAME}"
    subnetSelectorTerms:
        - tags:
            karpenter.sh/discovery: "${CLUSTER_NAME}"
    securityGroupSelectorTerms:
        - tags:
            karpenter.sh/discovery: "${CLUSTER_NAME}"
    amiSelectorTerms:
        - id: "${AMD_AMI_ID}"
    tags:
        app.kubernetes.io/created-by: karpenter
        cluster: "${CLUSTER_NAME}"
        Name: ngem-ops-karpenter-node
EOF

cat <<EOF | envsubst | kubectl apply -f -
apiVersion: karpenter.sh/v1
kind: NodePool
metadata:
  name: default
spec:
  template:
    spec:
      requirements:
        - key: kubernetes.io/arch
          operator: In
          values: ["amd64"]
        - key: kubernetes.io/os
          operator: In
          values: ["linux"]
        - key: karpenter.sh/capacity-type
          operator: In
          values: ["on-demand"]
        - key: node.kubernetes.io/instance-type
          operator: In
          values:
          - "m3.xlarge"
        - key: "karpenter.k8s.aws/instance-family"
          operator: In
          values:
          - c5
        - key: karpenter.k8s.aws/instance-generation
          operator: Gt
          values: ["2"]
      nodeClassRef:
        group: karpenter.k8s.aws
        kind: EC2NodeClass
        name: ${NODE_CLASS}
      expireAfter: 720h
  limits:
    cpu: 1000
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 1m
EOF
