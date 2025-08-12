#!/bin/bash

# WhatsApp Automation Service - VPS Management Script

COMPOSE_FILE="docker-compose.vps.yml"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}ℹ️  $1${NC}"; }
log_success() { echo -e "${GREEN}✅ $1${NC}"; }
log_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
log_error() { echo -e "${RED}❌ $1${NC}"; }

show_help() {
    echo "WhatsApp Automation Service - VPS Management"
    echo "Usage: $0 [COMMAND]"
    echo
    echo "Commands:"
    echo "  start         Start all services"
    echo "  stop          Stop all services"
    echo "  restart       Restart all services"
    echo "  status        Show service status"
    echo "  logs          Show service logs"
    echo "  qr            Show WhatsApp QR code"
    echo "  health        Check service health"
    echo "  update        Update and restart services"
    echo "  backup        Backup session data"
    echo "  restore       Restore session data from backup"
    echo "  ssl-renew     Renew SSL certificates"
    echo "  monitor       Real-time service monitoring"
    echo "  cleanup       Clean up unused Docker resources"
    echo "  help          Show this help message"
}

start_services() {
    log_info "Starting WhatsApp automation services..."
    docker-compose -f $COMPOSE_FILE up -d
    log_success "Services started"
    sleep 5
    show_status
}

stop_services() {
    log_info "Stopping WhatsApp automation services..."
    docker-compose -f $COMPOSE_FILE down
    log_success "Services stopped"
}

restart_services() {
    log_info "Restarting WhatsApp automation services..."
    docker-compose -f $COMPOSE_FILE restart
    log_success "Services restarted"
    sleep 5
    show_status
}

show_status() {
    log_info "Service Status:"
    docker-compose -f $COMPOSE_FILE ps
    echo
    
    # Check if WhatsApp service is healthy
    if docker-compose -f $COMPOSE_FILE ps | grep -q "whatsapp-automation.*Up.*healthy"; then
        log_success "WhatsApp service is healthy"
    else
        log_warning "WhatsApp service may not be ready"
    fi
    
    # Check if nginx is running
    if docker-compose -f $COMPOSE_FILE ps | grep -q "whatsapp-nginx.*Up"; then
        log_success "Nginx proxy is running"
    else
        log_warning "Nginx proxy is not running"
    fi
}

show_logs() {
    if [ "$2" = "whatsapp" ]; then
        log_info "Showing WhatsApp service logs..."
        docker-compose -f $COMPOSE_FILE logs -f whatsapp-service
    elif [ "$2" = "nginx" ]; then
        log_info "Showing Nginx logs..."
        docker-compose -f $COMPOSE_FILE logs -f nginx
    else
        log_info "Showing all service logs..."
        docker-compose -f $COMPOSE_FILE logs -f
    fi
}

show_qr() {
    log_info "WhatsApp QR Code (scan with your phone):"
    docker-compose -f $COMPOSE_FILE logs whatsapp-service | grep -A 20 "QR Code Generated" | tail -20
}

check_health() {
    log_info "Checking service health..."
    
    # Get domain from .env file
    DOMAIN=$(grep DOMAIN= .env 2>/dev/null | cut -d'=' -f2 || echo "localhost")
    
    # Check health endpoint
    if curl -s -f "https://$DOMAIN/health" > /dev/null; then
        log_success "Service is healthy and accessible"
        curl -s "https://$DOMAIN/health" | jq . 2>/dev/null || curl -s "https://$DOMAIN/health"
    else
        log_error "Service health check failed"
        log_info "Trying local health check..."
        if docker exec whatsapp-automation curl -s -f "http://localhost:3000/health" > /dev/null; then
            log_warning "Service is healthy locally but not accessible externally"
            log_info "Check nginx configuration and SSL certificates"
        else
            log_error "Service is not responding locally"
        fi
    fi
}

update_services() {
    log_info "Updating services..."
    
    # Pull latest images
    docker-compose -f $COMPOSE_FILE pull
    
    # Rebuild custom images
    docker-compose -f $COMPOSE_FILE build --pull
    
    # Restart services
    docker-compose -f $COMPOSE_FILE up -d
    
    log_success "Services updated and restarted"
    sleep 10
    show_status
}

