# Proyecto Intermodular ASIX — CiberNova Solutions (Grupo 9)

> **Estado del Proyecto:** 🟢 Proxmox VE 9.2.2 (`asix`) · 🛡️ OPNsense (`pf` activo) · 🏢 AD DS `cibernova.local` (Réplica `DC01`/`DC02`) · 🐧 Ubuntu 26.04.1 (`SRV01`) · 📂 File Server (`FS01`) · 📦 Release `v1.0.0-fase1`

- **Integrantes:** Edwin Alexander | Gaya Tazairt
- **Nodo físico asignado:** Servidor 9 (`asix` — `192.168.202.9/22`)
- **Dominio Active Directory:** `cibernova.local` (89 usuarios, 10 grupos `GG_*`, GPO activa y réplica RPC entre `DC01` y `DC02`)
- **Fase actual:** Fase 1 — Infraestructura y virtualización (Capítulos 1–56 documentados)

---

## Estructura del Repositorio

- **`docs/`**: Memoria técnica modular en Markdown ([01](docs/01-analisis-requisitos.md) – [08](docs/08-manual-operacion-runbook.md)) y diagrama de arquitectura Mermaid.
- **`scripts/`**: Automatización en PowerShell (`ad-import-users.ps1`, `ad-create-gpo-lockscreen.ps1`, `fs01-create-shares.ps1`) y Bash (`srv01-network-dns.sh`, `srv01-deploy-services.sh`).
- **`CHECKLIST.md`**: Lista de control de hitos completados y tareas pendientes de cierre.
- **`CHANGELOG.md`**: Registro cronológico de versiones y cambios de infraestructura.
- **`Releases` (`v1.0.0-fase1`)**: Memorias técnicas completas exportadas en PDF con todas las evidencias gráficas.

---

## Inventario de Máquinas Virtuales (Estado Verificado)

| VM ID | Nombre | Sistema Operativo | vCPU / RAM / Disco | Red / VLAN | IP Asignada | Estado Verificado |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **100** | `FW01` | OPNsense (FreeBSD) | 2 vCPU / 4 GiB / 32 GiB | WAN (`vmbr0`) / OPT1 (`vmbr1`, VLAN 10) | WAN: `192.168.202.79/22`<br>OPT1: `10.9.10.1/24` | Operativo (`pf` activo, HTTPS DC01 y salida WAN) |
| **101** | `DC01` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.11/24` | Operativo (AD DS `cibernova.local`, DNS, 89 usuarios, 10 grupos, GPO) |
| **102** | `SRV01` | Ubuntu Server 26.04.1 LTS | 2 vCPU / 4 GiB / 40 GiB | `vmbr1` (VLAN 10) | `10.9.10.21/24` | Operativo (SSH, DNS Netplan, Apache2, SFTP Chroot y MariaDB) |
| **103** | `DC02` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.12/24` | Operativo (DC adicional, DNS, réplica RPC desde `DC01` verificada) |
| **104** | `FS01` | Windows Server 2025 | 2 vCPU / 4 GiB / 60 GiB | `vmbr1` (VLAN 10) | `10.9.10.31/24` | Operativo (File Server, 10 recursos SMB/NTFS `GG_*`, Windows Server Backup instalado) |
