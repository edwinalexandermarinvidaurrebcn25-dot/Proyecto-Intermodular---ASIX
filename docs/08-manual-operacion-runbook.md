# 08. Manual de Operación y Respuesta ante Incidentes (Runbook)

## 1. Verificación del Cortafuegos Perimetral (`FW01` — OPNsense)
- **Comprobar estado del motor de filtrado (`pf`):**
  Acceder a consola de `FW01` (opción `8) Shell`) y ejecutar:
  ```sh
  pfctl -s info | head -n 5
  ```
  *Estado esperado:* `Status: Enabled`. **Nunca** dejar `pfctl -d` activo fuera de una ventana de diagnóstico autorizada.
- **Comprobar interfaz VLAN 10 (`OPT1`):**
  ```sh
  ifconfig vtnet0_vlan10
  ```
  *Estado esperado:* `status: active`, IP `10.9.10.1 netmask 0xffffff00`.

## 2. Verificación de Active Directory y Réplica (`DC01` y `DC02`)
- **Comprobar disponibilidad de controladores de dominio:**
  ```powershell
  Get-ADDomainController -Filter * | Select-Object Hostname, IPv4Address, Site
  ```
  *Estado esperado:* `DC01.cibernova.local` (`10.9.10.11`) y `DC02.cibernova.local` (`10.9.10.12`) operativos.
- **Comprobar estado de replicación entre controladores:**
  ```powershell
  repadmin /showrepl
  repadmin /replsummary
  ```
  *Estado esperado:* `0` errores en particiones `DC=cibernova,DC=local`, `Configuration`, `Schema`, `DomainDnsZones` y `ForestDnsZones`.
- **Comprobar resolución DNS interna y reenviadores:**
  ```powershell
  nslookup dc01.cibernova.local 10.9.10.11
  nslookup dc02.cibernova.local 10.9.10.12
  nslookup google.com 10.9.10.11
  ```

## 3. Verificación del Servidor Linux (`SRV01` — Ubuntu Server)
- **Comprobar servicio SSH y puertos en escucha:**
  ```bash
  sudo systemctl status ssh
  ss -tlnp | grep :22
  ```
- **Comprobar resolución DNS interna y salida WAN:**
  ```bash
  resolvectl status ens18
  resolvectl query dc01.cibernova.local
  ping -c 3 1.1.1.1
  ```

## 4. Protocolo antes de realizar cambios críticos
1. Crear un **Snapshot** previo en Proxmox (`VM → Snapshots → Take Snapshot`) indicando fecha y motivo.
2. Aplicar el cambio de forma controlada.
3. Validar conectividad y logs antes de eliminar el snapshot temporal.
