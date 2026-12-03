## [1.2.0-fase1] - 2026-12-03

### Añadido (Added)
- **Alta Disponibilidad DHCP (`DC01` + `DC02`):**
  - Instalación y autorización del rol DHCP en ambos controladores (`10.9.10.11` y `10.9.10.12`) verificando ausencia de DHCP duplicado en `FW01`.
  - Creación del ámbito corporativo `10.9.10.0/24` (rango `10.9.10.100–200`, router `.1`, DNS `.11/.12`) y relación **DHCP Failover 50/50** (`G9-DHCP-HA`).
- **Automatización de Unidades de Red (`GPO`):**
  - Creación y vinculación a `OU=Usuarios` de la directiva **`G9 - Mapeo departamentos FS01`**, ejecutando `\\cibernova.local\NETLOGON\G9_Map_Dpt.ps1` para asignar automáticamente la unidad **`R:`** según pertenencia a grupos `GG_*`.
- **Protección de Datos y Cuotas en `FS01` (VM 104):**
  - Configuración mediante **FSRM** de **10 cuotas duras (*Hard Limit*) de 2 GiB** sobre las carpetas departamentales en `C:\CiberNova\Departamentos\`.
  - Habilitación de **Shadow Copies (VSS)** con almacenamiento de 5 GB, instantánea inicial verificada y tarea programada diaria a las 18:00 (`G9 - Shadow Copy FS01`).
  - Creación en Proxmox VE (`asix`) de tarea diaria de respaldo (`G9 - Backup FS01`, 16:00, modo `Snapshot`, compresión `ZSTD`, retención `Keep last: 2`).
- **Stack Web, PHP, MariaDB, HTTPS y Portal Corporativo en `SRV01` (VM 102):**
  - Alta del registro DNS **`web.cibernova.local`** (`10.9.10.21`) en Active Directory.
  - Despliegue de **PHP 8.5 + PDO MariaDB** (`cibernova`, `bdd.php`), portal intranet corporativo en HTML5/CSS3 (`scripts/index.html`) y **HTTPS (TCP 443)** con certificado TLS autofirmado validado desde `DC01`.
  - Validación de transferencia de archivos SFTP con usuario restringido `sftpuser` en `/srv/sftp/cibernova/upload` (`put prueba_sftp.txt` al 100 %).
- **Seguridad Perimetral (`FW01`):**
  - Regla *Destination NAT* (`2222 -> 10.9.10.21:22`) restringida por IP de origen (`192.168.200.8/32`) para administración remota segura por SSH.

# Changelog — CiberNova Solutions (Grupo 9)

Todos los cambios relevantes en la infraestructura virtualizada, servicios core y documentación técnica se registran en este archivo.

## [1.1.0-fase1] - 2026-12-03

### Añadido (Added)
- **Servicios de Aplicación Linux (`SRV01` - VM 102):**
  - Instalación y puesta en marcha de **Apache HTTP Server `2.4.66`** sirviendo la intranet corporativa (`HTTP/1.1 200 OK` en `http://10.9.10.21`).
  - Configuración del servicio seguro **SFTP enjaulado (`ChrootDirectory`)** para el grupo `sftpusers` y usuario dedicado `sftp_cibernova` (`/usr/sbin/nologin`) en `/srv/sftp/sftp_cibernova/archivos`.
  - Instalación de **MariaDB Server `11.8.6`** activo en `127.0.0.1:3306` y creación de la base de datos `cibernova_db` (`utf8mb4`).
- **Servidor de Ficheros (`FS01` - VM 104):**
  - Instalación de controladores `VirtIO` (`ifIndex 6`, 10 Gbps), asignación de IP estática `10.9.10.31/24` e incorporación al dominio `cibernova.local`.
  - Habilitación del rol **`FS-FileServer`** y creación automatizada de **10 carpetas departamentales** (`C:\CiberNova\Departamentos\<Departamento>`) publicadas como recursos SMB con enumeración basada en acceso (`AccessBasedEnumeration`).
  - Asignación de permisos complementarios **NTFS (`Modify` sin herencia)** y **SMB (`Change`)** vinculados a los 10 grupos globales `GG_*` de Active Directory.
  - Instalación de la característica **Windows Server Backup** (`Windows-Server-Backup`).
- **Automatización (`scripts/`):** Incorporación de `srv01-deploy-services.sh` y `fs01-create-shares.ps1`.

### Corregido (Fixed)
- **Persistencia DNS en `SRV01`:** Configuración permanente mediante `netplan set` y `netplan apply` apuntando a `10.9.10.11` y `10.9.10.12` (`cibernova.local`).
- **Canal seguro en `FS01`:** Reparación de la relación de confianza con Active Directory mediante `Test-ComputerSecureChannel -Repair` (`True`) tras reinicio de controladores de dominio.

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
