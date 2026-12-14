# Dockerfile para Chamilo LMS 3.0.2
# Imagem base oficial do PHP 8.3 com Apache.
# Escolhida por ser padronizada e permitir instalar explicitamente
# todas as extensões exigidas pelo Chamilo.
FROM php:8.3-apache

# Define o diretório de trabalho padrão do Apache/PHP.
WORKDIR /var/www/html

# Instala utilitários e cabeçalhos de sistema necessários para compilar
# as extensões PHP identificadas na Etapa 1.
RUN apt-get update && apt-get install -y --no-install-recommends \
    $PHPIZE_DEPS wget unzip libicu-dev libldap2-dev libzip-dev libpng-dev \
    libjpeg62-turbo-dev libfreetype6-dev libonig-dev libxml2-dev \
    && rm -rf /var/lib/apt/lists/*

# Compila e habilita as extensões PHP obrigatórias para o Chamilo.
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-configure ldap --with-libdir=lib/x86_64-linux-gnu \
    && docker-php-ext-install -j$(nproc) bcmath exif gd intl ldap mbstring mysqli pdo_mysql soap zip \
    && pecl install apcu redis \
    && docker-php-ext-enable apcu redis

# Aumenta o limite de memória do PHP para 512M, evitando o
# OutOfMemoryError ocorrido na instalação nativa (limite padrão de 128M).
RUN echo "memory_limit = 512M" > /usr/local/etc/php/conf.d/99-memory.ini

# Baixa o pacote de release oficial v3.0.2 (já contém vendor/ e public/build/
# pré-compilados, evitando o estouro de memória do npm).
# O zip extrai os arquivos diretamente em /var/www/html.
RUN wget -q https://github.com/chamilo/chamilo-lms/releases/download/v3.0.2/chamilo-3.0.2.zip -O /tmp/chamilo.zip \
    && unzip /tmp/chamilo.zip -d /var/www/html \
    && rm -f /tmp/chamilo.zip

# Ativa o mod_rewrite e configura o DocumentRoot para /public,
# exigência do Chamilo 3, permitindo .htaccess (AllowOverride All).
RUN a2enmod rewrite \
    && sed -i 's|DocumentRoot /var/www/html|DocumentRoot /var/www/html/public|g' /etc/apache2/sites-available/000-default.conf \
    && printf '<Directory /var/www/html/public>\n    Options Indexes FollowSymLinks\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-available/chamilo.conf \
    && a2enconf chamilo

# Copia o template .env, substitui os placeholders de instalação e permissões,
# cria diretórios de cache/log e ajusta permissões para o usuário www-data (Apache).
RUN cp /var/www/html/.env.dist /var/www/html/.env \
    && sed -i "s|{{APP_INSTALLED}}|0|g; s|{{APP_ENCRYPT_METHOD}}|bcrypt|g; s|{{APP_SECRET}}|8f3c2b1a9e7d4f6a8b0c2d4e6f8a1b3c|g; s|{{SOFTWARE_NAME}}|Chamilo|g; s|{{SOFTWARE_URL}}|https://chamilo.org|g; s|{{DENY_DELETE_USERS}}|0|g; s|{{HOSTING_TOTAL_SIZE_LIMIT}}|0|g; s|{{THEME_FALLBACK}}|chamilo|g; s|{{PACKAGER}}|composer|g; s|{{DEFAULT_TEMPLATE}}|default|g; s|{{ADMIN_CHAMILO_ANNOUNCEMENTS_DISABLE}}|1|g; s|{{DB_MANAGER_ENABLED}}|0|g" /var/www/html/.env \
    && mkdir -p /var/www/html/var/cache /var/www/html/var/log \
    && chown -R www-data:www-data /var/www/html

# Expõe a porta 80 do container.
EXPOSE 80

# Comando responsável por iniciar a aplicação (Apache em foreground).
CMD ["apache2-foreground"]