backup_session() {
    log_info "Backing up WhatsApp session..."
    
    BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # Backup session volume
    docker run --rm -v whatsapp_session:/data -v "$(pwd)/$BACKUP_DIR":/backup alpine tar czf /backup/session.tar.gz -C /data .
    
    # Backup environment config
    cp .env "$BACKUP_DIR/" 2>/dev/null || true
    
    log_success "Session backed up to: $BACKUP_DIR"
}

restore_session() {
    if [ -z "$2" ]; then
        log_error "Please specify backup directory: $0 restore /path/to/backup"
        return 1
    fi
    
    BACKUP_PATH="$2"
    
    if [ ! -f "$BACKUP_PATH/session.tar.gz" ]; then
        log_error "Backup file not found: $BACKUP_PATH/session.tar.gz"
        return 1
    fi
    
    log_info "Restoring WhatsApp session from: $BACKUP_PATH"
    
    # Stop services
    docker-compose -f $COMPOSE_FILE down
    
    # Restore session
    docker run --rm -v whatsapp_session:/data -v "$BACKUP_PATH":/backup alpine tar xzf /backup/session.tar.gz -C /data
    
    # Start services
    docker-compose -f $COMPOSE_FILE up -d
    
    log_success "Session restored and services restarted"
}

renew_ssl() {
    log_info "Renewing SSL certificates..."
    
    # Get domain from .env
    DOMAIN=$(grep DOMAIN= .env 2>/dev/null | cut -d'=' -f2)
    
    if [ -z "$DOMAIN" ]; then
        log_error "Domain not found in .env file"
        return 1
    fi
    
    # Stop nginx temporarily
    docker-compose -f $COMPOSE_FILE stop nginx
    
    # Renew certificate
    sudo certbot renew --standalone
    
    # Copy new certificates
    sudo cp "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ssl/
    sudo cp "/etc/letsencrypt/live/$DOMAIN/privkey.pem" ssl/
    sudo chown $USER:$USER ssl/*.pem
    
    # Restart nginx
    docker-compose -f $COMPOSE_FILE start nginx
    
    log_success "SSL certificates renewed"
}

monitor_services() {
    log_info "Starting real-time monitoring (Press Ctrl+C to exit)..."
    
    while true; do
        clear
        echo "WhatsApp Automation Service - Real-time Monitor"
        echo "=============================================="
        date
        echo
        
        # Service status
        echo "📊 Service Status:"
        docker-compose -f $COMPOSE_FILE ps
        echo
        
        # Resource usage
        echo "💻 Resource Usage:"
        docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}" $(docker-compose -f $COMPOSE_FILE ps -q)
        echo
        
        # Recent logs
        echo "📝 Recent Logs (last 5 lines):"
        docker-compose -f $COMPOSE_FILE logs --tail=5 whatsapp-service | tail -5
        
        sleep 5
    done
}

cleanup_docker() {
    log_info "Cleaning up unused Docker resources..."
    
    # Remove stopped containers
    docker container prune -f
    
    # Remove unused images
    docker image prune -f
    
    # Remove unused volumes (be careful!)
    read -p "⚠️  Remove unused volumes? This may delete data! (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        docker volume prune -f
    fi
    
    # Remove unused networks
    docker network prune -f
    
    log_success "Docker cleanup completed"
}

# Main command handler
case "$1" in
    start)
        start_services
        ;;
    stop)
        stop_services
        ;;
    restart)
        restart_services
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs "$@"
        ;;
    qr)
        show_qr
        ;;
    health)
        check_health
        ;;
    update)
        update_services
        ;;
    backup)
        backup_session
        ;;
    restore)
        restore_session "$@"
        ;;
    ssl-renew)
        renew_ssl
        ;;
    monitor)
        monitor_services
        ;;
    cleanup)
        cleanup_docker
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        log_error "Unknown command: $1"
        echo
        show_help
        exit 1
        ;;
esac
