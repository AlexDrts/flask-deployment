#!/bin/bash
set -e
ACR=flaskregistryalex2412

# Файл подкачки: на VM всего 1 ГБ памяти
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# Docker
apt-get -o DPkg::Lock::Timeout=300 update
apt-get -o DPkg::Lock::Timeout=300 install -y docker.io curl
systemctl enable --now docker

# Azure CLI и вход через Managed Identity
curl -sL https://aka.ms/InstallAzureCLIDeb | bash
az login --identity --allow-no-subscriptions
az acr login --name $ACR

# Запуск Flask
docker pull $ACR.azurecr.io/flask-app:v1
docker rm -f flask-app || true
docker run -d --name flask-app --restart always -p 8000:8000 \
  -e GUNICORN_CMD_ARGS="--workers 2 --threads 8 --timeout 120" \
  $ACR.azurecr.io/flask-app:v1