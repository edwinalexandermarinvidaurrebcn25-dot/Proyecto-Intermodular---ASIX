# Proyecto Intermodular ASIX — CiberNova Solutions (Grupo 9)

> **Estado del Proyecto:** 🟢 Proxmox VE 9.2.2 (`asix`) · 🛡️ OPNsense (`pf` + NAT Bastionado) · 🏢 AD DS `cibernova.local` + DHCP Failover (`DC01`/`DC02`) · 🐧 Ubuntu 26.04.1 (`SRV01` HTTP/HTTPS/PHP/MariaDB/SFTP) · 📂 File Server (`FS01` SMB/FSRM/VSS) · 📦 Release `v1.2.0-fase1`

- **Integrantes:** Edwin Alexander | Gaya Tazairt
- **Nodo físico asignado:** Servidor 9 (`asix` — `192.168.202.9/22`)
- **Dominio Active Directory:** `cibernova.local` (89 usuarios, 10 grupos `GG_*`, GPO bloqueo + mapeo unidad `R:`, réplica RPC y DHCP Failover `50/50`)
- **Fase actual:** Fase 1 — Infraestructura y virtualización (Capítulos 1–71 documentados)

---

## Estructura del Repositorio

- **`docs/`**: Memoria técnica modular en Markdown ([01](docs/01-analisis-requisitos.md) – [08](docs/08-manual-operacion-runbook.md)) y diagrama de arquitectura Mermaid.
- **`scripts/`**: Automatización en PowerShell (`ad-import-users.ps1`, `ad-create-gpo-lockscreen.ps1`, `fs01-create-shares.ps1`), Bash (`srv01-network-dns.sh`, `srv01-deploy-services.sh`) y portal web corporativo (`index.html`).
- **`CHECKLIST.md`**: Lista de control de hitos completados y tareas pendientes de cierre.
- **`CHANGELOG.md`**: Registro cronológico de versiones y cambios de infraestructura.
- **`Releases` (`v1.2.0-fase1`)**: Memorias técnicas completas exportadas en PDF con todas las evidencias gráficas (Capítulos 1–71).

---

## Inventario de Máquinas Virtuales (Estado Verificado)

| VM ID | Nombre | Sistema Operativo | vCPU / RAM / Disco | Red / VLAN | IP Asignada | Estado Verificado |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **100** | `FW01` | OPNsense (FreeBSD) | 2 vCPU / 4 GiB / 32 GiB | WAN (`vmbr0`) / OPT1 (`vmbr1`, VLAN 10) | WAN: `192.168.202.79/22`<br>OPT1: `10.9.10.1/24` | Operativo (`pf` activo, HTTPS `DC01`, NAT SSH bastionado por IP origen `192.168.200.8/32`) |
| **101** | `DC01` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.11/24` | Operativo (AD DS `cibernova.local`, DNS `web.cibernova.local`, DHCP Failover 50/50, GPO bloqueo + unidad `R:`) |
| **102** | `SRV01` | Ubuntu Server 26.04.1 LTS | 2 vCPU / 4 GiB / 40 GiB | `vmbr1` (VLAN 10) | `10.9.10.21/24` | Operativo (Apache2 HTTP/HTTPS TLS, PHP 8.5 + PDO MariaDB, Portal Intranet, SFTP Chroot verificado) |
| **103** | `DC02` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.12/24` | Operativo (DC adicional, DNS, réplica RPC y servidor DHCP asociado `G9-DHCP-HA`) |
| **104** | `FS01` | Windows Server 2025 | 2 vCPU / 4 GiB / 60 GiB | `vmbr1` (VLAN 10) | `10.9.10.31/24` | Operativo (File Server, 10 shares SMB/NTFS `GG_*`, 10 cuotas FSRM 2 GiB, VSS diario 18:00, Backup Proxmox 16:00) |
