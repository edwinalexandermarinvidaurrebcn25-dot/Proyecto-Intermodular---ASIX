# 05. Servicios de Identidad (AD/DNS) y Servidores Desplegados

## 1. Controlador Principal — DC01 (`10.9.10.11/24`)
- **Dominio y Bosque:** `cibernova.local` (Nivel funcional Windows Server 2025, Catálogo Global y DNS integrados).
- **Resolución DNS:** Reenviadores configurados hacia `1.1.1.1` y `8.8.8.8` (`Set-DnsServerForwarder`), resolviendo tanto registros internos (`dc01.cibernova.local`) como dominios externos.
- **Automatización de identidades (PowerShell + CSV):**
  - Importación mediante `usuarios_cibernova.csv` (codificación UTF-8, delimitador `;`) creando **89 cuentas de usuario** habilitadas (`Enabled=True`) en `OU=Usuarios,DC=cibernova,DC=local`.
  - Creación de **10 grupos de seguridad globales** en `OU=Grupos,DC=cibernova,DC=local` con 89 pertenencias totales: `GG_Direccion` (4), `GG_Administracion` (7), `GG_RRHH` (5), `GG_Comercial` (12), `GG_Marketing` (6), `GG_Consultoria` (20), `GG_Desarrollo` (16), `GG_Sistemas` (6), `GG_Soporte` (9) y `GG_Legal` (4).
- **Directiva de Grupo (GPO):**
  - Política **`G9 - Bloqueo de pantalla`** vinculada a `OU=Usuarios,DC=cibernova,DC=local` (`ScreenSaveActive=1`, `ScreenSaveTimeOut=600`, `ScreenSaverIsSecure=1`, `SCRNSAVE.EXE=scrnsave.scr`).

## 2. Controlador Secundario y Réplica — DC02 (`10.9.10.12/24`)
- **Despliegue:** VM 103 (Windows Server 2025, `q35`, `OVMF UEFI`, `TPM 2.0`, drivers `VirtIO` de disco y red).
- **Promoción y réplica:** Incorporado a `cibernova.local` y promovido como controlador de dominio adicional con DNS y Catálogo Global.
- **Verificación:** `Get-ADDomainController -Filter *` lista ambos controladores (`.11` y `.12`) y `repadmin /showrepl` confirma replicación entrante exitosa vía RPC desde `DC01` para las particiones de dominio, `Configuration`, `Schema` y `DomainDnsZones`.

## 3. Servidor Linux — SRV01 (`10.9.10.21/24`)
- **Despliegue y red:** VM 102 (Ubuntu Server 26.04.1 LTS, 2 vCPU, 4 GiB RAM, 40 GiB disco `VirtIO SCSI`). Resolución DNS persistente configurada mediante **Netplan** y `systemd-resolved` apuntando a `10.9.10.11` y `10.9.10.12` (`~cibernova.local`), verificando tanto resolución interna (`dc01.cibernova.local`) como salida externa (`1.1.1.1`).
- **Acceso remoto (`SSH`):** `ssh.service` habilitado (`active (running)` en puerto TCP 22).
- **Servidor Web (`Apache2`):** Apache `2.4.66` instalado y activo (`HTTP/1.1 200 OK`), sirviendo la intranet corporativa de verificación en `http://10.9.10.21`.
- **Transferencia segura (`SFTP`):** Subsistema `internal-sftp` configurado bajo aislamiento *Chroot* (`/srv/sftp/sftp_cibernova/archivos`) para el grupo `sftpusers` y usuario sin shell `/usr/sbin/nologin` (`sftp_cibernova`).
- **Base de datos (`MariaDB`):** `mariadb-server` `11.8.6` activo en `127.0.0.1:3306` con base de datos corporativa `cibernova_db` (`utf8mb4`) creada.

## 4. Servidor de Ficheros — FS01 (`10.9.10.31/24`)
- **Despliegue y dominio:** VM 104 (Windows Server 2025, 2 vCPU, 4 GiB RAM, 60 GiB disco `VirtIO SCSI`, `vmbr1` VLAN 10). Controladores `VirtIO` instalados (`ifIndex 6`, 10 Gbps), IP fija `10.9.10.31/24` y canal seguro de dominio reparado (`Test-ComputerSecureChannel -Repair` → `True`).
- **Recursos SMB y permisos NTFS:** Rol `FS-FileServer` activo con 10 carpetas departamentales bajo `C:\CiberNova\Departamentos\` publicadas como recursos SMB (`\\FS01\<Departamento>`) con enumeración basada en acceso (`AccessBased`), permisos `Change` (SMB) y `Modify` sin herencia (NTFS) asignados a cada grupo global `GG_*`.
- **Respaldo:** Característica `Windows-Server-Backup` instalada (pendiente configurar destino externo y prueba de restauración).
