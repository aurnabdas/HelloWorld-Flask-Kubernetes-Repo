#!/bin/bash

# Advanced cleanup script - removes everything including Docker Hub image
# Usage: ./cleanup-advanced.sh [docker-username] [docker-password]

set -e

DOCKER_USERNAME="${1}"
DOCKER_PASSWORD="${2}"
IMAGE_REPO="aurnabdas"
IMAGE_NAME="hello-app"
IMAGE_TAG="1.0"

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting advanced cleanup...${NC}"

# Step 1: Remove Kubernetes resources
echo -e "${YELLOW}[1] Removing Kubernetes deployment and service...${NC}"
kubectl delete -f k8s/deployment.yaml 2>/dev/null || echo -e "${YELLOW}[WARN] Kubernetes resources not found (skipping)${NC}"

# Wait for pods to terminate
echo -e "${YELLOW}[INFO] Waiting for pods to terminate...${NC}"
sleep 5

# Step 2: Remove local Docker image
echo -e "${YELLOW}[2] Removing local Docker image...${NC}"
docker rmi "${IMAGE_REPO}/${IMAGE_NAME}:${IMAGE_TAG}" 2>/dev/null || echo -e "${YELLOW}[WARN] Local Docker image not found (skipping)${NC}"

# Step 3: Remove image from Docker registry
if [ -z "$DOCKER_USERNAME" ] || [ -z "$DOCKER_PASSWORD" ]; then
    echo -e "${YELLOW}[3] Skipping Docker Hub deletion (credentials not provided)${NC}"
    echo -e "${YELLOW}   Usage: ./cleanup-advanced.sh <username> <password>${NC}"
else
    echo -e "${YELLOW}[3] Removing image from Docker Hub...${NC}"
    
    # Authenticate with Docker
    echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin > /dev/null 2>&1 || {
        echo -e "${RED}[ERROR] Docker authentication failed${NC}"
        exit 1
    }
    
    # Delete from Docker Hub using API
    TOKEN=$(curl -s -H "Content-Type: application/json" -X POST \
        -d "{\"username\": \"$DOCKER_USERNAME\", \"password\": \"$DOCKER_PASSWORD\"}" \
        https://hub.docker.com/v2/users/login | jq -r .token)
    
    if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
        echo -e "${RED}[ERROR] Failed to get Docker Hub authentication token${NC}"
        exit 1
    fi
    
    curl -X DELETE \
        -H "Authorization: JWT $TOKEN" \
        "https://hub.docker.com/v2/repositories/${IMAGE_REPO}/${IMAGE_NAME}/" > /dev/null 2>&1 && \
        echo -e "${GREEN}[SUCCESS] Image deleted from Docker Hub${NC}" || \
        echo -e "${RED}[ERROR] Failed to delete image from Docker Hub${NC}"
fi

echo ""
echo -e "${GREEN}[SUCCESS] Cleanup complete!${NC}"
