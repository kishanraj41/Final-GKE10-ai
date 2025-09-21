#!/bin/bash
set -e

echo "Building AI component Docker images..."

# Set environment variables
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"

echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"

# Build Docker images using original Dockerfiles
echo "Building Customer Service Agent..."
docker build -f docker/Dockerfile.customer-service-agent -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/customer-service-agent:latest .

echo "Building Personal Shopper Agent..."
docker build -f docker/Dockerfile.personal-shopper-agent -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/personal-shopper-agent:latest .

echo "Building Order Manager Agent..."
docker build -f docker/Dockerfile.order-manager-agent -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/order-manager-agent:latest .

echo "Building Chat Gateway..."
docker build -f docker/Dockerfile.chat-gateway -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/chat-gateway:latest .

echo "Building A2A Network..."
docker build -f docker/Dockerfile.a2a-network -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/a2a-network:latest .

echo "Building Product Catalog MCP..."
docker build -f docker/Dockerfile.product-catalog-mcp -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/product-catalog-mcp:latest .

echo "Building Order Management MCP..."
docker build -f docker/Dockerfile.order-management-mcp -t $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/order-management-mcp:latest .

echo "All images built successfully!"
