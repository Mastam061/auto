#!/bin/bash

# Wayback Machine Downloader - Quick Installation Script
# For Ubuntu 24.04 LTS

set -e

echo "========================================"
echo "Wayback Machine Downloader Installer"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    print_error "Please run as root or with sudo"
    exit 1
fi

# Step 1: Update System
print_info "Updating system packages..."
apt update && apt upgrade -y
print_success "System updated"

# Step 2: Install Apache2
print_info "Installing Apache2 web server..."
apt install apache2 -y
systemctl start apache2
systemctl enable apache2
print_success "Apache2 installed and started"

# Step 3: Configure Firewall
print_info "Configuring firewall..."
ufw allow 'Apache'
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
print_success "Firewall configured"

# Step 4: Install Node.js
print_info "Installing Node.js..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs
print_success "Node.js installed"

# Step 5: Install Python
print_info "Installing Python and pip..."
apt install python3 python3-pip python3-venv -y
print_success "Python installed"

# Step 6: Install System Tools
print_info "Installing system tools..."
apt install git wget curl unzip -y
print_success "System tools installed"

# Step 7: Create Project Directory
print_info "Creating project directory..."
mkdir -p /var/www/wayback-downloader
cd /var/www/wayback-downloader
mkdir -p downloads backend frontend
print_success "Project directory created"

# Step 8: Setup Backend
print_info "Setting up backend..."
cd /var/www/wayback-downloader/backend

# Create virtual environment
python3 -m venv venv

# Install Python packages using full path
./venv/bin/pip install flask waybackpack requests beautifulsoup4

print_success "Backend setup completed"

# Step 9: Setup Frontend
print_info "Setting up frontend..."
cd /var/www/wayback-downloader/frontend

# Initialize Next.js project
# Note: This assumes the files are already in place
# If not, you'll need to copy them first

print_info "Please copy the frontend files to /var/www/wayback-downloader/frontend/"
print_info "Then run: npm install && npm run build"

# Step 10: Setup Services
print_info "Setting up systemd services..."
cd /var/www/wayback-downloader

# Copy service files (assuming they exist)
if [ -f "systemd/wayback-backend.service" ]; then
    cp systemd/wayback-backend.service /etc/systemd/system/
    systemctl daemon-reload
    systemctl start wayback-backend
    systemctl enable wayback-backend
    print_success "Backend service started"
else
    print_info "Backend service file not found, skipping..."
fi

if [ -f "systemd/wayback-frontend.service" ]; then
    cp systemd/wayback-frontend.service /etc/systemd/system/
    systemctl daemon-reload
    systemctl start wayback-frontend
    systemctl enable wayback-frontend
    print_success "Frontend service started"
else
    print_info "Frontend service file not found, skipping..."
fi

# Step 11: Setup Apache2
print_info "Setting up Apache2 configuration..."
if [ -f "apache2/wayback-downloader.conf" ]; then
    cp apache2/wayback-downloader.conf /etc/apache2/sites-available/
    a2ensite wayback-downloader.conf
    a2enmod proxy proxy_http proxy_wstunnel rewrite
    systemctl restart apache2
    print_success "Apache2 configured"
else
    print_info "Apache2 configuration file not found, skipping..."
fi

# Step 12: Set Permissions
print_info "Setting permissions..."
chown -R www-data:www-data /var/www/wayback-downloader
chmod -R 755 /var/www/wayback-downloader
print_success "Permissions set"

# Step 13: Final Instructions
echo ""
echo "========================================"
echo -e "${GREEN}Installation Complete!${NC}"
echo "========================================"
echo ""
echo "Next Steps:"
echo "1. Copy all project files to /var/www/wayback-downloader/"
echo "2. Update Apache2 configuration with your domain/IP"
echo "3. Install frontend dependencies:"
echo "   cd /var/www/wayback-downloader/frontend"
echo "   npm install"
echo "   npm run build"
echo ""
echo "4. Restart services:"
echo "   sudo systemctl restart wayback-backend"
echo "   sudo systemctl restart wayback-frontend"
echo "   sudo systemctl restart apache2"
echo ""
echo "5. Check service status:"
echo "   sudo systemctl status wayback-backend"
echo "   sudo systemctl status wayback-frontend"
echo "   sudo systemctl status apache2"
echo ""
echo "6. Access the application at:"
echo "   http://your-server-ip or http://your-domain.com"
echo ""
echo "For detailed instructions, see INSTALLATION_GUIDE.md"
echo ""