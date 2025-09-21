#!/bin/bash
set -e

echo "Restoring original AI resource requirements..."

# Restore from backup files
if [ -f k8s-manifests/customer-service-agent.yaml.bak ]; then
    mv k8s-manifests/customer-service-agent.yaml.bak k8s-manifests/customer-service-agent.yaml
    mv k8s-manifests/personal-shopper-agent.yaml.bak k8s-manifests/personal-shopper-agent.yaml
    mv k8s-manifests/order-manager-agent.yaml.bak k8s-manifests/order-manager-agent.yaml
    mv k8s-manifests/chat-gateway.yaml.bak k8s-manifests/chat-gateway.yaml
    mv k8s-manifests/product-catalog-mcp.yaml.bak k8s-manifests/product-catalog-mcp.yaml
    mv k8s-manifests/order-management-mcp.yaml.bak k8s-manifests/order-management-mcp.yaml
    mv k8s-manifests/a2a-network.yaml.bak k8s-manifests/a2a-network.yaml
    
    echo "Original resource requirements restored"
else
    echo "No backup files found. Resources may already be at original levels."
fi
