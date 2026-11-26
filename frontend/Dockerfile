FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
COPY 40-env.sh /docker-entrypoint.d/40-env.sh
RUN chmod +x /docker-entrypoint.d/40-env.sh
EXPOSE 80
