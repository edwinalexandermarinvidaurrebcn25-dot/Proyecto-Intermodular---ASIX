# Proyecto Intermodular ASIX — CiberNova Solutions (Grupo 9)

- **Integrantes:** Edwin Alexander | Gaya Tazairt
- **Nodo físico asignado:** Servidor 9 (`asix` — `192.168.202.9/22`)
- **Hipervisor:** Proxmox VE 9.2.2
- **Dominio Active Directory:** `cibernova.local`
- **Fase actual:** Fase 1 — Infraestructura y virtualización (Capítulos 1–47 documentados)

## Inventario de Máquinas Virtuales (Estado Verificado)

| VM ID | Nombre | Sistema Operativo | vCPU / RAM / Disco | Red / VLAN | IP Asignada | Estado Verificado |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **100** | `FW01` | OPNsense (FreeBSD) | 2 vCPU / 4 GiB / 32 GiB | WAN (`vmbr0`) / OPT1 (`vmbr1`, VLAN 10) | WAN: `192.168.202.79/22`<br>OPT1: `10.9.10.1/24` | Operativo (`pf` activo, HTTPS DC01 y salida WAN) |
| **101** | `DC01` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.11/24` | Operativo (AD DS `cibernova.local`, DNS, 89 usuarios, 10 grupos, GPO) |
| **102** | `SRV01` | Ubuntu Server 26.04.1 LTS | 2 vCPU / 4 GiB / 40 GiB | `vmbr1` (VLAN 10) | `10.9.10.21/24` | Operativo (SSH:22 activo, DNS `cibernova.local` probado en sesión) |
| **103** | `DC02` | Windows Server 2025 | 4 vCPU / 8 GiB / 80 GiB | `vmbr1` (VLAN 10) | `10.9.10.12/24` | Operativo (DC adicional, DNS, réplica RPC desde `DC01` verificada) |
| **104** | `FS01` | Windows Server 2025 | 2 vCPU / 4 GiB / 60 GiB | `vmbr1` (VLAN 10) | `10.9.10.31/24` *(prevista)* | Instalación de SO iniciada (pendiente IP fija, unión a dominio y SMB) |
