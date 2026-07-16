#!/bin/bash
set -e

echo "🚀 Starting Growsure EC2 Deployment Setup..."

# 1. Update system packages
echo "📦 Updating system packages..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y git nginx curl software-properties-common ca-certificates gnupg

# 2. Setup 2GB Swap space (Prevents memory crash on smaller EC2 instances)
if [ ! -f /swapfile ]; then
    echo "💾 Creating 2GB Swap file for memory stability..."
    sudo fallocate -l 2G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

# 3. Install Docker if not installed
if ! command -v docker &> /dev/null; then
    echo "🐳 Installing Docker & Docker Compose..."
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo systemctl enable --now docker
    sudo usermod -aG docker $USER || true
fi

# 4. Copy .env file if missing
if [ ! -f .env ]; then
    echo "⚙️ Creating default .env file..."
    cp .env.example .env
fi

# 5. Build and launch containers
echo "🔨 Building and launching Docker containers..."
sudo docker compose down --remove-orphans || true
sudo docker compose up --build -d

echo ""
echo "✅ Growsure Deployment Finished Successfully!"
echo "🌐 App is accessible at: http://$(curl -s ifconfig.me)"
echo "📄 Swagger API Docs: http://$(curl -s ifconfig.me):8081/swagger"
