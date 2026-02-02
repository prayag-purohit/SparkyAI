#!/bin/bash

# SparkyFitness VM Setup Script (GCP Free Tier Optimization)
# Run this on your fresh e2-micro instance

echo "--- Installing Docker & Compose ---"
sudo apt-get update
sudo apt-get install -y docker.io docker-compose
sudo systemctl enable --now docker
sudo usermod -aG docker $USER

echo "--- Creating Swap File (Required for 1GB RAM) ---"
# e2-micro only has 1GB RAM. We need swap to prevent out-of-memory crashes.
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

echo "--- Setup Complete ---"
echo "Log out and log back in to use docker without sudo."
