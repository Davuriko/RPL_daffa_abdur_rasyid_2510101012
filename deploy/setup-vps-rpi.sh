#!/bin/bash
# ==============================================================================
# Script Otomasi Deployment KampusBite untuk VPS / Raspberry Pi / Orange Pi
# Target URL: https://<SERVER_IP>/kampusbite
# ==============================================================================

set -e

echo "=== [1/8] Memeriksa Hak Akses Root ==="
if [ "$EUID" -ne 0 ]; then
  echo "Harap jalankan script ini sebagai root (sudo bash setup-vps-rpi.sh)"
  exit 1
fi

SERVER_IP=$(curl -s ifconfig.me || hostname -I | awk '{print $1}')
echo "Terdeteksi Alamat IP Server: $SERVER_IP"

echo "=== [2/8] Memperbarui Paket Sistem & Menginstal Dependensi ==="
apt update -y
apt install -y curl git nginx mysql-server ufw openssl

# Install Node.js v20 LTS jika belum ada
if ! command -v node &> /dev/null; then
    echo "Menginstal Node.js 20 LTS..."
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
    apt install -y nodejs
fi
echo "Node version: $(node -v)"
echo "NPM version:  $(npm -v)"

echo "=== [3/8] Menyiapkan Direktori & Kode Sumber di /var/www/kampusbite ==="
TARGET_DIR="/var/www/kampusbite"
if [ ! -d "$TARGET_DIR" ]; then
    git clone https://github.com/Davuriko/RPL_daffa_abdur_rasyid_2510101012.git "$TARGET_DIR"
else
    cd "$TARGET_DIR"
    git pull origin main
fi
cd "$TARGET_DIR"

echo "=== [4/8] Menginstal Dependensi & Build Frontend ==="
npm install
npm run build

echo "=== [5/8] Menyiapkan Database MySQL ==="
systemctl start mysql
systemctl enable mysql

# Buat database jika belum ada
mysql -u root -e "CREATE DATABASE IF NOT EXISTS kampus_bite;"
mysql -u root -e "CREATE USER IF NOT EXISTS 'kampus'@'localhost' IDENTIFIED BY 'kampus';"
mysql -u root -e "GRANT ALL PRIVILEGES ON kampus_bite.* TO 'kampus'@'localhost'; FLUSH PRIVILEGES;"

# Setup file .env apps/api/.env
cat <<EOF > apps/api/.env
DATABASE_URL="mysql://kampus:kampus@localhost:3306/kampus_bite"
API_PORT=4000
CLIENT_URL="*"
JWT_SECRET="$(openssl rand -hex 32)"
JWT_EXPIRES_IN="7d"
EOF

# Migrasi & Seeding Data
npm run prisma:migrate
npm run prisma:seed

echo "=== [6/8] Membuat Sertifikat SSL Mandiri (Self-Signed) untuk IP ==="
mkdir -p /etc/nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/nginx/ssl/kampusbite.key \
  -out /etc/nginx/ssl/kampusbite.crt \
  -subj "/C=ID/ST=Jakarta/L=Jakarta/O=KampusBite/OU=IT/CN=$SERVER_IP"

echo "=== [7/8] Mengonfigurasi Nginx Reverse Proxy (https://$SERVER_IP/kampusbite) ==="
cat <<EOF > /etc/nginx/sites-available/kampusbite
server {
    listen 80;
    server_name $SERVER_IP localhost;
    return 301 https://\$host\$request_uri;
}

server {
    listen 443 ssl http2;
    server_name $SERVER_IP localhost;

    ssl_certificate     /etc/nginx/ssl/kampusbite.crt;
    ssl_certificate_key /etc/nginx/ssl/kampusbite.key;
    ssl_protocols       TLSv1.2 TLSv1.3;
    ssl_ciphers         HIGH:!aNULL:!MD5;

    # Security Headers
    add_header X-Content-Type-Options nosniff always;
    add_header X-Frame-Options SAMEORIGIN always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # Redirect root to /kampusbite/
    location = / {
        return 301 /kampusbite/;
    }

    # Backend API proxy
    location /kampusbite/api/ {
        proxy_pass http://127.0.0.1:4000/api/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
    }

    # Frontend SPA
    location /kampusbite/ {
        alias /var/www/kampusbite/apps/web/dist/;
        index index.html;
        try_files \$uri \$uri/ /kampusbite/index.html;
    }
}
EOF

ln -sf /etc/nginx/sites-available/kampusbite /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

echo "=== [8/8] Menjalankan Service Backend API via Systemd ==="
cp deploy/kampusbite-api.service /etc/systemd/system/
chown -R www-data:www-data "$TARGET_DIR"
systemctl daemon-reload
systemctl enable kampusbite-api
systemctl restart kampusbite-api

# Buka firewall UFW jika aktif
if ufw status | grep -q "Status: active"; then
    ufw allow 80/tcp
    ufw allow 443/tcp
fi

echo ""
echo "=============================================================================="
echo "🎉 DEPLOYMENT KAMPUSBITE BERHASIL DI VPS / RPI / ORANGE PI!"
echo "=============================================================================="
echo "Reviewer dapat mengakses aplikasi secara online melalui tautan:"
echo "👉 https://$SERVER_IP/kampusbite"
echo ""
echo "Backend REST API Health Check:"
echo "👉 https://$SERVER_IP/kampusbite/api/health"
echo "=============================================================================="
