# WhatsApp Automation Service - VPS Deployment Guide

A complete WhatsApp automation service that provides RESTful API endpoints for sending text and media messages through WhatsApp, with persistent session management and Docker support.

## Prerequisites

- Ubuntu/Debian VPS with root access
- Domain name pointing to your VPS IP address
- Minimum 1GB RAM, 1 CPU core, 10GB storage
- Docker and Docker Compose installed

## Quick VPS Deployment

### Step 1: Prepare Your VPS

1. **Update your system:**
   ```bash
   sudo apt update && sudo apt upgrade -y
   ```

2. **Install Docker and Docker Compose:**
   ```bash
   # Install Docker
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh
   sudo usermod -aG docker $USER
   
   # Install Docker Compose
   sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
   sudo chmod +x /usr/local/bin/docker-compose
   
   # Logout and login again to apply group changes
   ```

3. **Configure firewall:**
   ```bash
   sudo ufw allow 22      # SSH
   sudo ufw allow 80      # HTTP
   sudo ufw allow 443     # HTTPS
   sudo ufw --force enable
   ```

### Step 2: Deploy the Service

1. **Upload the service files to your VPS:**
   ```bash
   # Create directory
   mkdir -p ~/whatsapp-automation
   cd ~/whatsapp-automation
   
   # Upload all the provided files here
   ```

2. **Make scripts executable:**
   ```bash
   chmod +x deploy-vps.sh manage-vps.sh
   ```

3. **Run the automated deployment:**
   ```bash
   ./deploy-vps.sh
   ```
   
   The script will ask for:
   - **Your domain** (e.g., `whatsapp.yourdomain.com`)
   - **Your email** (for SSL certificate)
   - **API key** (or generate one automatically)
   
   The script automatically creates a `.env` file from `env.template` with your configuration.

4. **The deployment script will:**
   - Setup SSL certificates with Let's Encrypt
   - Configure nginx reverse proxy
   - Deploy the WhatsApp service with HTTPS
   - Set up automatic SSL renewal

### Step 3: Setup WhatsApp

1. **View the QR code:**
   ```bash
   ./manage-vps.sh qr
   ```

2. **Scan with WhatsApp:**
   - Open WhatsApp on your phone
   - Go to Settings → Linked Devices
   - Tap "Link a Device"
   - Scan the QR code from the terminal

3. **Verify the service is working:**
   ```bash
   ./manage-vps.sh health
   ```

## API Endpoints

The service provides the following endpoints:

### Health Check
```bash
curl https://yourdomain.com/health
```

### Send Text Message
```bash
curl -X POST \
  -H "x-api-key: YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"phone": "+1234567890", "message": "Hello World!"}' \
  https://yourdomain.com/send-message
```

### Send Media with Caption and Link
```bash
curl -X POST \
  -H "x-api-key: YOUR_API_KEY" \
  -F "phone=+1234567890" \
  -F "caption=Check this out!" \
  -F "link=https://example.com" \
  -F "file=@image.jpg" \
  https://yourdomain.com/send-media
```

### Check Service Status
```bash
curl -H "x-api-key: YOUR_API_KEY" https://yourdomain.com/status
```

## Management Commands

Use the management script for easy service control:

```bash
# Service control
./manage-vps.sh start          # Start services
./manage-vps.sh stop           # Stop services
./manage-vps.sh restart        # Restart services
./manage-vps.sh status         # Show service status

# Monitoring
./manage-vps.sh logs           # View logs
./manage-vps.sh health         # Check health
./manage-vps.sh monitor        # Real-time monitoring

# WhatsApp specific
./manage-vps.sh qr             # Show QR code (for re-authentication)
./manage-vps.sh backup         # Backup WhatsApp session
./manage-vps.sh restore        # Restore session from backup

# Maintenance
./manage-vps.sh update         # Update services
./manage-vps.sh ssl-renew      # Manually renew SSL certificates
./manage-vps.sh cleanup        # Clean up Docker resources
```

## Security Features

- **HTTPS Only**: All traffic encrypted with SSL
- **Rate Limiting**: Prevents API abuse
- **API Key Authentication**: Secure access control
- **Security Headers**: XSS protection, HSTS, etc.
- **Automatic SSL Renewal**: Certificates auto-renew
- **Non-root Container**: Enhanced security

## Troubleshooting

### Service Not Starting
```bash
# Check logs
./manage-vps.sh logs

# Check Docker status
docker system df
sudo systemctl status docker
```

### Domain Not Accessible
1. Verify DNS: `nslookup yourdomain.com`
2. Check firewall: `sudo ufw status`
3. Verify nginx: `./manage-vps.sh status`

### SSL Certificate Issues
```bash
# Check certificate status
sudo certbot certificates

# Manual renewal
sudo certbot renew --force-renewal
```

### WhatsApp Session Issues
```bash
# View QR code again
./manage-vps.sh qr

# Backup current session
./manage-vps.sh backup

# Check session files
docker exec whatsapp-automation ls -la /app/session
```

### API Not Responding
```bash
# Check service health
./manage-vps.sh health

# View detailed logs
./manage-vps.sh logs whatsapp

# Restart if needed
./manage-vps.sh restart
```

## File Structure

```
whatsapp-automation/
├── server.js                 # Main application
├── package.json              # Dependencies
├── Dockerfile                # Container configuration
├── docker-compose.vps.yml    # VPS deployment config
├── deploy-vps.sh             # Deployment script
├── manage-vps.sh             # Management script
├── nginx/
│   ├── nginx.conf            # Nginx main config
│   └── conf.d/
│       └── whatsapp.conf     # Service proxy config
├── ssl/                      # SSL certificates (auto-generated)
├── logs/                     # Application logs
└── .env                      # Environment variables
```

## Environment Configuration

The service uses these environment variables:

| Variable | Description |
|----------|-------------|
| `WHATSAPP_API_KEY` | API authentication key |
| `NODE_ENV` | Environment (production) |
| `PORT` | Internal service port (3000) |
| `DOMAIN` | Your domain name |
| `EMAIL` | Email for SSL certificates |

## Performance Notes

- **Memory Usage**: ~200-300MB per container
- **CPU Usage**: Low, spikes during message sending
- **Storage**: Session data ~10-50MB
- **Network**: Minimal bandwidth usage

## Backup Strategy

1. **Session Backup** (Important):
   ```bash
   # Create backup
   ./manage-vps.sh backup
   
   # Backups stored in: backups/YYYYMMDD_HHMMSS/
   ```

2. **Configuration Backup**:
   - Copy `.env` file
   - Copy `ssl/` directory
   - Copy any custom nginx configs

## Support

- Check service status: `./manage-vps.sh status`
- View logs: `./manage-vps.sh logs`
- Health check: `./manage-vps.sh health`
- Monitor resources: `./manage-vps.sh monitor`

## Important Notes

1. **Keep your API key secure** - it's generated during deployment
2. **Domain must point to your VPS** before running deployment
3. **WhatsApp session persists** across container restarts
4. **SSL certificates auto-renew** every 60 days
5. **Rate limits apply** to prevent abuse
6. **Regular backups recommended** for session data

---

**Need the API key?** Check your `.env` file:
```bash
cat .env | grep WHATSAPP_API_KEY
```

**Service URL format:**
- Health: `https://yourdomain.com/health`
- Send Message: `https://yourdomain.com/send-message`
- Send Media: `https://yourdomain.com/send-media`
- Status: `https://yourdomain.com/status`
