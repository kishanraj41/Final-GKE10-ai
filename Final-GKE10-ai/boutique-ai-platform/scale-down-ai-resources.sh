#!/bin/bash
set -e

echo "Scaling down AI component resources..."

# Create minimal resource versions of the manifests
echo "Creating low-resource versions of AI manifests..."

# Update customer service agent resources
sed -i.bak 's/cpu: 250m/cpu: 30m/g; s/memory: 256Mi/memory: 64Mi/g; s/cpu: 500m/cpu: 100m/g; s/memory: 512Mi/memory: 128Mi/g' k8s-manifests/customer-service-agent.yaml

# Update personal shopper agent resources
sed -i.bak 's/cpu: 250m/cpu: 30m/g; s/memory: 256Mi/memory: 64Mi/g; s/cpu: 500m/cpu: 100m/g; s/memory: 512Mi/memory: 128Mi/g' k8s-manifests/personal-shopper-agent.yaml

# Update order manager agent resources
sed -i.bak 's/cpu: 250m/cpu: 30m/g; s/memory: 256Mi/memory: 64Mi/g; s/cpu: 500m/cpu: 100m/g; s/memory: 512Mi/memory: 128Mi/g' k8s-manifests/order-manager-agent.yaml

# Update chat gateway resources
sed -i.bak 's/cpu: 250m/cpu: 30m/g; s/memory: 256Mi/memory: 64Mi/g; s/cpu: 500m/cpu: 100m/g; s/memory: 512Mi/memory: 128Mi/g' k8s-manifests/chat-gateway.yaml

# Update MCP server resources
sed -i.bak 's/cpu: 100m/cpu: 20m/g; s/memory: 128Mi/memory: 32Mi/g; s/cpu: 250m/cpu: 50m/g; s/memory: 256Mi/memory: 64Mi/g' k8s-manifests/product-catalog-mcp.yaml

sed -i.bak 's/cpu: 100m/cpu: 20m/g; s/memory: 128Mi/memory: 32Mi/g; s/cpu: 250m/cpu: 50m/g; s/memory: 256Mi/memory: 64Mi/g' k8s-manifests/order-management-mcp.yaml

# Update A2A network resources
sed -i.bak 's/cpu: 100m/cpu: 20m/g; s/memory: 128Mi/memory: 32Mi/g; s/cpu: 250m/cpu: 50m/g; s/memory: 256Mi/memory: 64Mi/g' k8s-manifests/a2a-network.yaml

echo "Resource requirements updated to minimal levels:"
echo "  Agents: 30m CPU, 64Mi memory (requests)"
echo "  MCP Servers: 20m CPU, 32Mi memory (requests)" 
echo "  Total: ~140m CPU, ~256Mi memory for all components"

echo "Backup files created with .bak extension"
echo "Run deploy-ai-platform.sh to apply the changes"
