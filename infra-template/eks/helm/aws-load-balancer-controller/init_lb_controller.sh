#!/bin/bash

helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
-n kube-system \
--set clusterName=ngem-ops-app-eks-cluster \
--set serviceAccount.create=false \
--set serviceAccount.name=aws-load-balancer-controller \
--set region=us-east-1 \
--set vpcId=vpc-0fed32f4c4e700f47 \
--set nodeSelector.annotations."eks\.amazonaws\.com/compute-type"=fargate
