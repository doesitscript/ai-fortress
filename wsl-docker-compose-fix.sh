#!/bin/bash
# Fix Docker Compose in WSL
# This script installs or fixes docker-compose in WSL

echo "=== Fixing Docker Compose in WSL ==="

# Check if docker-compose exists
if command -v docker-compose &> /dev/null; then
    echo "docker-compose found, checking version..."
    docker-compose --version
else
    echo "Installing docker-compose..."
    
    # Download latest docker-compose
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    
    # Make it executable
    sudo chmod +x /usr/local/bin/docker-compose
    
    # Verify installation
    docker-compose --version
fi

# Create alias for docker compose (space) to docker-compose (hyphen)
if ! grep -q "alias docker compose" ~/.bashrc 2>/dev/null; then
    echo "" >> ~/.bashrc
    echo "# Alias docker compose to docker-compose" >> ~/.bashrc
    echo "alias 'docker compose'='docker-compose'" >> ~/.bashrc
    echo "Added alias to ~/.bashrc"
fi

echo ""
echo "=== Usage ==="
echo "Use: docker-compose up"
echo "Or: docker compose up (after reloading shell or running: source ~/.bashrc)"



