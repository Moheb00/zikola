#!/bin/bash
# ============================================================
# push-to-dockerhub.sh
# Build both images and push them to Docker Hub
# Usage: ./push-to-dockerhub.sh <your-dockerhub-username>
# ============================================================

set -e  # stop on any error

DOCKER_USERNAME=${1:-""}

if [ -z "$DOCKER_USERNAME" ]; then
  echo "❌  Usage: ./push-to-dockerhub.sh <dockerhub-username>"
  exit 1
fi

echo "🔐  Logging in to Docker Hub..."
docker login

echo ""
echo "🏗️   Building images..."
export DOCKER_USERNAME=$DOCKER_USERNAME
docker compose build

echo ""
echo "⬆️   Pushing frontend image..."
docker push ${DOCKER_USERNAME}/zikola-frontend:latest

echo ""
echo "⬆️   Pushing backend image..."
docker push ${DOCKER_USERNAME}/zikola-backend:latest

echo ""
echo "✅  Done! Images pushed:"
echo "    → docker.io/${DOCKER_USERNAME}/zikola-frontend:latest"
echo "    → docker.io/${DOCKER_USERNAME}/zikola-backend:latest"
echo ""
echo "👉  Next step: run ./deploy-azure.sh on your Azure VM"
