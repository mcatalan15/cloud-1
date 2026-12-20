#!/bin/bash

# Esperar a que MariaDB responda antes de intentar la instalación
echo "Esperando a que la base de datos esté lista..."
while ! mariadb-admin ping -h"$MYSQL_HOSTNAME" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; do
    sleep 5
done

# Comprobar si WordPress ya se ha instalado previamente
if [ -f ./wp-config.php ]; then
    echo "WordPress ya está configurado."
else
    echo "Iniciando descarga e instalación de WordPress..."

    # 1. Descargar WordPress
    wp core download --allow-root
    if [ $? -ne 0 ]; then
        echo "Error: Fallo al descargar WordPress"
        exit 1
    fi

    # 2. Crear el archivo de configuración wp-config.php
    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$MYSQL_PASSWORD" \
        --dbhost="$MYSQL_HOSTNAME" \
        --allow-root
    if [ $? -ne 0 ]; then
        echo "Error: Fallo al crear wp-config.php"
        exit 1
    fi

    # 3. Instalar WordPress y crear el administrador
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="$WORDPRESS_TITLE" \
        --admin_user="$WORDPRESS_ADMIN" \
        --admin_password="$WORDPRESS_ADMIN_PASS" \
        --admin_email="$WORDPRESS_ADMIN_EMAIL" \
        --skip-email \
        --allow-root
    if [ $? -ne 0 ]; then
        echo "Error: Fallo al instalar WordPress"
        exit 1
    fi

    # 4. Crear un usuario secundario (autor)
    wp user create "$WORDPRESS_USER" "$WORDPRESS_EMAIL" \
        --role=author \
        --user_pass="$WORDPRESS_USER_PASS" \
        --allow-root
    if [ $? -ne 0 ]; then
        echo "Error: Fallo al crear el usuario secundario"
        exit 1
    fi

    # 5. Instalar y activar el tema visual
    wp theme install twentytwentyfour --activate --allow-root
    if [ $? -ne 0 ]; then
        echo "Error: Fallo al instalar y activar el tema twentytwentyfour"
        exit 1
    fi

    echo "WordPress y plantilla configurados correctamente."
fi

# Arrancar PHP-FPM en primer plano
exec /usr/sbin/php-fpm8.2 -F