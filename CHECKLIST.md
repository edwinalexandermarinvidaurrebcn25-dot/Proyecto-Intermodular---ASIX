# Checklist de Verificación y Continuidad — Fase 1

## Bloque A: Infraestructura Base y Red (Completado)
- [x] Hipervisor Proxmox VE 9.2.2 operativo en `asix` (`192.168.202.9/22`).
- [x] Bridge externo `vmbr0` aislado de máquinas virtuales de servicio.
- [x] Bridge interno `vmbr1` creado con soporte `VLAN aware`.
- [x] Cortafuegos `FW01` (OPNsense) desplegado con WAN (`192.168.202.79/22`) y `OPT1` (`10.9.10.1/24`).
- [x] Regla de administración segura `G9 - Acceso HTTPS DC01` aplicada con filtrado `pf` activo.
- [x] Salida hacia Internet verificada desde el segmento interno (`10.9.10.0/24`).

## Bloque B: Servicios Core de Identidad y Sistemas (Completado)
- [x] Bosque Active Directory `cibernova.local` promovido en `DC01` (`10.9.10.11/24`).
- [x] Reenviadores DNS configurados (`1.1.1.1`, `8.8.8.8`) y resolución interna verificada.
- [x] Importación automatizada de **89 usuarios** y **10 grupos globales** (`GG_*`).
- [x] Directiva de grupo `G9 - Bloqueo de pantalla` creada y vinculada a `OU=Usuarios`.
- [x] Segundo controlador `DC02` (`10.9.10.12/24`) promovido y replicando vía RPC desde `DC01`.
- [x] Servidor Linux `SRV01` (`10.9.10.21/24`) desplegado con `ssh.service` activo.
- [x] Servidor de ficheros `FS01` (`10.9.10.31/24`) instalado con Windows Server 2025 e incorporado al dominio `cibernova.local`.
- [x] **SRV01 (`10.9.10.21/24`):** DNS persistente en Netplan (`cibernova.local`), Apache2 (`HTTP 200 OK`), SFTP enjaulado (`sftp_cibernova`) y MariaDB (`cibernova_db`) operativos.

## Bloque C: Acciones Pendientes de Cierre
- [ ] **FS01 (VM 104):** Instalar rol **File Server**, crear estructura de carpetas departamentales y asignar permisos NTFS/SMB a los grupos `GG_*`.
- [ ] **DC01 / DC02:** Ejecutar `dcdiag` completo, `repadmin /replsummary` y prueba controlada de caída de un controlador.
- [ ] **FW01 (VM 100):** Completar direccionamiento, ámbitos DHCP y reglas de filtrado para VLAN 20, 30 y 40.
- [ ] **Cliente Windows:** Unir puesto cliente al dominio y validar inicio de sesión, GPO de bloqueo (10 min) y acceso a carpetas compartidas.
- [ ] **Backups:** Configurar copias de seguridad externas (`vzdump` / Proxmox Backup Server) y ejecutar prueba de restauración.
