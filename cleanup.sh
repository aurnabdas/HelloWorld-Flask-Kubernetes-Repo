#!/bin/bash

# Cleanup script - removes everything deployed
# Usage: ./cleanup.sh

set -e

echo "Starting cleanup..."

# Step 1: Remove Kubernetes resources
echo "[1] Removing Kubernetes deployment and service..."
kubectl delete -f k8s/deployment.yaml || echo "[WARN] Kubernetes resources not found (skipping)"

# Wait for pods to terminate
echo "[INFO] Waiting for pods to terminate..."
sleep 5

# Step 2: Remove local Docker image
echo "[2] Removing local Docker image..."
docker rmi aurnabdas/hello-app:1.0 || echo "[WARN] Local Docker image not found (skipping)"

# Step 3: Remove image from Docker registry
echo "[3] Removing image from Docker registry..."
echo "   Note: Docker registry deletion requires manual steps or registry API access"
echo "   To delete from Docker Hub:"
echo "   1. Visit: https://hub.docker.com/r/aurnabdas/hello-app"
echo "   2. Settings -> Delete Repository"
echo "   OR use Docker API (requires authentication):"
echo "   curl -X DELETE -H \"Authorization: Bearer <token>\" https://hub.docker.com/v2/repositories/aurnabdas/hello-app/"

echo ""
echo "[SUCCESS] Local cleanup complete!"
echo "[TODO] Manual step: Delete the image from Docker registry if needed"
