# Kubernetes & Docker Project

A simple Flask web app containerized with Docker and deployed on Kubernetes with 3 replicas.

## What's Inside

| File | Purpose |
|------|---------|
| `hello.py` | Flask web server (returns "Hello from my container!" on port 8080) |
| `requirements.txt` | Python dependencies (Flask 3.0.0) |
| `Dockerfile` | Docker image configuration (Python 3.11-slim base image) |
| `k8s/deployment.yaml` | Kubernetes deployment (3 replicas) + Service (ClusterIP on port 80) |

## Quick Start

### 1. Run Locally
```bash
pip install -r requirements.txt
python hello.py
# Visit http://localhost:8080
```

### 2. Run in Docker
```bash
docker build -t aurnabdas/hello-app:1.0 .
docker run -p 8080:8080 aurnabdas/hello-app:1.0
# Visit http://localhost:8080
```

### 3. Deploy to Kubernetes
```bash
# First, push image to registry
docker push aurnabdas/hello-app:1.0

# Deploy
kubectl apply -f k8s/deployment.yaml

# Check status
kubectl get deployments
kubectl get pods

# Access the app
kubectl port-forward svc/hello-svc 8080:80
# Visit http://localhost:8080
```

## Cleanup

### Remove Everything
```bash
# Simple cleanup (manual Docker Hub deletion)
./cleanup.sh

# Advanced cleanup (auto delete from Docker Hub)
./cleanup-advanced.sh <docker-username> <docker-password>
```

The scripts will:
1. Delete Kubernetes pods and services
2. Remove local Docker image
3. Optionally remove image from Docker registry

## Key Configuration Details

- **Docker**: Builds lightweight image using python:3.11-slim, exposes port 8080
- **Kubernetes Deployment**: 3 replicas, resource requests (100m CPU / 128Mi RAM), limits (250m CPU / 256Mi RAM)
- **Kubernetes Service**: ClusterIP type, routes port 80 to container port 8080
