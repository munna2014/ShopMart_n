FROM php:8.2-cli

# Install dependencies
RUN apt-get update && apt-get install -y \
    git curl zip unzip libpng-dev libonig-dev libxml2-dev libzip-dev \
    && docker-php-ext-install pdo pdo_mysql mbstring zip exif pcntl bcmath \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /app

# Copy files
COPY . .

# Install PHP dependencies
RUN composer install --no-dev --optimize-autoloader

# Fix permissions
RUN mkdir -p /app/bootstrap/cache /app/storage/logs /app/storage/framework/cache \
    /app/storage/framework/sessions /app/storage/framework/views \
    && chmod -R 775 /app/bootstrap/cache /app/storage \
    && chown -R www-data:www-data /app/bootstrap/cache /app/storage

# Copy production env
RUN cp .env.production .env

# Cache config
RUN php artisan config:cache && php artisan route:cache

# Expose port
EXPOSE 8000

# Start
CMD php artisan migrate --force && php artisan serve --host=0.0.0.0 --port=${PORT:-8000}
