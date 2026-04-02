#!/bin/bash
set -e

echo "=== Adding Prometheus Community Helm repo ==="
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

echo "=== Creating monitoring namespace ==="
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

echo "=== Installing kube-prometheus-stack ==="
# Optimized for Minikube with custom values.yaml
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --values ./helm/kube-prometheus-stack/values.yaml \
  --wait \
  --timeout 10m

echo "=== Applying custom alert rules ==="
kubectl apply -f ./prometheus/rules/

echo "=== Applying custom dashboards ==="
kubectl apply -f ./prometheus/configmaps/

echo ""
echo "=== Access Grafana ==="
echo "kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n monitoring"
echo "Default login: admin / prom-operator"
echo ""
echo "=== Access Prometheus ==="
echo "kubectl port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring"
echo ""
echo "=== Access Alertmanager ==="
echo "kubectl port-forward svc/kube-prometheus-stack-alertmanager 9093:9093 -n monitoring"
echo ""
echo "=== Deploying Sample Application ==="
kubectl apply -f ./app/deployment.yaml
echo "App will be available at: minikube service myapp --url"
