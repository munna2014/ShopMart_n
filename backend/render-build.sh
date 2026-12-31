#!/bin/bash
set -e

# Install dependencies
composer install --no-dev --optimize-autoloader

# Copy production env
cp .env.production .env

# Cache config
php artisan config:cache
php artisan route:cache

# Run migrations
php artisan migrate --force
