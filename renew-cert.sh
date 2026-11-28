#!/bin/bash
set -e
set -x

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

mkdir -p ./certs

# Пересоздаём SSL-сертификат на хосте (новый серийный номер и срок действия)
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout ./certs/nginx.key \
  -out ./certs/nginx.crt \
  -subj "/C=RU/ST=Perm/L=Perm/O=DevOpsLab/CN=localhost" 2>/dev/null

# Проверяем конфигурацию nginx и выполняем перечитывание (reload) без перезапуска контейнера
docker exec nginx-cont nginx -t
docker exec nginx-cont nginx -s reload
sleep 2
