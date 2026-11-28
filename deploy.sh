#!/bin/bash
set -e
set -x

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

mkdir -p ./certs

# Генерируем самоподписанный SSL-сертификат, если его ещё нет
if [ ! -f ./certs/nginx.crt ] || [ ! -f ./certs/nginx.key ]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout ./certs/nginx.key \
    -out ./certs/nginx.crt \
    -subj "/C=RU/ST=Perm/L=Perm/O=DevOpsLab/CN=localhost"
fi

# Удаляем старый контейнер, если он существует
docker stop nginx-cont 2>/dev/null || true
docker rm nginx-cont 2>/dev/null || true

# Собираем образ
docker build -t devops/nginx-server ./nginx

# Запускаем контейнер с пробросом портов HTTP (54321) и HTTPS (54443)
# и монтированием каталога сертификатов через Volume Mapping
docker run -d --name nginx-cont \
  -p 54321:80 \
  -p 54443:443 \
  -v "${SCRIPT_DIR}/certs:/etc/nginx/certs:ro" \
  --restart unless-stopped \
  devops/nginx-server

# Проверяем статус, ответ и логи
docker ps -a --filter name=nginx-cont
sleep 2
curl -s http://127.0.0.1:54321
curl -sk https://127.0.0.1:54443
docker logs -n 10 nginx-cont
