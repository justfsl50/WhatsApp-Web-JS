# WhatsApp Automation Service - VPS Deployment

[![Docker](https://img.shields.io/badge/Docker-Ready-blue?logo=docker)](https://docker.com)
[![Node.js](https://img.shields.io/badge/Node.js-18+-green?logo=node.js)](https://nodejs.org)
[![WhatsApp](https://img.shields.io/badge/WhatsApp-Web.js-25D366?logo=whatsapp)](https://github.com/pedroslopez/whatsapp-web.js)
[![SSL](https://img.shields.io/badge/SSL-Let's_Encrypt-orange)](https://letsencrypt.org)

A production-ready WhatsApp automation service with RESTful API endpoints for sending text and media messages. Features include persistent session management, HTTPS with auto-SSL, nginx reverse proxy, and Docker containerization.

## ✨ Features

- 📱 **WhatsApp Integration**: Full WhatsApp Web API using whatsapp-web.js
- 🔐 **QR Code Authentication**: One-time setup with persistent sessions
- 📨 **Text Messages**: Send text messages via REST API
- 🖼️ **Media Support**: Send images, documents with captions and links
- 🔑 **API Security**: Secure API key authentication
- 🌐 **HTTPS Ready**: Automatic SSL certificates with Let's Encrypt
- 🔄 **Nginx Proxy**: Production-grade reverse proxy with security headers
- 🐳 **Docker**: Complete containerization with Docker Compose
- 📊 **Monitoring**: Built-in health checks and management tools
- 🔄 **Session Persistence**: No QR re-scan after container restarts

## 🚀 Quick Deployment (5 minutes)

### Prerequisites

- Ubuntu/Debian VPS with root access
- Domain name pointing to your VPS IP
- Docker and Docker Compose installed

### 1. Clone and Deploy

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/whatsapp-automation-vps.git
cd whatsapp-automation-vps

# Make scripts executable
chmod +x deploy-vps.sh manage-vps.sh

# Run automated deployment
./deploy-vps.sh
```

### 2. Configure

The script will prompt for:
- **Domain**: `whatsapp.yourdomain.com`
- **Email**: `admin@yourdomain.com` (for SSL certificates)
- **API Key**: Press Enter to auto-generate

### 3. Setup WhatsApp

```bash
# View QR code
./manage-vps.sh qr

# Scan with WhatsApp mobile app
# Go to: Settings → Linked Devices → Link a Device
```

### 4. Verify Deployment

```bash
# Check service health
./manage-vps.sh health

# View service status
./manage-vps.sh status
```

## 📡 API Endpoints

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

### Health Check
```bash
curl https://yourdomain.com/health
```

### Service Status
```bash
curl -H "x-api-key: YOUR_API_KEY" https://yourdomain.com/status
```

## 🛠️ Management Commands

```bash
# Service Control
./manage-vps.sh start          # Start services
./manage-vps.sh stop           # Stop services
./manage-vps.sh restart        # Restart services
./manage-vps.sh status         # Show service status

# Monitoring
./manage-vps.sh logs           # View logs
./manage-vps.sh health         # Check health
./manage-vps.sh monitor        # Real-time monitoring

# WhatsApp
./manage-vps.sh qr             # Show QR code
./manage-vps.sh backup         # Backup session
./manage-vps.sh restore        # Restore session

# Maintenance
./manage-vps.sh update         # Update services
./manage-vps.sh ssl-renew      # Renew SSL certificates
./manage-vps.sh cleanup        # Clean Docker resources
```

## 🔧 Configuration

### Environment Variables

The service uses these environment variables (auto-configured during deployment):

| Variable | Description | Example |
|----------|-------------|---------|
| `WHATSAPP_API_KEY` | API authentication key | `abc123...` |
| `DOMAIN` | Your domain name | `whatsapp.example.com` |
| `EMAIL` | Email for SSL certificates | `admin@example.com` |
| `NODE_ENV` | Environment mode | `production` |
| `PORT` | Internal service port | `3000` |

### File Structure

```
whatsapp-automation-vps/
├── 📱 Application
│   ├── server.js              # Main WhatsApp service
│   ├── package.json           # Node.js dependencies
│   └── Dockerfile             # Container configuration
├── 🚀 Deployment
│   ├── deploy-vps.sh          # Automated deployment
│   ├── manage-vps.sh          # Management commands
│   └── docker-compose.vps.yml # Production config
├── 🌐 Nginx
│   ├── nginx.conf             # Main configuration
│   └── conf.d/whatsapp.conf   # Service proxy
├── ⚙️ Configuration
│   └── env.template           # Environment template
└── 📚 Documentation
    ├── README.md              # This file
    ├── QUICK-START.md         # Quick setup guide
    └── README-VPS-DEPLOYMENT.md # Detailed guide
```

## 🔒 Security Features

- **HTTPS Only**: Automatic SSL with Let's Encrypt
- **API Key Authentication**: Secure endpoint access
- **Rate Limiting**: Prevent API abuse
- **Security Headers**: XSS protection, HSTS, etc.
- **Non-root Container**: Enhanced security
- **Network Isolation**: Docker network separation

## 🔍 Troubleshooting

### Common Issues

**Domain not accessible:**
```bash
# Check DNS
nslookup yourdomain.com

# Check nginx
./manage-vps.sh status

# Check firewall
sudo ufw status
```

**SSL certificate issues:**
```bash
# Check certificates
sudo certbot certificates

# Manual renewal
sudo certbot renew --force-renewal
```

**WhatsApp session lost:**
```bash
# View QR code again
./manage-vps.sh qr

# Restore from backup
./manage-vps.sh restore /path/to/backup
```

**Service not responding:**
```bash
# Check logs
./manage-vps.sh logs

# Restart service
./manage-vps.sh restart

# Check resources
docker system df
```

## 📋 Integration Examples

### n8n HTTP Request Node

**Text Message:**
- Method: `POST`
- URL: `https://yourdomain.com/send-message`
- Headers: `{"x-api-key": "YOUR_API_KEY", "Content-Type": "application/json"}`
- Body: `{"phone": "{{ $json.phone }}", "message": "{{ $json.message }}"}`

**Media Message:**
- Method: `POST`
- URL: `https://yourdomain.com/send-media`
- Headers: `{"x-api-key": "YOUR_API_KEY"}`
- Body (Form-Data): `phone`, `caption`, `link`, `file`

### Webhook Integration

Perfect for:
- E-commerce order notifications
- Customer support automation
- Marketing campaigns
- Appointment reminders
- System alerts

## 📈 Performance

- **Memory**: ~200-300MB per container
- **CPU**: Low usage, spikes during sending
- **Storage**: Session data ~10-50MB
- **Concurrent**: Handles multiple requests
- **Uptime**: 99.9% with proper VPS

## 🤝 Contributing

This is a deployment package. For issues or improvements:

1. Check the troubleshooting section
2. Review logs: `./manage-vps.sh logs`
3. Ensure proper VPS configuration
4. Verify domain and SSL setup

## 📄 License

MIT License - Feel free to use in your projects.

## 🆘 Support

For deployment issues:
1. Read `README-VPS-DEPLOYMENT.md` for detailed instructions
2. Check `QUICK-START.md` for quick setup
3. Use management commands for diagnostics
4. Ensure all prerequisites are met

---

**Ready to deploy?** Run `./deploy-vps.sh` and you'll have a production WhatsApp automation service in 5 minutes! 🚀
