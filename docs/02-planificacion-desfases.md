# 02. Planificación Inicial y Control de Desfases

## 1. Calendario previsto — Fase 1 (22/09/2026 – 01/12/2026)

| Fecha | Objetivo principal | Tareas previstas | Evidencias / Entregables |
| :--- | :--- | :--- | :--- |
| **22/09/2026** | Inicio y análisis | Análisis del briefing, requisitos, restricciones y creación del repositorio. | Listado de requisitos y estructura inicial. |
| **29/09/2026** | Diseño de arquitectura | Elección de hipervisor, plan de direccionamiento, VLANs y reparto de VMs. | Documento de diseño y diagrama de red. |
| **06/10/2026** | Instalación del hipervisor | Instalación de Proxmox VE 9.2.2, almacenamiento `local-lvm` y redes. | Hipervisor operativo y guía reproducible. |
| **13/10/2026** | Identidad y red | Despliegue de cortafuegos (`FW01`) y controladores de dominio (`DC01`/`DC02`). | Reglas de firewall y servicios AD/DNS. |
| **20/10/2026** | Servicios de aplicación | Despliegue de servidores Linux (`SRV01`), ficheros, web y bases de datos. | Pruebas funcionales y conectividad. |
| **27/10/2026** | Backups y recuperación | Configuración de copias de seguridad y prueba de restauración controlada. | Política de backups y evidencias. |
| **03/11/2026** | Redundancia y HA | Mitigación de puntos únicos de fallo (SPOF) en servicios críticos. | Matriz SPOF y pruebas de fallo. |
| **10/11/2026** | Integración y validación | Pruebas integrales de red, permisos, resolución y servicios. | Checklist de pruebas e incidencias. |
| **17/11/2026** | Documentación técnica | Consolidación de memoria, inventario y anexo de previsión de IA. | Versión completa en repositorio Git. |
| **24/11/2026** | Revisión final | Congelación de versión candidata y preparación de demo. | Guion de defensa y checklist final. |
| **01/12/2026** | Entrega y defensa | Presentación ante tribunal, demo en vivo y defensa de desfases. | Entrega final de Fase 1. |

## 2. Registro de desviaciones y desfases técnicos

| Aspecto | Planificación inicial | Ejecución real | Justificación técnica |
| :--- | :--- | :--- | :--- |
| **DNS del nodo Proxmox** | Usar gateway del aula (`192.168.200.254`) | Cambio a `8.8.8.8` (autorizado) | El DNS del aula no resolvía dominios externos necesarios para actualizar paquetes y descargar ISOs. |
| **Acceso HTTPS a FW01** | Administración directa desde VLAN 10 | Desbloqueo temporal (`pfctl -d`) y regla explícita `TCP 443` para `10.9.10.11` | OPNsense bloquea por defecto el tráfico entrante en interfaces `OPTx`; se aplicó mínimo privilegio. |
| **Versión Ubuntu en SRV01** | Ubuntu Server 24.04 LTS | Ubuntu Server 26.04.1 LTS | Uso de la última LTS disponible y activación explícita de `ssh.service` frente a *socket activation*. |
| **Orden de despliegue** | Despliegue simultáneo de todas las VMs | Despliegue escalonado (`FW01` → `DC01` → `SRV01` → `DC02`) | Priorización del aislamiento de red (`vmbr1`) y redundancia de identidad antes de desplegar servicios secundarios. |
| **Promoción y réplica de DC02** | Segundo controlador sin configurar | Incorporado a `cibernova.local` y replicando via RPC desde `DC01` | Garantiza redundancia activa de Active Directory y DNS en la VLAN 10. |
| **Despliegue de FS01 (VM 104)** | Servidor de ficheros pendiente | VM 104 creada (60 GiB, VLAN 10) con driver `vioscsi` cargado e instalación en curso | Se priorizó la estructura base del servidor de archivos antes de configurar permisos SMB/NTFS. |
