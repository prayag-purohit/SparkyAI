#!/bin/bash

# Deploy Script for SparkyFitness
# Usage: ./deploy.sh

echo "⚡ Pulling latest code..."
git pull

echo "⚡ Building and Starting Containers..."
docker-compose up -d --build --remove-orphans

echo "⚡ Pruning unused images to save space..."
docker image prune -f

echo "✅ Deployment Complete!"
docker-compose ps
