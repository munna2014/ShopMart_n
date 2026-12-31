FROM php:8.2-cli

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git curl zip unzip libpng-dev libonig-dev libxml2-dev libzip-dev default-mysql-client \
    && docker-php-ext-install pdo pdo_mysql mbstring zip exif pcntl bcmath \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /app

# Copy files
COPY . .

# Create required directories and fix permissions BEFORE composer install
RUN mkdir -p /app/bootstrap/cache \
    /app/storage/logs \
    /app/storage/framework/cache \
    /app/storage/framework/sessions \
    /app/storage/framework/views \
    && chmod -R 777 /app/bootstrap/cache /app/storage

# Copy production env before composer so artisan commands work
RUN cp .env.production .env

# Install PHP dependencies
RUN composer install --no-dev --optimize-autoloader --no-scripts

# Run artisan optimize manually
RUN php artisan config:cache && php artisan route:cache

# Expose port
EXPOSE 8000

# Start: migrate then import data then serve
CMD php artisan migrate --force && \
    mysql -h switchyard.proxy.rlwy.net -P 34419 -u root -pClBupZEjQZwsYiJpGZHiBFfJdxcrBMnn railway < /app/database/shopmart_backup.sql 2>/dev/null || true && \
    php artisan serve --host=0.0.0.0 --port=${PORT:-8000}
