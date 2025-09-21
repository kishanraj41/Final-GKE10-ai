#!/bin/bash
set -e

echo "Pushing AI component images to registry..."

# Set environment variables
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"

echo "Pushing images to $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/"

docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/customer-service-agent:latest
docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/personal-shopper-agent:latest
docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/order-manager-agent:latest
docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/chat-gateway:latest
docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/a2a-network:latest
docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/product-catalog-mcp:latest
docker push $REGION-docker.pkg.dev/$PROJECT_ID/boutique-ai-repo/order-management-mcp:latest

echo "All images pushed successfully!"
