#!/bin/bash

set -e

echo "🚀 Deploying KubeLab to local Kubernetes cluster..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl not found. Please install kubectl first."
    exit 1
fi

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Kubernetes cluster is not running. Please start Docker Desktop Kubernetes."
    exit 1
fi

echo "✅ Kubernetes cluster is running"

# Check and install nginx-ingress controller if not present
echo ""
echo "🔍 Checking for nginx-ingress controller..."
if ! kubectl get ingressclass nginx &> /dev/null; then
    echo "📦 Installing nginx-ingress controller..."
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
    
    echo "⏳ Waiting for nginx-ingress controller to be ready..."
    kubectl wait --namespace ingress-nginx \
      --for=condition=ready pod \
      --selector=app.kubernetes.io/component=controller \
      --timeout=120s
    
    echo "✅ nginx-ingress controller is ready"
else
    echo "✅ nginx-ingress controller already installed"
fi

# Apply manifests in order
echo ""
echo "📦 Creating namespace..."
kubectl apply -f 00-namespace.yaml

echo "📦 Creating service account and RBAC..."
kubectl apply -f 01-serviceaccount.yaml

echo "📦 Creating config map..."
kubectl apply -f 02-configmap.yaml

echo "📦 Creating persistent volume..."
kubectl apply -f 03-persistentvolume.yaml

echo "📦 Creating deployment..."
kubectl apply -f 04-deployment.yaml

echo "📦 Creating service..."
kubectl apply -f 05-service.yaml

echo "📦 Creating ingress..."
kubectl apply -f 06-ingress.yaml

echo ""
echo "⏳ Waiting for deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/kubelab -n kubelab

echo ""
echo "=========================================="
echo "✅ KubeLab deployed successfully!"
echo "=========================================="
echo ""
echo "Access KubeLab at:"
echo "  - http://127.0.0.1.nip.io (via Ingress)"
echo "  - http://localhost:30090 (via NodePort)"
echo ""
echo "Admin UI at:"
echo "  - http://127.0.0.1.nip.io/_"
echo "  - http://localhost:30090/_"
echo ""
echo "To check status:"
echo "  kubectl get pods -n kubelab"
echo "  kubectl get ingress -n kubelab"
echo ""
echo "To view logs:"
echo "  kubectl logs -f deployment/kubelab -n kubelab"
echo ""
echo "To delete deployment:"
echo "  kubectl delete namespace kubelab"
echo "  kubectl delete pv kubelab-pv"
echo "=========================================="
