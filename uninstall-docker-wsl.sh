#!/bin/bash
# Uninstall Docker from WSL

echo "=== Uninstalling Docker from WSL ==="

# Stop Docker service
echo "Stopping Docker service..."
sudo systemctl stop docker 2>/dev/null || true
sudo service docker stop 2>/dev/null || true

# Remove Docker packages
echo "Removing Docker packages..."
sudo apt-get remove -y docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc 2>/dev/null || true
sudo apt-get purge -y docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc 2>/dev/null || true

# Remove Docker data
echo "Removing Docker data..."
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd

# Remove Docker Compose
echo "Removing Docker Compose..."
sudo rm -f /usr/local/bin/docker-compose
sudo rm -f /usr/bin/docker-compose

# Clean up
echo "Cleaning up..."
sudo apt-get autoremove -y
sudo apt-get autoclean -y

echo ""
echo "=== Docker Uninstallation Complete ==="
echo "Verify with: docker --version"
echo "(Should show: command not found)"



