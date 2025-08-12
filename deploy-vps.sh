#!/bin/bash

# WhatsApp Automation Service - VPS Deployment Script

set -e  # Exit on any error

echo "🚀 WhatsApp Automation Service - VPS Deployment"
echo "================================================"

# Configuration
DOMAIN=""
EMAIL=""
API_KEY=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        log_error "This script should not be run as root for security reasons"
        exit 1
    fi
}

# Get configuration from user
get_config() {
    echo
    log_info "Please provide the following information:"
    
    if [ -z "$DOMAIN" ]; then
        read -p "🌐 Enter your domain (e.g., whatsapp.yourdomain.com): " DOMAIN
        if [ -z "$DOMAIN" ]; then
            log_error "Domain is required"
            exit 1
        fi
    fi
    
    if [ -z "$EMAIL" ]; then
        read -p "📧 Enter your email for Let's Encrypt SSL: " EMAIL
        if [ -z "$EMAIL" ]; then
            log_error "Email is required for SSL certificate"
            exit 1
        fi
    fi
    
    if [ -z "$API_KEY" ]; then
        read -p "🔑 Enter your API key (or press Enter to generate one): " API_KEY
        if [ -z "$API_KEY" ]; then
            API_KEY=$(openssl rand -hex 32)
            log_info "Generated API key: $API_KEY"
        fi
    fi
}

# Check system requirements
check_requirements() {
    log_info "Checking system requirements..."
    
    # Check if Docker is installed
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    # Check if Docker Compose is installed
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
    
    # Check if certbot is installed
    if ! command -v certbot &> /dev/null; then
        log_warning "Certbot is not installed. Installing..."
        sudo apt-get update && sudo apt-get install -y certbot python3-certbot-nginx
    fi
    
    log_success "System requirements check passed"
}

# Setup SSL certificate
setup_ssl() {
    log_info "Setting up SSL certificate with Let's Encrypt..."
    
    # Create SSL directory
    mkdir -p ssl
    
    # Stop nginx if running
    docker-compose -f docker-compose.vps.yml stop nginx 2>/dev/null || true
    
    # Get SSL certificate
    sudo certbot certonly \
        --standalone \
        --preferred-challenges http \
        --email "$EMAIL" \
        --agree-tos \
        --no-eff-email \
        -d "$DOMAIN"
    
    # Copy certificates to our ssl directory
    sudo cp "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ssl/
    sudo cp "/etc/letsencrypt/live/$DOMAIN/privkey.pem" ssl/
    sudo chown $USER:$USER ssl/*.pem
    
    log_success "SSL certificate setup completed"
}

# Configure nginx
configure_nginx() {
    log_info "Configuring nginx for domain: $DOMAIN"
    
    # Replace domain placeholder in nginx config
    sed -i "s/your-domain.com/$DOMAIN/g" nginx/conf.d/whatsapp.conf
    
    log_success "Nginx configuration updated"
}

# Setup environment
setup_environment() {
    log_info "Setting up environment configuration..."
    
    # Create .env file from template
    if [ -f "env.template" ]; then
        cp env.template .env
        
        # Update with actual values
        sed -i "s/your-secure-api-key-here-minimum-32-characters-long/$API_KEY/g" .env
        sed -i "s/whatsapp.yourdomain.com/$DOMAIN/g" .env
        sed -i "s/your-email@domain.com/$EMAIL/g" .env
        
        log_success "Environment file created from template"
    else
        # Fallback: create .env file directly
        cat > .env << EOF
# WhatsApp Service Configuration
WHATSAPP_API_KEY=$API_KEY

# Server Configuration
NODE_ENV=production
PORT=3000
SESSION_PATH=/app/session

# Domain Configuration
DOMAIN=$DOMAIN
EMAIL=$EMAIL

# Logging Configuration
LOG_LEVEL=info
LOG_FORMAT=combined

# SSL Configuration (auto-managed by Let's Encrypt)
SSL_CERT_PATH=/etc/nginx/ssl/fullchain.pem
SSL_KEY_PATH=/etc/nginx/ssl/privkey.pem
EOF
        log_success "Environment configuration created"
    fi

    # Create logs directory
    mkdir -p logs/nginx
}

# Deploy services
deploy_services() {
    log_info "Deploying WhatsApp automation services..."
    
    # Build and start services
    docker-compose -f docker-compose.vps.yml build
    docker-compose -f docker-compose.vps.yml up -d
    
    # Wait for services to start
    log_info "Waiting for services to start..."
    sleep 30
    
    # Check if services are running
    if docker-compose -f docker-compose.vps.yml ps | grep -q "Up"; then
        log_success "Services deployed successfully"
    else
        log_error "Failed to deploy services"
        docker-compose -f docker-compose.vps.yml logs
        exit 1
    fi
}

# Setup SSL renewal
setup_ssl_renewal() {
    log_info "Setting up SSL certificate auto-renewal..."
    
    # Create renewal script
    cat > renew-ssl.sh << 'EOF'
#!/bin/bash
certbot renew --quiet
if [ $? -eq 0 ]; then
    cp "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ssl/
    cp "/etc/letsencrypt/live/$DOMAIN/privkey.pem" ssl/
    chown $USER:$USER ssl/*.pem
    docker-compose -f docker-compose.vps.yml restart nginx
fi
EOF
    
    chmod +x renew-ssl.sh
    
    # Add to crontab (run twice daily)
    (crontab -l 2>/dev/null; echo "0 2,14 * * * $(pwd)/renew-ssl.sh") | crontab -
    
    log_success "SSL auto-renewal configured"
}

# Show final information
show_final_info() {
    echo
    log_success "🎉 Deployment completed successfully!"
    echo
    echo "📋 Service Information:"
    echo "  🌐 Domain: https://$DOMAIN"
    echo "  🔑 API Key: $API_KEY"
    echo "  📊 Health Check: https://$DOMAIN/health"
    echo
    echo "📱 WhatsApp Setup:"
    echo "  1. View QR code: docker-compose -f docker-compose.vps.yml logs -f whatsapp-service"
    echo "  2. Scan with WhatsApp mobile app"
    echo "  3. Test with: curl -H 'x-api-key: $API_KEY' https://$DOMAIN/status"
    echo
    echo "🔧 Management Commands:"
    echo "  📝 View logs: docker-compose -f docker-compose.vps.yml logs -f"
    echo "  🔄 Restart: docker-compose -f docker-compose.vps.yml restart"
    echo "  🛑 Stop: docker-compose -f docker-compose.vps.yml down"
    echo "  🔍 Status: docker-compose -f docker-compose.vps.yml ps"
    echo
    echo "🔐 Security Notes:"
    echo "  - Store your API key securely: $API_KEY"
    echo "  - SSL certificate will auto-renew"
    echo "  - Only HTTPS traffic is allowed"
    echo "  - Rate limiting is configured"
    echo
}

# Main execution
main() {
    check_root
    get_config
    check_requirements
    setup_environment
    configure_nginx
    setup_ssl
    deploy_services
    setup_ssl_renewal
    show_final_info
}

# Run main function
main "$@"
