FROM nginx:alpine
RUN if command -v apk >/dev/null; then apk upgrade --no-cache; fi
COPY index.html /usr/share/nginx/html/index.html
