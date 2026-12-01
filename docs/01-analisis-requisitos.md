# 01. Análisis de Requisitos y Restricciones — CiberNova Solutions

## 1. Contexto de la organización
**CiberNova Solutions** es una consultora tecnológica y de ciberseguridad con sede en Barcelona y equipo técnico operando tanto en oficina como en remoto. Requiere una infraestructura IT corporativa segura, segmentada, redundante y totalmente documentada.

## 2. Restricciones físicas del laboratorio
Toda la infraestructura debe desplegarse sobre **un único servidor bare-metal** asignado al **Grupo 9** dentro de la red del centro:

- **Host físico:** `asix` (Servidor 9)
- **IP de gestión del hipervisor:** `192.168.202.9/22`
- **Gateway de aula:** `192.168.200.254`
- **DNS externo autorizado:** `8.8.8.8`
- **IPs públicas/externas adicionales asignadas al grupo:** `192.168.202.79` – `192.168.202.83`
- **Hipervisor instalado:** Proxmox VE 9.2.2

## 3. Servicios obligatorios (Fase 1)
1. **Perímetro y segmentación de red:** Cortafuegos virtual (`FW01` con OPNsense) aislando la red externa (`vmbr0`) de los segmentos internos (`vmbr1` con VLANs).
2. **Identidad, directorio y resolución:** Controladores de dominio redundantes (`DC01` y `DC02` en Windows Server 2025) con Active Directory Domain Services y DNS interno.
3. **Servidores de aplicación e infraestructura Linux:** Servidores base en Ubuntu Server / Debian (`SRV01`, etc.) administrados de forma segura vía SSH.
4. **Almacenamiento compartidos y copias de seguridad:** Servidores de ficheros (`FS01`/`FS02`) y sistema de respaldos (`BKP01` / Proxmox Backup Server).
5. **Previsión para Fase 2:** Reserva de capacidad de cómputo y memoria para automatización, monitorización centralizada y despliegue de un asistente de IA local.

## 4. Criterios de seguridad y diseño
- Ninguna máquina virtual de servicio debe conectarse directamente al puente externo `vmbr0` (excepto la interfaz WAN de `FW01`).
- Política de denegación por defecto en las interfaces internas del cortafuegos (`OPTx`), habilitando únicamente los flujos estrictamente necesarios bajo el principio de mínimo privilegio.
- Eliminación de puntos únicos de fallo (SPOF) a nivel de servicios críticos.
