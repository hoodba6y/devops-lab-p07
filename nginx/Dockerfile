FROM nginx:stable

COPY ./index.html /var/www/html/index.html
COPY ./nginx-conf/nginx.conf /etc/nginx/conf.d/default.conf

RUN mkdir -p /etc/nginx/certs && \
    openssl req -x509 -nodes -days 1 -newkey rsa:2048 \
      -keyout /etc/nginx/certs/nginx.key -out /etc/nginx/certs/nginx.crt \
      -subj "/CN=build-check" 2>/dev/null && \
    /usr/sbin/nginx -t && \
    rm -rf /etc/nginx/certs/*

STOPSIGNAL SIGTERM

CMD ["nginx", "-g", "daemon off;"]
