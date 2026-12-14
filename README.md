PROJETO FINAL - SISTEMAS DISTRIBUIDOS
Containerizacao do Chamilo LMS 3.0.2

Aplicacao escolhida: Chamilo LMS 3.0.2
Repositorio original: https://github.com/chamilo/chamilo-lms

DESCRICAO
Este repositorio contem o Dockerfile desenvolvido pela equipe e o arquivo docker-compose.yml para executar o Chamilo LMS 3.0.2 com banco MariaDB 10.11 em containers separados.

PRE-REQUISITOS
Docker e Docker Compose instalados. Nenhuma instalacao nativa de PHP, Apache ou MariaDB e necessaria no host.

COMO CONSTRUIR E EXECUTAR
1. Entre na pasta do projeto:
   cd chamilo-docker

2. Construa a imagem e suba os containers:
   docker compose up -d --build

3. Verifique o estado dos containers:
   docker compose ps

4. Acesse no navegador a porta 8080 do host (no Google Cloud Shell, use o Web Preview na porta 8080).

CONFIGURACAO DO INSTALADOR WEB
Database host: db
Port: 3306
Database user: chamilo
Database password: chamilo
Database name: chamilo

EXECUCAO ALTERNATIVA COM DOCKER RUN
Construir a imagem:
docker build -t chamilo-app .

Criar rede:
docker network create chamilo-net

Subir banco:
docker run -d --name chamilo-db --network chamilo-net -e MARIADB_ROOT_PASSWORD=rootpassword -e MARIADB_DATABASE=chamilo -e MARIADB_USER=chamilo -e MARIADB_PASSWORD=chamilo -v chamilo_db:/var/lib/mysql mariadb:10.11

Subir aplicacao:
docker run -d --name chamilo-app --network chamilo-net -p 8080:80 -e DATABASE_HOST=chamilo-db -e DATABASE_PORT=3306 -e DATABASE_NAME=chamilo -e DATABASE_USER=chamilo -e DATABASE_PASSWORD=chamilo -e APP_ENV=prod -e APP_DEBUG=0 -e APP_SECRET=8f3c2b1a9e7d4f6a8b0c2d4e6f8a1b3c -e APP_ENCRYPT_METHOD=bcrypt -e TRUSTED_PROXIES="127.0.0.1,REMOTE_ADDR" -e TRUSTED_HOSTS="^.*$" -v chamilo_var:/var/www/html/var chamilo-app

POS-INSTALACAO (SEGURANCA)
docker compose exec app rm -rf /var/www/html/public/main/install
docker compose exec app chmod -R 0555 /var/www/html/config

PARAR OS CONTAINERS
docker compose down

ESTRUTURA DO REPOSITORIO
Dockerfile - imagem da aplicacao (PHP 8.3 + Apache + extensoes)
docker-compose.yml - orquestracao da aplicacao e do MariaDB
README.md - instrucoes de construcao e execucao
evidencias/ - capturas de tela das etapas 1, 3 e 4
relatorio/ - mini-relatorio tecnico consolidado
