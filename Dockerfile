# ============================================================
# GuruAI Infrastructure — Nginx reverse proxy (container)
#
# Image ini hanya berisi nginx + konfigurasi proxy.
# Konfigurasi memakai template dari nginx official image sehingga
# upstream bisa diatur lewat environment variable saat runtime.
#
# Build:
#   docker build -t ghcr.io/guruai-app/guruai-infra:latest .
#
# Run:
#   docker run -p 80:80 \
#     -e DOMAIN=faridpens.my.id \
#     -e BACKEND_UPSTREAM=http://guruai-backend:5000 \
#     -e FRONTEND_UPSTREAM=http://guruai-frontend:80 \
#     ghcr.io/guruai-app/guruai-infra:latest
# ============================================================
FROM nginx:1.27-alpine AS runtime

# Buang konfigurasi default supaya hanya config kita yang aktif
RUN rm -f /etc/nginx/conf.d/default.conf

# nginx official image memproses /etc/nginx/templates/*.template dengan
# envsubst lalu menulis hasilnya ke /etc/nginx/conf.d/*.conf saat startup
COPY nginx/guruai.conf.template /etc/nginx/templates/guruai.conf.template

# Default value (bisa dioverride saat `docker run -e ...`)
ENV DOMAIN="*" \
    BACKEND_UPSTREAM="http://guruai-backend:5000" \
    FRONTEND_UPSTREAM="http://guruai-frontend:80"

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1
