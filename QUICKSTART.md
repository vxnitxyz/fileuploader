# Quick Start Guide

Get Nextcloud running in 5 minutes!

## 1. Prerequisites

- Docker and Docker Compose installed
- 2GB+ RAM, 20GB+ disk space

## 2. Setup

```bash
# Clone/download this repository
cd nextcloud-self-hosted

# Copy environment file
cp env.example .env

# Edit .env and change passwords
nano .env  # or use any text editor

# Start Nextcloud
docker-compose up -d
```

## 3. Access

Open `http://localhost:8080` in your browser and create your admin account.

## 4. HTTPS Setup (Optional but Recommended)

See `README.md` for detailed instructions on setting up:
- Nginx reverse proxy
- Let's Encrypt SSL certificates
- Domain configuration

## 5. Backup

```bash
# Make scripts executable (Linux/Mac)
chmod +x backup.sh restore.sh

# Run backup
./backup.sh
```

## Common Commands

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Update Nextcloud
docker-compose pull
docker-compose up -d
```

## Need Help?

See `README.md` for comprehensive documentation including:
- Unlimited storage configuration
- Reverse proxy setup
- Backup strategies
- Troubleshooting

