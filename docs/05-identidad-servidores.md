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

## 3. Servidor Linux de Servicios — SRV01 (`10.9.10.21/24`)
- **Despliegue y red:** VM 102 (Ubuntu Server 26.04.1 LTS, 2 vCPU, 4 GiB RAM, 40 GiB disco `VirtIO SCSI`, `vmbr1` VLAN 10). IP estática `10.9.10.21/24` y DNS persistente vía Netplan apuntando a `10.9.10.11` y `10.9.10.12` (`cibernova.local`). Registro DNS interno `web.cibernova.local` activo.
- **Servicios desplegados y verificados:**
  - **Apache2 (`2.4.66`) + PHP (`8.5`):** Portal intranet corporativo (`index.html`), integración PHP–MariaDB mediante PDO (`bdd.php`) y cifrado **HTTPS (TCP 443)** mediante certificado TLS autofirmado (`/etc/ssl/certs/cibernova.crt`).
  - **SFTP restringido (`Chroot`):** Aislamiento *ChrootDirectory* en `/srv/sftp/cibernova` con carpeta de transferencia `/upload` y transferencia verificada al 100 % desde `DC01`.
  - **MariaDB (`11.8.6`):** Motor relacional activo en `127.0.0.1:3306` con bases de datos `cibernova_db` y `cibernova` (`utf8mb4`).

## 4. Servidor de Ficheros — FS01 (`10.9.10.31/24`)
- **Despliegue y dominio:** VM 104 (Windows Server 2025, 2 vCPU, 4 GiB RAM, 60 GiB disco `VirtIO SCSI`, `vmbr1` VLAN 10). Controladores `VirtIO` instalados (`ifIndex 6`, 10 Gbps), IP fija `10.9.10.31/24` y canal seguro de dominio reparado (`Test-ComputerSecureChannel -Repair` → `True`).
- **Recursos SMB, permisos NTFS y cuotas FSRM:** Rol `FS-FileServer` activo con 10 carpetas departamentales bajo `C:\CiberNova\Departamentos\` publicadas como recursos SMB (`\\FS01\<Departamento>`, `AccessBased`), permisos `Change` (SMB) y `Modify` sin herencia (NTFS) asignados a cada grupo `GG_*`, y **10 cuotas duras (*Hard Limit*) de 2 GiB** configuradas mediante **FSRM**.
- **Respaldo y recuperación:** **Shadow Copies (VSS)** activadas (5 GB) con tarea programada diaria a las 18:00 (`G9 - Shadow Copy FS01`), rol `Windows-Server-Backup` instalado y tarea diaria de respaldo en Proxmox (`G9 - Backup FS01`, 16:00, ZSTD, `Keep last: 2`).

