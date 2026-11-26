#!/bin/sh
cat > /usr/share/nginx/html/config.js <<EOF
window.APP_CONFIG = {
  API_URL: "${API_URL:-/api}",
  APP_NAME: "${APP_NAME:-My App}"
};
EOF
