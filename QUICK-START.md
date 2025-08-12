# 🚀 WhatsApp Automation - Quick Start Guide

## What's in this folder?

This package contains everything you need to deploy a WhatsApp automation service on your VPS with HTTPS and SSL certificates.

## Prerequisites ✅

- **VPS**: Ubuntu/Debian server with root access
- **Domain**: A domain pointing to your VPS IP address
- **Email**: Valid email for SSL certificates
- **Docker**: Docker and Docker Compose installed

## Quick Deployment (5 minutes)

### 1. Upload to your VPS
```bash
# Upload this entire folder to your VPS
scp -r whatsapp-vps-deployment/ user@your-vps-ip:~/
ssh user@your-vps-ip
cd whatsapp-vps-deployment
```

### 2. Run the deployment script
```bash
chmod +x deploy-vps.sh manage-vps.sh
./deploy-vps.sh
```

### 3. Follow the prompts
The script will ask for:
- **Domain**: e.g., `whatsapp.yourdomain.com`
- **Email**: e.g., `admin@yourdomain.com`
- **API Key**: Press Enter to auto-generate

### 4. Scan QR code
```bash
./manage-vps.sh qr
```
Scan with your WhatsApp mobile app.

### 5. Test the service
```bash
./manage-vps.sh health
```

## You're Done! 🎉

Your WhatsApp automation service is now running at:
- **Service URL**: `https://yourdomain.com`
- **Health Check**: `https://yourdomain.com/health`

## API Endpoints

Send this information to whoever needs to integrate with your service:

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

## Management Commands

```bash
./manage-vps.sh start     # Start service
./manage-vps.sh stop      # Stop service
./manage-vps.sh restart   # Restart service
./manage-vps.sh status    # Show status
./manage-vps.sh logs      # View logs
./manage-vps.sh health    # Check health
./manage-vps.sh qr        # Show QR code
./manage-vps.sh backup    # Backup session
```

## Important Files

- **API Key**: Found in `.env` file after deployment
- **SSL Certificates**: Auto-managed and auto-renewed
- **Session Data**: Backed up automatically in `backups/` folder

## Need Help?

Read the full documentation: `README-VPS-DEPLOYMENT.md`

## Security Notes

- Keep your API key secret
- SSL certificates auto-renew every 60 days
- Service runs on HTTPS only
- Rate limiting is enabled

---

**After deployment, share with the integration team:**
1. Your domain: `https://yourdomain.com`
2. Your API key: (found in `.env` file)
3. Available endpoints: `/send-message` and `/send-media`
