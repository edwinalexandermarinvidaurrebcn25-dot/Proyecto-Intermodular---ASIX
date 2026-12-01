#!/usr/bin/env bash
# ==============================================================================
# Proyecto Intermodular ASIX - Grupo 9 (CiberNova Solutions)
# Script: Configuración de resolución DNS interna (cibernova.local) en SRV01
# ==============================================================================

set -euo pipefail

IFACE="ens18"
DNS_INTERNAL="10.9.10.11"
DOMAIN_SEARCH="cibernova.local"

echo "[1/3] Aplicando encaminamiento DNS en sesión con systemd-resolved..."
sudo resolvectl dns "$IFACE" "$DNS_INTERNAL"
sudo resolvectl domain "$IFACE" "~$DOMAIN_SEARCH"
sudo resolvectl default-route "$IFACE" yes

echo "[2/3] Aplicando configuración persistente en Netplan..."
sudo netplan set "network.ethernets.${IFACE}.nameservers.addresses=[${DNS_INTERNAL}]"
sudo netplan set "network.ethernets.${IFACE}.nameservers.search=[${DOMAIN_SEARCH}]"
sudo netplan apply

echo "[3/3] Verificando resolución interna y externa..."
resolvectl status "$IFACE"
resolvectl query "dc01.${DOMAIN_SEARCH}"
resolvectl query "google.com"
