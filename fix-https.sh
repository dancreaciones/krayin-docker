#!/bin/bash

# Script para corregir problemas de HTTPS en Krayin
# Ejecutar después del setup inicial si hay problemas de Mixed Content

apache_container_id=$(docker ps -aqf "name=krayin-php-apache")

if [ -z "$apache_container_id" ]; then
    echo "Error: Contenedor krayin-php-apache no encontrado"
    exit 1
fi

echo "Configurando HTTPS en Krayin..."

# Configurar .env
docker exec -i ${apache_container_id} bash -c "cd krayin && \
    sed -i 's|APP_URL=http://.*|APP_URL=https://krayin.rungo.cl|g' .env && \
    sed -i 's|APP_URL=https://.*|APP_URL=https://krayin.rungo.cl|g' .env || true && \
    if ! grep -q 'APP_URL=https://krayin.rungo.cl' .env; then \
        echo 'APP_URL=https://krayin.rungo.cl' >> .env; \
    fi && \
    if ! grep -q 'TRUSTED_PROXIES' .env; then \
        echo '' >> .env && \
        echo '# Trust all proxies (for reverse proxy/load balancer)' >> .env && \
        echo 'TRUSTED_PROXIES=*' >> .env; \
    else \
        sed -i 's|TRUSTED_PROXIES=.*|TRUSTED_PROXIES=*|g' .env; \
    fi"

# Limpiar caché
echo "Limpiando caché de Laravel..."
docker exec -i ${apache_container_id} bash -c "cd krayin && php artisan config:clear && php artisan cache:clear && php artisan route:clear && php artisan view:clear"

echo "¡Configuración completada! Recarga la página en el navegador."

