# 04. Despliegue del Hipervisor y Cortafuegos (FW01)

## 1. Hipervisor Bare-Metal (Proxmox VE 9.2.2)

- **Nodo:** `asix` (2× Intel Xeon E5-2650 v2, 32 hilos, 125,84 GiB RAM)
- **Almacenamiento:**
  - `local`: 100,88 GB (almacenamiento de imágenes ISO y plantillas).
  - `local-lvm`: 1,64 TB sobre controladora PERC H710 (discos virtuales de las VMs).
- **Red y resolución:**
  - `vmbr0`: IP estática `192.168.202.9/22`, Gateway `192.168.200.254`.
  - DNS configurado en `8.8.8.8` tras detectar fallo de resolución en el DNS local del laboratorio.
  - `vmbr1`: bridge interno VLAN-aware creado para el tráfico segmentado de las VMs.

## 2. Cortafuegos Perimetral e Interno — FW01 (VM 100)

- **Sistema:** OPNsense (FreeBSD) — 2 vCPU, 4096 MiB RAM, 32 GiB disco.
- **Interfaces asignadas:**
  - `WAN` (`vtnet1` → `vmbr0`): `192.168.202.79/22`
  - `OPT1` (`vtnet0_vlan10` → `vmbr1`, Tag 10): `10.9.10.1/24`

### Regla de administración segura en `OPT1`
Dado que OPNsense bloquea por defecto todo el tráfico entrante en interfaces `OPTx`, se realizó un desbloqueo temporal mediante consola (`pfctl -d`) para configurar y aplicar una regla explícita bajo principio de mínimo privilegio, manteniendo el motor `pf` activo en producción:

| Parámetro | Valor configurado |
| :--- | :--- |
| **Action** | `Pass` |
| **Interface** | `OPT1` (`vtnet0_vlan10` - VLAN 10) |
| **Direction** | `in` |
| **Protocol** | `IPv4 TCP` |
| **Source** | `Single host or Network` → `10.9.10.11/32` (`DC01`) |
| **Source Port** | `any` |
| **Destination** | `OPT1 address` (`10.9.10.1`) |
| **Destination Port** | `HTTPS (443)` |
| **Description** | `G9 - Acceso HTTPS DC01` |

### Verificación de conectividad y salida WAN
- **Administración local:** Desde `DC01` (`10.9.10.11`), el comando `Test-NetConnection 10.9.10.1 -Port 443` devuelve `TcpTestSucceeded : True` con `pf` activo.
- **Salida hacia Internet:** Tras habilitar la regla de salida para el segmento de servidores, `Test-NetConnection 1.1.1.1 -Port 443` desde `DC01` devuelve `TcpTestSucceeded : True`, permitiendo la resolución externa mediante reenviadores DNS (`1.1.1.1`, `8.8.8.8`) y la salida ICMP (`ping -c 3 1.1.1.1` con 0 % pérdida) desde `SRV01`.
