#!/bin/bash

# Skulu ERP Deployment Script
# This script helps you prepare your Laravel application for hosting

echo "🚀 Skulu ERP Deployment Script"
echo "================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "artisan" ]; then
    print_error "This script must be run from the Laravel project root directory"
    exit 1
fi

print_status "Starting deployment preparation..."

# Step 1: Install/Update dependencies
print_status "Installing dependencies..."
composer install --optimize-autoloader --no-dev

if [ $? -ne 0 ]; then
    print_error "Failed to install dependencies"
    exit 1
fi

# Step 2: Clear and cache configurations
print_status "Optimizing Laravel..."
php artisan config:clear
php artisan config:cache
php artisan route:clear
php artisan route:cache
php artisan view:clear
php artisan view:cache

# Step 3: Set proper permissions
print_status "Setting file permissions..."
chmod -R 755 storage/
chmod -R 755 bootstrap/cache/
chmod -R 755 public/

# Step 4: Create deployment package
print_status "Creating deployment package..."
DEPLOY_DIR="skulu-erp-deploy"
mkdir -p $DEPLOY_DIR

# Copy necessary files
cp -r app $DEPLOY_DIR/
cp -r bootstrap $DEPLOY_DIR/
cp -r config $DEPLOY_DIR/
cp -r database $DEPLOY_DIR/
cp -r lang $DEPLOY_DIR/
cp -r public $DEPLOY_DIR/
cp -r resources $DEPLOY_DIR/
cp -r routes $DEPLOY_DIR/
cp -r storage $DEPLOY_DIR/
cp -r vendor $DEPLOY_DIR/
cp .env.example $DEPLOY_DIR/
cp artisan $DEPLOY_DIR/
cp composer.json $DEPLOY_DIR/
cp composer.lock $DEPLOY_DIR/

# Create deployment instructions
cat > $DEPLOY_DIR/DEPLOYMENT_INSTRUCTIONS.md << 'EOF'
# Skulu ERP Deployment Instructions

## After uploading to your server:

1. **Rename .env.example to .env**
   ```bash
   mv .env.example .env
   ```

2. **Edit .env file with your database credentials**
   ```bash
   nano .env
   ```

3. **Generate application key**
   ```bash
   php artisan key:generate
   ```

4. **Run database migrations**
   ```bash
   php artisan migrate
   ```

5. **Seed the database**
   ```bash
   php artisan db:seed
   ```

6. **Set proper permissions**
   ```bash
   chmod -R 755 storage/
   chmod -R 755 bootstrap/cache/
   ```

7. **Configure your web server to point to the public/ directory**

## Default Login Credentials:
- **Super Admin**: cj@cj.com / cj
- **Admin**: admin@admin.com / cj
- **Teacher**: teacher@teacher.com / cj
- **Student**: student@student.com / cj
- **Parent**: parent@parent.com / cj
- **Accountant**: accountant@accountant.com / cj

## Important Security Notes:
- Change default passwords immediately
- Set APP_ENV=production in .env
- Set APP_DEBUG=false in .env
- Enable HTTPS/SSL
- Set up regular backups
EOF

# Create ZIP file
print_status "Creating ZIP archive..."
zip -r skulu-erp-deploy.zip $DEPLOY_DIR/

# Clean up
rm -rf $DEPLOY_DIR

print_status "Deployment package created: skulu-erp-deploy.zip"
print_status "Upload this ZIP file to your hosting provider"
print_status "See DEPLOYMENT_INSTRUCTIONS.md for next steps"

echo ""
echo "🎉 Deployment preparation complete!"
echo ""
echo "Next steps:"
echo "1. Upload skulu-erp-deploy.zip to your hosting provider"
echo "2. Extract the ZIP file on your server"
echo "3. Follow the deployment instructions"
echo "4. Configure your domain and SSL certificate"
echo ""
echo "For detailed hosting instructions, see HOSTING_GUIDE.md" 