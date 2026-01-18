#!/bin/bash
# Install Docker Engine and Docker Compose in WSL/Linux
# This script sets up Docker CLI that's accessible system-wide

set -e

echo "=== Installing Docker Engine in Linux/WSL ==="

# Update package index
echo "Updating package index..."
sudo apt-get update

# Install prerequisites
echo "Installing prerequisites..."
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker's official GPG key
echo "Adding Docker's GPG key..."
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Set up the repository
echo "Setting up Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Update package index again
sudo apt-get update

# Install Docker Engine
echo "Installing Docker Engine..."
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Install Docker Compose standalone (for compatibility)
echo "Installing Docker Compose standalone..."
DOCKER_COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep 'tag_name' | cut -d\" -f4)
sudo curl -L "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Add current user to docker group (so you don't need sudo)
echo "Adding user to docker group..."
sudo usermod -aG docker $USER

# Start and enable Docker service
echo "Starting Docker service..."
sudo service docker start || sudo systemctl start docker 2>/dev/null || true

# Create symlinks to ensure Docker is in PATH
echo "Creating symlinks for system-wide access..."
sudo ln -sf /usr/bin/docker /usr/local/bin/docker 2>/dev/null || true
sudo ln -sf /usr/local/bin/docker-compose /usr/local/bin/docker-compose 2>/dev/null || true

# Add to PATH in bashrc if not already there
if ! grep -q "/usr/local/bin" ~/.bashrc; then
    echo 'export PATH="/usr/local/bin:$PATH"' >> ~/.bashrc
fi

if ! grep -q "/usr/bin" ~/.bashrc; then
    echo 'export PATH="/usr/bin:$PATH"' >> ~/.bashrc
fi

# Verify installation
echo ""
echo "=== Verifying Installation ==="
docker --version
docker-compose --version

echo ""
echo "=== Installation Complete ==="
echo ""
echo "IMPORTANT: You need to log out and log back in (or restart WSL) for group changes to take effect."
echo "After that, you can use 'docker' and 'docker-compose' without 'sudo'."
echo ""
echo "To restart WSL from PowerShell:"
echo "  wsl --shutdown"
echo "  wsl"
echo ""
echo "Or just close and reopen your WSL terminal."

