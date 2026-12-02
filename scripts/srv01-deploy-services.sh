#!/usr/bin/env bash
# ==============================================================================
# Proyecto Intermodular ASIX - Grupo 9 (CiberNova Solutions)
# Script: Despliegue automatizado de Apache2, SFTP enjaulado (Chroot) y MariaDB
# ==============================================================================

set -euo pipefail

SFTP_GROUP="sftpusers"
SFTP_USER="sftp_cibernova"
SFTP_BASE="/srv/sftp"
DB_NAME="cibernova_db"

echo "[1/4] Actualizando repositorios e instalando Apache2 y MariaDB Server..."
sudo apt update
sudo apt install -y apache2 mariadb-server

echo "[2/4] Configurando página corporativa en Apache2..."
sudo tee /var/www/html/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
<html lang="es">
<head><meta charset="UTF-8"><title>CiberNova Solutions - Intranet</title></head>
<body style="font-family: Arial, sans-serif; margin: 40px;">
  <h1>CiberNova Solutions — Servidor Web Corporativo (SRV01)</h1>
  <p><strong>Estado:</strong> Operativo en VLAN 10 (10.9.10.21)</p>
  <p><strong>Dominio:</strong> cibernova.local | Grupo 9 ASIX</p>
</body>
</html>
EOF
sudo systemctl enable --now apache2

echo "[3/4] Configurando servicio SFTP enjaulado (Chroot)..."
sudo groupadd -f "$SFTP_GROUP"
if ! id "$SFTP_USER" &>/dev/null; then
    sudo useradd -m -g "$SFTP_GROUP" -s /usr/sbin/nologin "$SFTP_USER"
    echo "Asigna una contraseña para el usuario SFTP ($SFTP_USER):"
    sudo passwd "$SFTP_USER"
fi

sudo mkdir -p "${SFTP_BASE}/${SFTP_USER}/archivos"
sudo chown root:root "$SFTP_BASE" "${SFTP_BASE}/${SFTP_USER}"
sudo chmod 755 "$SFTP_BASE" "${SFTP_BASE}/${SFTP_USER}"
sudo chown "${SFTP_USER}:${SFTP_GROUP}" "${SFTP_BASE}/${SFTP_USER}/archivos"
sudo chmod 770 "${SFTP_BASE}/${SFTP_USER}/archivos"

if ! grep -q "Match Group ${SFTP_GROUP}" /etc/ssh/sshd_config; then
    sudo tee -a /etc/ssh/sshd_config > /dev/null << EOF

# Configuración SFTP CiberNova Solutions (Grupo 9)
Match Group ${SFTP_GROUP}
    ChrootDirectory ${SFTP_BASE}/%u
    ForceCommand internal-sftp
    AllowTcpForwarding no
    X11Forwarding no
EOF
fi

sudo sshd -t && sudo systemctl restart ssh

echo "[4/4] Habilitando MariaDB y creando base de datos inicial (${DB_NAME})..."
sudo systemctl enable --now mariadb
sudo mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

echo "Despliegue completado. Verificando estado de servicios:"
systemctl is-active ssh apache2 mariadb
