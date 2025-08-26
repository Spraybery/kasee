# 🚀 Skulu ERP - Hosting Guide

## **Option 1: Shared Hosting (Recommended for Small Schools)**

### **Best Providers:**
- **Hostinger** - Starting at $2.99/month
- **A2 Hosting** - Starting at $3.92/month  
- **Bluehost** - Starting at $3.95/month
- **SiteGround** - Starting at $6.99/month

### **Requirements:**
- PHP 8.0 or higher
- MySQL 5.7 or higher
- Composer support
- SSH access (recommended)

### **Deployment Steps:**

#### **Step 1: Prepare Your Application**
```bash
# In your local development environment
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

#### **Step 2: Upload Files**
1. Create a ZIP file of your project (excluding vendor folder)
2. Upload via FTP/cPanel File Manager
3. Extract in your hosting directory

#### **Step 3: Install Dependencies**
```bash
# Via SSH or cPanel Terminal
composer install --no-dev --optimize-autoloader
```

#### **Step 4: Configure Environment**
1. Copy `.env.example` to `.env`
2. Update database credentials
3. Set `APP_ENV=production`
4. Generate application key: `php artisan key:generate`

#### **Step 5: Database Setup**
```bash
php artisan migrate
php artisan db:seed
```

#### **Step 6: Set Permissions**
```bash
chmod -R 755 storage/
chmod -R 755 bootstrap/cache/
```

---

## **Option 2: VPS Hosting (Recommended for Medium Schools)**

### **Best Providers:**
- **DigitalOcean** - Starting at $5/month
- **Linode** - Starting at $5/month
- **Vultr** - Starting at $2.50/month
- **AWS EC2** - Pay as you go

### **Server Setup (Ubuntu 20.04):**

#### **Step 1: Server Preparation**
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install required packages
sudo apt install nginx mysql-server php8.1-fpm php8.1-mysql php8.1-xml php8.1-mbstring php8.1-curl php8.1-zip php8.1-gd php8.1-bcmath unzip git -y
```

#### **Step 2: Install Composer**
```bash
curl -sS https://getcomposer.org/installer | php
sudo mv composer.phar /usr/local/bin/composer
```

#### **Step 3: Configure MySQL**
```bash
sudo mysql_secure_installation
sudo mysql -u root -p
CREATE DATABASE skulu_erp;
CREATE USER 'skulu_user'@'localhost' IDENTIFIED BY 'your_strong_password';
GRANT ALL PRIVILEGES ON skulu_erp.* TO 'skulu_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

#### **Step 4: Configure Nginx**
```bash
sudo nano /etc/nginx/sites-available/skulu-erp
```

**Add this configuration:**
```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;
    root /var/www/skulu-erp/public;

    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-Content-Type-Options "nosniff";

    index index.php;

    charset utf-8;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location = /favicon.ico { access_log off; log_not_found off; }
    location = /robots.txt  { access_log off; log_not_found off; }

    error_page 404 /index.php;

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }
}
```

#### **Step 5: Deploy Application**
```bash
# Create directory
sudo mkdir -p /var/www/skulu-erp
sudo chown -R $USER:$USER /var/www/skulu-erp

# Clone or upload your application
cd /var/www/skulu-erp
git clone your-repository-url .

# Install dependencies
composer install --no-dev --optimize-autoloader

# Set permissions
sudo chown -R www-data:www-data /var/www/skulu-erp
sudo chmod -R 755 /var/www/skulu-erp
sudo chmod -R 775 /var/www/skulu-erp/storage
sudo chmod -R 775 /var/www/skulu-erp/bootstrap/cache

# Configure environment
cp .env.example .env
nano .env
```

#### **Step 6: Final Configuration**
```bash
# Generate key and optimize
php artisan key:generate
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations
php artisan migrate
php artisan db:seed

# Enable site
sudo ln -s /etc/nginx/sites-available/skulu-erp /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

---

## **Option 3: Cloud Hosting (Recommended for Large Schools)**

### **Best Providers:**
- **AWS** - Elastic Beanstalk
- **Google Cloud Platform** - App Engine
- **Microsoft Azure** - App Service
- **Heroku** - PaaS

### **AWS Elastic Beanstalk Setup:**

#### **Step 1: Prepare Application**
```bash
# Create deployment package
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Create ZIP file
zip -r skulu-erp.zip . -x "vendor/*" "node_modules/*" ".git/*"
```

#### **Step 2: AWS Setup**
1. Create AWS account
2. Set up RDS MySQL database
3. Create Elastic Beanstalk environment
4. Upload ZIP file
5. Configure environment variables

#### **Step 3: Environment Variables**
```
APP_ENV=production
APP_DEBUG=false
APP_URL=https://your-domain.com
DB_HOST=your-rds-endpoint
DB_DATABASE=skulu_erp
DB_USERNAME=your_username
DB_PASSWORD=your_password
```

---

## **Option 4: Docker Deployment (Advanced)**

