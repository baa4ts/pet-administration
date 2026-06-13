#!/bin/bash
set -e

# Chequeo de sudo
if ! sudo -n true 2>/dev/null; then
    echo "Necesitás permisos de administrador: sudo $0"
    exit 1
fi

BACKUP="$HOME/pet-administration/bind9"

# Detener el servicio
sudo systemctl stop bind9

# Crear carpeta de zonas
sudo mkdir -p /etc/bind/zones
sudo chown root:bind /etc/bind/zones
sudo chmod 2755 /etc/bind/zones

# Copiar el db con los dominios
sudo cp "$BACKUP/db.bloqueados" /etc/bind/zones/db.bloqueados
sudo chown root:bind /etc/bind/zones/db.bloqueados
sudo chmod 640 /etc/bind/zones/db.bloqueados

# Config
sudo cp "$BACKUP/named.conf.local" /etc/bind/named.conf.local
sudo cp "$BACKUP/named.conf.options" /etc/bind/named.conf.options
sudo chown root:bind /etc/bind/named.conf.local /etc/bind/named.conf.options
sudo chmod 644 /etc/bind/named.conf.local /etc/bind/named.conf.options

# Validar antes de iniciar
sudo named-checkconf
sudo named-checkzone rpz.bloqueados /etc/bind/zones/db.bloqueados

# Iniciar el servicio
sudo systemctl start bind9
sudo systemctl status bind9 --no-pager