# Changelog — CiberNova Solutions (Grupo 9)

Todos los cambios relevantes en la infraestructura virtualizada, servicios core y documentación técnica se registran en este archivo.

## [1.0.0-fase1] - 2026-12-01

### Añadido (Added)
- **Hipervisor y red base:** Despliegue de Proxmox VE 9.2.2 sobre nodo `asix` (`192.168.202.9/22`), almacenamiento `local-lvm` y conmutador interno VLAN-aware `vmbr1`.
- **Seguridad perimetral (`FW01` - VM 100):** Instalación de OPNsense, regla `G9 - Acceso HTTPS DC01` en `OPT1` (`10.9.10.11/32` → `TCP 443`) y regla de salida WAN verificada.
- **Identidad y Directorio (`DC01` - VM 101):** Promoción del bosque `cibernova.local`, configuración de reenviadores DNS (`1.1.1.1`, `8.8.8.8`), importación automatizada de **89 usuarios** desde CSV y creación de **10 grupos de seguridad globales** (`GG_*`).
- **Directivas de Grupo (GPO):** Creación y vinculación de la política `G9 - Bloqueo de pantalla` (600 s de inactividad) sobre `OU=Usuarios`.
- **Servidor Linux (`SRV01` - VM 102):** Despliegue de Ubuntu Server 26.04.1 LTS (`10.9.10.21/24`), activación permanente de `ssh.service` y resolución DNS hacia `cibernova.local`.
- **Redundancia AD/DNS (`DC02` - VM 103):** Despliegue de Windows Server 2025 (`10.9.10.12/24`), incorporación al dominio, promoción como controlador adicional y verificación de replicación entrante RPC (`repadmin /showrepl`).
- **Servidor de Ficheros (`FS01` - VM 104):** Alta de máquina virtual (60 GiB, `VirtIO SCSI`, VLAN 10) e inicio de instalación de Windows Server 2025.
- **Infraestructura como Código (`scripts/`):** Publicación de scripts limpios de PowerShell (`ad-import-users.ps1`, `ad-create-gpo-lockscreen.ps1`) y Bash (`srv01-network-dns.sh`).

### Corregido (Fixed)
- Resolución DNS externa en el host Proxmox mediante cambio a `8.8.8.8`.
- Encaminamiento de consultas `.local` en `systemd-resolved` (`~cibernova.local`) manteniendo `Default Route: yes` en `SRV01`.
- Carga de controladores paravirtualizados `VirtIO` (`amd64\2k25` y `Guest Tools`) en `DC02` y `FS01`.
