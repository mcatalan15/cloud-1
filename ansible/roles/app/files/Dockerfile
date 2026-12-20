FROM     debian:12

# Instalación de dependencias necesarias
RUN apt-get update && apt-get install -y\
    curl \
    php8.2-fpm \
    php8.2-mysqli \
    mariadb-client \
    php8.2-curl \
    php8.2-xml \
    php8.2-mbstring \
    php8.2-zip \
    php8.2-gd

# Instalación de WP-CLI
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp

# Configuración de PHP-FPM
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/

# Preparación del entorno
RUN mkdir -p /run/php && chmod 755 /run/php

# Script de configuración de WordPress
COPY ./tools/wp.sh /usr/local/bin/wp.sh
RUN chmod +x /usr/local/bin/wp.sh

# Exposición del puerto 9000 para comunicación FastCGI con Nginx
EXPOSE 9000

# Directorio de trabajo
WORKDIR /var/www/html

# Punto de entrada
ENTRYPOINT [ "/usr/local/bin/wp.sh" ]