#!/bin/bash

# Nextcloud Setup Helper Script
# This script helps with initial setup

set -e

echo "🚀 Nextcloud Self-Hosted Setup Helper"
echo "======================================"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    echo "   Visit: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

echo "✓ Docker is installed"

# Check if .env exists
if [ ! -f .env ]; then
    echo ""
    echo "📝 Creating .env file from template..."
    cp env.example .env
    echo "✓ Created .env file"
    echo ""
    echo "⚠️  IMPORTANT: Please edit .env file and update the passwords!"
    echo "   Run: nano .env  (or use your preferred editor)"
    echo ""
    read -p "Press Enter after you've updated .env file..."
else
    echo "✓ .env file already exists"
fi

# Check if custom-php.ini exists
if [ ! -f custom-php.ini ]; then
    echo "❌ custom-php.ini is missing!"
    exit 1
fi

echo "✓ Configuration files are ready"
echo ""

# Make scripts executable
chmod +x backup.sh restore.sh 2>/dev/null || echo "Note: Could not set script permissions (may be on Windows)"

# Ask if user wants to start Nextcloud
echo ""
read -p "Do you want to start Nextcloud now? (yes/no): " start_now

if [ "$start_now" = "yes" ]; then
    echo ""
    echo "🚀 Starting Nextcloud..."
    docker-compose up -d
    
    echo ""
    echo "⏳ Waiting for services to start (this may take a minute)..."
    sleep 10
    
    echo ""
    echo "✅ Nextcloud is starting up!"
    echo ""
    echo "📍 Access Nextcloud at:"
    echo "   http://localhost:8080"
    echo ""
    echo "📋 Next steps:"
    echo "   1. Open http://localhost:8080 in your browser"
    echo "   2. Create your admin account"
    echo "   3. Configure your domain and HTTPS (see README.md)"
    echo ""
    echo "📖 View logs: docker-compose logs -f"
    echo "🛑 Stop: docker-compose down"
else
    echo ""
    echo "📖 To start Nextcloud manually, run:"
    echo "   docker-compose up -d"
    echo ""
fi

echo ""
echo "✨ Setup complete! Check README.md for detailed documentation."