### **Dockerfile:**
```dockerfile
FROM php:8.1-fpm

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip

# Clear cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd

# Get latest Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www

# Copy existing application directory contents
COPY . /var/www

# Copy existing application directory permissions
COPY --chown=www-data:www-data . /var/www

# Install dependencies
RUN composer install --no-dev --optimize-autoloader

# Change current user to www
USER www-data

# Expose port 9000 and start php-fpm server
EXPOSE 9000
CMD ["php-fpm"]
```

### **Docker Compose:**
```yaml
version: '3'
services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: skulu-app
    restart: unless-stopped
    working_dir: /var/www
    volumes:
      - ./:/var/www
    networks:
      - skulu-network

  webserver:
    image: nginx:alpine
    container_name: skulu-nginx
    restart: unless-stopped
    ports:
      - "8000:80"
    volumes:
      - ./:/var/www
      - ./docker/nginx/conf.d/:/etc/nginx/conf.d/
    networks:
      - skulu-network

  db:
    image: mysql:8.0
    container_name: skulu-db
    restart: unless-stopped
    environment:
      MYSQL_DATABASE: skulu_erp
      MYSQL_ROOT_PASSWORD: your_root_password
      MYSQL_PASSWORD: your_password
      MYSQL_USER: skulu_user
    volumes:
      - dbdata:/var/lib/mysql
    networks:
      - skulu-network

networks:
  skulu-network:
    driver: bridge

volumes:
  dbdata:
```

---

## **🔒 Security Checklist**

### **Before Going Live:**
- [ ] Set `APP_ENV=production`
- [ ] Set `APP_DEBUG=false`
- [ ] Generate strong `APP_KEY`
- [ ] Use strong database passwords
- [ ] Enable HTTPS/SSL
- [ ] Set up firewall rules
- [ ] Configure regular backups
- [ ] Set up monitoring
- [ ] Enable two-factor authentication
- [ ] Configure rate limiting

### **SSL Certificate:**
```bash
# Using Let's Encrypt (free)
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

---

## **📊 Performance Optimization**

### **Laravel Optimizations:**
```bash
# Cache configurations
php artisan config:cache

# Cache routes
php artisan route:cache

# Cache views
php artisan view:cache

# Optimize autoloader
composer install --optimize-autoloader --no-dev
```

### **Database Optimizations:**
- Enable query caching
- Optimize database indexes
- Use database connection pooling
- Regular database maintenance

### **Server Optimizations:**
- Enable OPcache
- Configure Nginx caching
- Use CDN for static assets
- Enable Gzip compression

---

## **🔄 Backup Strategy**

### **Automated Backups:**
```bash
#!/bin/bash
# backup.sh
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups"

# Database backup
mysqldump -u username -p database_name > $BACKUP_DIR/db_$DATE.sql

# Application backup
tar -czf $BACKUP_DIR/app_$DATE.tar.gz /var/www/skulu-erp

# Keep only last 7 days
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete
```

### **Cron Job:**
```bash
# Add to crontab
0 2 * * * /path/to/backup.sh
```

---

## **📱 Mobile App Considerations**

### **API Setup for Mobile:**
```bash
# Create API routes
php artisan make:controller Api/AuthController
php artisan make:controller Api/StudentController
php artisan make:controller Api/ParentController
```

### **JWT Authentication:**
```bash
composer require tymon/jwt-auth
php artisan vendor:publish --provider="Tymon\JWTAuth\Providers\LaravelServiceProvider"
php artisan jwt:secret
```

---

## **💰 Cost Estimation**

### **Shared Hosting:**
- **Small School (100-500 students)**: $5-15/month
- **Medium School (500-1000 students)**: $15-30/month

### **VPS Hosting:**
- **Small School**: $10-20/month
- **Medium School**: $20-50/month
- **Large School**: $50-100/month

### **Cloud Hosting:**
- **Small School**: $20-50/month
- **Medium School**: $50-150/month
- **Large School**: $150-500/month

---

## **🎯 Recommendation for Skulu ERP**

### **For Small Schools (100-500 students):**
- **Start with**: Shared Hosting (Hostinger/A2 Hosting)
- **Upgrade to**: VPS when you reach 300+ students

### **For Medium Schools (500-1000 students):**
- **Recommended**: VPS Hosting (DigitalOcean/Linode)
- **Consider**: Cloud hosting for better scalability

### **For Large Schools (1000+ students):**
- **Recommended**: Cloud Hosting (AWS/GCP)
- **Consider**: Dedicated servers for maximum control

---

## **🚀 Quick Start Checklist**

### **Pre-Deployment:**
- [ ] Test application thoroughly
- [ ] Optimize images and assets
- [ ] Set up domain name
- [ ] Choose hosting provider
- [ ] Prepare SSL certificate

### **Deployment:**
- [ ] Upload application files
- [ ] Configure environment
- [ ] Set up database
- [ ] Run migrations
- [ ] Configure web server
- [ ] Set up SSL
- [ ] Test all functionality

### **Post-Deployment:**
- [ ] Set up monitoring
- [ ] Configure backups
- [ ] Set up email notifications
- [ ] Train staff on new system
- [ ] Plan maintenance schedule

---

**Need help with deployment? Contact your hosting provider's support team or consider hiring a Laravel developer for assistance.** 