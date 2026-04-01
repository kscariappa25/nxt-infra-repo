#!/bin/bash

set -xe

ACCESS_ENTRIES=(
  "arn:aws:iam::$DESTINATION_AWS_ACCOUNT_ID:role/$EKS_ACCESS_ROLE_NAME"
)

for ENTRY in "${ACCESS_ENTRIES[@]}"; do
  echo "Processing access entry for: $ENTRY"

  EXISTING_ENTRY=$(aws eks list-access-entries --cluster-name "$CLUSTER_NAME" --output text | awk -v search="$ACCESS_ENTRIES" '$0 ~ search')

  if [[ -n "$EXISTING_ENTRY" ]]; then
    echo "Access entry for $ENTRY already exists. Skipping..."
    continue
  fi

  aws eks create-access-entry \
    --cluster-name "$CLUSTER_NAME" \
    --principal-arn "$ENTRY" \
    --type STANDARD

  aws eks associate-access-policy \
    --cluster-name "$CLUSTER_NAME" \
    --principal-arn "$ENTRY" \
    --access-scope type=cluster \
    --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy

  if [ $? -eq 0 ]; then
    echo "Successfully added access entry for $ENTRY"
  else
    echo "Failed to add access entry for $ENTRY"
  fi

  sleep 2
done

echo "All access entries processed."
