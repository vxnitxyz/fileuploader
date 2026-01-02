# Self-Hosted Nextcloud - Unlimited File Storage & Sharing

A production-ready, self-hosted file sharing and storage solution using Nextcloud. This setup provides **unlimited upload sizes**, **unlimited storage capacity**, and **permanent hosting** on your own server—no restrictions, no vendor lock-in.

## 🌟 Features

- ✅ **Unlimited File Uploads** - No file size restrictions
- ✅ **Unlimited Storage** - Limited only by your server's disk space
- ✅ **Permanent Storage** - Files live forever unless you delete them
- ✅ **User Accounts & Sharing** - Create users, share files/folders, generate public/password-protected links
- ✅ **File Previews** - Images, PDFs, videos with built-in viewers
- ✅ **Mobile-Friendly** - Native iOS/Android apps available
- ✅ **Security** - HTTPS support, authentication, optional 2FA
- ✅ **One-Click Deploy** - Docker Compose setup with PostgreSQL and Redis
- ✅ **Easy Scaling** - Mount external storage volumes for unlimited growth

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose installed ([Install Docker](https://docs.docker.com/get-docker/))
- At least 2GB RAM and 20GB free disk space (more for production)
- Domain name (optional, for HTTPS) or IP address

### Installation

1. **Clone or download this repository:**
   ```bash
   git clone <your-repo-url>
   cd nextcloud-self-hosted
   ```

2. **Configure environment variables:**
   ```bash
   cp env.example .env
   ```
   Edit `.env` and update:
   - `POSTGRES_PASSWORD` - Strong password for database
   - `REDIS_PASSWORD` - Password for Redis
   - `NEXTCLOUD_TRUSTED_DOMAINS` - Your domain or IP
   - `OVERWRITEHOST` - Your domain (if using reverse proxy)

3. **Start Nextcloud:**
   ```bash
   docker-compose up -d
   ```

4. **Access Nextcloud:**
   - Open `http://localhost:8080` in your browser
   - Create your admin account on first visit
   - Start uploading files!

## 📖 Detailed Setup Guide

### Step 1: Environment Configuration

The `.env` file contains all configuration. Key settings:

```bash
# Database
POSTGRES_DB=nextcloud
POSTGRES_USER=nextcloud
POSTGRES_PASSWORD=your-strong-password-here

# Redis (caching)
REDIS_PASSWORD=your-redis-password-here

# Nextcloud
NEXTCLOUD_PORT=8080
NEXTCLOUD_TRUSTED_DOMAINS=yourdomain.com
```

### Step 2: Unlimited Upload Configuration

Unlimited uploads are **already configured** via `custom-php.ini`:

- `upload_max_filesize = 0` (unlimited)
- `post_max_size = 0` (unlimited)
- `max_execution_time = 3600` (1 hour)
- `memory_limit = 512M`

This configuration is automatically applied when you start the containers.

**To verify or modify:**
1. Check `custom-php.ini` file
2. After changes, restart: `docker-compose restart nextcloud`

### Step 3: Adding Storage (Unlimited Growth)

Nextcloud can use external storage volumes. Here are options:

#### Option A: Mount Additional Volumes in Docker Compose

Edit `docker-compose.yml` and uncomment/add volume mounts:

```yaml
volumes:
  - nextcloud_files:/var/www/html/data
  - /mnt/external-storage1:/mnt/storage1:ro  # Read-only mount
  - /mnt/external-storage2:/mnt/storage2:rw  # Read-write mount
```

Then in Nextcloud admin panel:
- Go to **Settings → Administration → External Storage**
- Add storage type (e.g., "Local" if mounted locally)
- Set mount point to `/mnt/storage1` or `/mnt/storage2`

#### Option B: Use Cheap Block Storage (Hetzner, DigitalOcean, etc.)

**Hetzner Example:**
1. Create a volume in Hetzner Cloud
2. Attach to your server: `hcloud volume attach <volume-id> <server-id>`
3. Format and mount:
   ```bash
   mkfs.ext4 /dev/sdb
   mkdir -p /mnt/nextcloud-storage
   mount /dev/sdb /mnt/nextcloud-storage
   ```
4. Add to `/etc/fstab` for auto-mount on reboot:
   ```
   /dev/sdb /mnt/nextcloud-storage ext4 defaults 0 2
   ```
5. Mount in `docker-compose.yml`:
   ```yaml
   volumes:
     - /mnt/nextcloud-storage:/mnt/external-storage
   ```

**DigitalOcean Example:**
```bash
# Create and attach volume
doctl compute volume create nextcloud-data --size 100Gi --region nyc1
doctl compute volume attach nextcloud-data <droplet-id>

# Format and mount (volume will appear as /dev/disk/by-id/...)
mkfs.ext4 /dev/disk/by-id/scsi-0DO_Volume_nextcloud-data
mkdir -p /mnt/nextcloud-storage
mount /dev/disk/by-id/scsi-0DO_Volume_nextcloud-data /mnt/nextcloud-storage
```

#### Option C: Use External Storage Apps

Enable external storage apps in Nextcloud:
- Go to **Apps → Enabled apps**
- Enable **"External storage support"**
- Configure S3, SFTP, WebDAV, Google Drive, Dropbox, etc.

### Step 4: HTTPS Setup (Reverse Proxy)

#### Option A: Nginx (Recommended)

1. **Install Nginx** (if not installed):
   ```bash
   sudo apt update
   sudo apt install nginx
   ```

2. **Copy configuration:**
   ```bash
   sudo cp nginx.conf.example /etc/nginx/sites-available/nextcloud
   sudo nano /etc/nginx/sites-available/nextcloud
   ```
   Update `yourdomain.com` to your actual domain.

3. **Enable site:**
   ```bash
   sudo ln -s /etc/nginx/sites-available/nextcloud /etc/nginx/sites-enabled/
   sudo nginx -t  # Test configuration
   sudo systemctl reload nginx
   ```

4. **Get SSL Certificate (Let's Encrypt):**
   ```bash
   sudo apt install certbot python3-certbot-nginx
   sudo certbot --nginx -d yourdomain.com
   ```

5. **Update `.env` for reverse proxy:**
   ```bash
   OVERWRITEHOST=yourdomain.com
   OVERWRITEPROTOCOL=https
   TRUSTED_PROXIES=172.17.0.1  # Or your Nginx server IP
   ```

6. **Restart Nextcloud:**
   ```bash
   docker-compose restart nextcloud
   ```

#### Option B: Traefik

See `traefik.yml.example` for Traefik configuration. Update your `docker-compose.yml` with Traefik labels (example in comments).

### Step 5: Enable Two-Factor Authentication (2FA)

1. In Nextcloud, go to **Settings → Security**
2. Enable **"Two-factor authentication"**
3. Install a 2FA app (Google Authenticator, Authy, etc.)
4. Scan QR code to set up

## 💾 Backup & Restore

### Automated Backups

Use the included backup script:

```bash
chmod +x backup.sh
./backup.sh [destination-path]  # Default: ./backups
```

This creates a compressed backup containing:
- All Nextcloud files and data
- PostgreSQL database dump
- Redis data (optional)
- Backup metadata

### Manual Backup

```bash
# Backup files
docker run --rm --volumes-from nextcloud-app -v $(pwd)/backup:/backup alpine tar czf /backup/files.tar.gz -C /var/www/html data

# Backup database
docker exec nextcloud-postgres pg_dump -U nextcloud nextcloud | gzip > database.sql.gz
```

### Restore from Backup

```bash
chmod +x restore.sh
./restore.sh backups/nextcloud_backup_YYYYMMDD_HHMMSS.tar.gz
```

**Important:** Restore will stop services, restore data, and restart. Make sure you have a current backup before restoring!

### Automated Backup Schedule (Cron)

Add to crontab for daily backups:

```bash
crontab -e
```

Add line (runs daily at 2 AM):
```
0 2 * * * cd /path/to/nextcloud-self-hosted && ./backup.sh /mnt/backup-storage
```

### Backup to Remote Storage

**Option 1: rsync to another server**
```bash
rsync -avz ./backups/ user@backup-server:/path/to/backups/
```

**Option 2: Use rclone for cloud storage**
```bash
rclone sync ./backups/ remote:nextcloud-backups/
```

**Option 3: S3/Backblaze B2**
Enable external storage in Nextcloud and use S3-compatible storage for backups.

## 🔧 Advanced Configuration

### Performance Optimization

1. **Enable Redis for better caching** (already configured in docker-compose.yml)
2. **Enable OPcache** (already in custom-php.ini)
3. **Use external storage** for frequently accessed files
4. **Configure PHP-FPM** pools for high traffic

### Security Hardening

1. **Change all default passwords** in `.env`
2. **Enable HTTPS** (see Step 4)
3. **Set up firewall:**
   ```bash
   sudo ufw allow 22/tcp   # SSH
   sudo ufw allow 80/tcp   # HTTP (for Let's Encrypt)
   sudo ufw allow 443/tcp  # HTTPS
   sudo ufw enable
   ```
4. **Enable 2FA** for admin accounts
5. **Regular updates:**
   ```bash
   docker-compose pull
   docker-compose up -d
   ```

### Troubleshooting

**Issue: Upload fails for large files**
- Check `custom-php.ini` - ensure `upload_max_filesize` and `post_max_size` are 0
- Restart: `docker-compose restart nextcloud`
- Check Nginx `client_max_body_size` if using reverse proxy

**Issue: Can't access Nextcloud after reverse proxy setup**
- Verify `TRUSTED_PROXIES` in `.env` matches your proxy IP
- Check `OVERWRITEHOST` matches your domain
- Restart: `docker-compose restart nextcloud`

**Issue: Low storage warnings**
- Add external storage volumes (see Step 3)
- Clean up old files: Settings → Administration → Storage & database

**Issue: Slow performance**
- Ensure Redis is running: `docker-compose ps redis`
- Check disk I/O and CPU usage
- Consider upgrading server resources

**View logs:**
```bash
docker-compose logs -f nextcloud
docker-compose logs -f postgres
docker-compose logs -f redis
```

## 📱 Mobile Apps

Nextcloud has official mobile apps:
- **iOS:** [App Store](https://apps.apple.com/app/nextcloud/id1125420102)
- **Android:** [Google Play](https://play.google.com/store/apps/details?id=com.nextcloud.client)

Configure your server URL as: `https://yourdomain.com` (or `http://your-ip:8080` if no HTTPS)

## 🔄 Updates

To update Nextcloud to the latest version:

```bash
docker-compose pull
docker-compose up -d
```

Nextcloud will automatically run migrations on next access.

## 📊 Monitoring & Maintenance

**Check service status:**
```bash
docker-compose ps
```

**View resource usage:**
```bash
docker stats
```

**Update maintenance:**
```bash
docker-compose exec nextcloud occ maintenance:mode --on
docker-compose pull && docker-compose up -d
docker-compose exec nextcloud occ maintenance:mode --off
```

## 🎯 Making It Truly Unlimited

### Strategy 1: Cheap Block Storage
- Use Hetzner volumes (~€0.04/GB/month)
- Use DigitalOcean volumes (~$0.10/GB/month)
- Attach multiple volumes and mount them
- Configure Nextcloud to use all mounted volumes

### Strategy 2: Distributed Storage
- Set up multiple Nextcloud instances with shared external storage
- Use object storage (S3-compatible) as primary storage
- Use local storage as cache

### Strategy 3: Auto-Backups
- Automated daily backups to secondary drive
- Weekly backups to remote server/cloud
- Monthly archives to cold storage

**Example backup rotation:**
```bash
# Daily: Keep 7 days
# Weekly: Keep 4 weeks
# Monthly: Keep 12 months
```

## 📝 License

This setup uses Nextcloud, which is licensed under AGPL-3.0. This repository contains configuration files and is provided as-is.

## 🆘 Support

- **Nextcloud Documentation:** https://docs.nextcloud.com/
- **Nextcloud Forums:** https://help.nextcloud.com/
- **Docker Documentation:** https://docs.docker.com/

## 🙏 Credits

Built with:
- [Nextcloud](https://nextcloud.com/) - File sharing and collaboration platform
- [PostgreSQL](https://www.postgresql.org/) - Reliable database
- [Redis](https://redis.io/) - Fast caching layer
- [Docker](https://www.docker.com/) - Containerization

---

**Ready to deploy?** Just run `docker-compose up -d` and you're good to go! 🚀

