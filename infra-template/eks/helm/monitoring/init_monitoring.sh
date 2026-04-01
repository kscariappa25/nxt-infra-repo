#!/bin/bash

KARPENTER_VERSION=1.1.1
helm install --namespace monitoring grafana grafana-charts/grafana --values grafana-values.yaml
