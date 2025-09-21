#!/bin/bash
set -e

echo "Deploying Multi-Agent AI Platform with optimized resources..."

# Set environment variables for manifest substitution
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"

echo "Using Project: $PROJECT_ID"
echo "Using Region: $REGION"

# Show expected resource usage
echo ""
echo "Expected Resource Usage:"
echo "  Total CPU requests: ~140m"
echo "  Total Memory requests: ~256Mi"
echo "  Fits comfortably in Autopilot nodes"
echo ""

# Deploy MCP servers first (data layer)
echo "Deploying MCP servers..."
envsubst < k8s-manifests/product-catalog-mcp.yaml | kubectl apply -f -
envsubst < k8s-manifests/order-management-mcp.yaml | kubectl apply -f -

# Deploy A2A communication network
echo "Deploying A2A network..."
envsubst < k8s-manifests/a2a-network.yaml | kubectl apply -f -

# Deploy AI agents
echo "Deploying AI agents..."
envsubst < k8s-manifests/customer-service-agent.yaml | kubectl apply -f -
envsubst < k8s-manifests/personal-shopper-agent.yaml | kubectl apply -f -
envsubst < k8s-manifests/order-manager-agent.yaml | kubectl apply -f -

# Deploy chat gateway
echo "Deploying chat gateway..."
envsubst < k8s-manifests/chat-gateway.yaml | kubectl apply -f -

echo "Waiting for deployments to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment -l tier=ai 2>/dev/null || echo "Some deployments may still be starting..."

echo ""
echo "Deployment complete! Use check-ai-status.sh to monitor progress."
