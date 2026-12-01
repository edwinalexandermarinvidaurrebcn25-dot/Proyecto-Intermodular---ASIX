# Proyecto Intermodular ASIX — CiberNova Solutions (Grupo 9)

- **Integrantes:** Edwin Alexander | Gaya Tazairt
- **Nodo físico asignado:** Servidor 9 (`asix` — `192.168.202.9/22`)
- **Hipervisor:** Proxmox VE 9.2.2
- **Fase actual:** Fase 1 — Infraestructura y virtualización

## Inventario de Máquinas Virtuales (Estado Real)

| VM ID | Nombre | Sistema Operativo | vCPU / RAM / Disco | Red / VLAN | IP Asignada | Estado |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **100** | `FW01` | OPNsense (FreeBSD) | 2 vCPU / 4 GiB / 32 GiB | WAN (`vmbr0`) / OPT1 (`vmbr1`, VLAN 10) | WAN: `192.168.202.79/22`<br>OPT1: `10.9.10.1/24` | Operativo (`pf` activo) |
| **101** | `DC01` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.11/24` | Operativo (AD/DNS primario) |
| **102** | `SRV01` | Ubuntu Server 26.04.1 LTS | 2 vCPU / 4 GiB / 40 GiB | `vmbr1` (VLAN 10) | `10.9.10.21/24` | Operativo (SSH activo) |
| **103** | `DC02` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.12/24` *(prevista)* | Instalado (pendiente promo AD) |
| **104+** | `FS01/FS02/DB/WEB` | WinServer 2025 / Debian 13 | Por dimensionar | `vmbr1` (VLAN 20/30) | Segmentos `10.9.20.0/24` y `10.9.30.0/24` | Planificado |
