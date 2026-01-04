#!/bin/bash
set -e

echo "=== Exposing ArgoCD via Ingress ==="

# Change service to ClusterIP (internal only)
echo "Converting ArgoCD service to ClusterIP..."
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "ClusterIP"}}'

# Apply the Ingress
echo "Creating Ingress for ArgoCD..."
kubectl apply -f ../k8-manifests/argocd-ingress.yml

# Wait for Ingress to get an address
echo "Waiting for ALB to be provisioned (this may take 2-3 minutes)..."
kubectl wait --for=jsonpath='{.status.loadBalancer.ingress}' ingress/argocd -n argocd --timeout=300s

echo ""
echo "🌐 ArgoCD UI is available at:"
kubectl get ingress argocd -n argocd -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
echo ""