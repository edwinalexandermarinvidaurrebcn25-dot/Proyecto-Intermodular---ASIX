# Checklist de Verificación y Continuidad — Fase 1

## Bloque A: Infraestructura Base y Red (Completado)
- [x] Hipervisor Proxmox VE 9.2.2 operativo en `asix` (`192.168.202.9/22`).
- [x] Bridge externo `vmbr0` aislado de máquinas virtuales de servicio.
- [x] Bridge interno `vmbr1` creado con soporte `VLAN aware`.
- [x] Cortafuegos `FW01` (OPNsense) desplegado con WAN (`192.168.202.79/22`) y `OPT1` (`10.9.10.1/24`).
- [x] Regla de administración segura `G9 - Acceso HTTPS DC01` aplicada con filtrado `pf` activo.
- [x] Salida hacia Internet verificada desde el segmento interno (`10.9.10.0/24`).

## Bloque B: Servicios Core de Identidad y Sistemas (Completado)
- [x] Bosque Active Directory `cibernova.local` promovido en `DC01` (`10.9.10.11/24`) y replicado en `DC02` (`10.9.10.12/24`).
- [x] Reenviadores DNS configurados (`1.1.1.1`, `8.8.8.8`), registro `web.cibernova.local` (`10.9.10.21`) activo y resolución interna verificada.
- [x] Importación automatizada de **89 usuarios** y **10 grupos globales** (`GG_*`).
- [x] Directivas de grupo activas: `G9 - Bloqueo de pantalla` (10 min) y `G9 - Mapeo departamentos FS01` (unidad `R:` vía `NETLOGON\G9_Map_Dpt.ps1`).
- [x] Servicio **DHCP corporativo en alta disponibilidad** (`G9-DHCP-HA` Failover 50/50 entre `DC01` y `DC02`, ámbito `10.9.10.100–200` activo en VLAN 10).
- [x] Servidor Linux `SRV01` (`10.9.10.21/24`) operativo con **Apache2 + PHP 8.5 + MariaDB** (`cibernova`, `bdd.php`), portal intranet corporativo (`index.html`), **HTTPS/TLS** (`443`) y **SFTP Chroot** (`sftpuser` verificado al 100 % en `/upload`).
- [x] Servidor de ficheros `FS01` (`10.9.10.31/24`) operativo con canal seguro reparado, 10 recursos SMB/NTFS (`GG_*`), **10 cuotas duras FSRM de 2 GiB**, **Shadow Copies** (manual + tarea diaria 18:00) y **backup programado en Proxmox** (`16:00`, ZSTD).
- [x] Acceso administrativo SSH a `SRV01` bastionado mediante Destination NAT (`2222 -> 10.9.10.21:22`) restringido por IP de origen (`192.168.200.8/32`) en `FW01`.

## Bloque C: Acciones Pendientes de Cierre
- [ ] **Proxmox Backups:** Confirmar `TASK OK` del backup de `VM 104 (FS01)`, programar backup de `VM 102 (SRV01)`, añadir destino externo y ejecutar prueba de restauración.
- [ ] **Validación con Cliente Windows (VLAN 10):** Unir puesto cliente al dominio, verificar concesión IP por DHCP Failover, inicio de sesión de usuario ordinario (`begona.munoz`), montaje automático de unidad `R:` y prueba positiva/negativa de permisos SMB.
- [ ] **Comprobaciones finales de HA y FS01:** Verificar `Get-DhcpServerv4Failover` (`State = Normal`), caída controlada de un DC/DHCP, ejecución de la tarea `G9 - Shadow Copy FS01` (18:00) y evaluación de DFS.
- [ ] **FW01 (VM 100):** Completar direccionamiento y reglas de filtrado para VLAN 20, 30 y 40.
