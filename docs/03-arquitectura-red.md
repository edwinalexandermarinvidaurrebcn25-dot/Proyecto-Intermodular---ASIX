# 03. Arquitectura de Red y Direccionamiento

## 1. Topología lógica y segmentación (VLANs)

La red se estructura mediante dos conmutadores virtuales (bridges) en Proxmox VE para garantizar el aislamiento total entre el entorno de laboratorio del centro educativo y la infraestructura corporativa interna de **CiberNova Solutions**:

- **`vmbr0` (Red Externa / Aula):** conectado a la interfaz física `nic0` del nodo `asix` (`192.168.202.9/22`). Únicamente aloja la gestión del hipervisor y la interfaz `WAN` del cortafuegos `FW01` (`192.168.202.79/22`).
- **`vmbr1` (Red Interna Corporativa — VLAN-aware):** bridge aislado sin interfaz física directa, encargado de conmutar el tráfico interno etiquetado por VLANs hacia el cortafuegos `FW01`.

### Plan de direccionamiento por segmentos

| VLAN ID | Nombre del segmento | Subred / Máscara | Puerta de enlace (FW01) | Equipos asignados |
| :--- | :--- | :--- | :--- | :--- |
| **10** | Administración y Servicios Core | `10.9.10.0/24` | `10.9.10.1` (`OPT1`) | `DC01` (`.11`), `DC02` (`.12`), `SRV01` (`.21`), `FS01` (`.31` prevista) |
| **20** | Servidores de Aplicación y Datos | `10.9.20.0/24` | `10.9.20.1` (`OPT2`) | `FS02`, Bases de datos (planificado) |
| **30** | DMZ (Servicios Publicados) | `10.9.30.0/24` | `10.9.30.1` (`OPT3`) | Servidor Web / SFTP (planificado) |
| **40** | Gestión, Monitorización e IA | `10.9.40.0/24` | `10.9.40.1` (`OPT4`) | `BKP01`, Monitorización, Nodo IA (Fase 2) |

## 2. Diagrama de arquitectura (Estado actual)

```mermaid
flowchart TB
    WAN["Red Externa / Aula<br/>192.168.200.0/22<br/>GW: 192.168.200.254"]

    subgraph BARE["Servidor Bare-Metal: asix (192.168.202.9/22) — Proxmox VE 9.2.2"]
        direction TB
        VMBR0["Bridge vmbr0 (nic0)<br/>Gestión Proxmox + Salida WAN"]

        subgraph FW["VM 100: FW01 (OPNsense)"]
            FW_WAN["WAN: 192.168.202.79/22"]
            FW_OPT1["OPT1 (VLAN 10): 10.9.10.1/24<br/>Regla Pass TCP 443 DC01 + Salida WAN"]
        end

        subgraph VMBR1["Bridge Interno vmbr1 (VLAN-aware)"]
            subgraph VLAN10["VLAN 10 — Administración y Servicios Core (10.9.10.0/24)"]
                DC01["VM 101: DC01<br/>Windows Server 2025<br/>10.9.10.11/24 (AD/DNS)"]
                DC02["VM 103: DC02<br/>Windows Server 2025<br/>10.9.10.12/24 (DC Réplica)"]
                SRV01["VM 102: SRV01<br/>Ubuntu Server 26.04.1<br/>10.9.10.21/24 (SSH:22)"]
                FS01["VM 104: FS01<br/>Windows Server 2025<br/>10.9.10.31/24 (En instalación)"]
            end
        end
    end

    WAN <--> VMBR0
    VMBR0 <--> FW_WAN
    FW_OPT1 <--> VLAN10
```
