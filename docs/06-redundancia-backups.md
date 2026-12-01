# 06. Análisis de Puntos Únicos de Fallo (SPOF) y Copias de Seguridad

## 1. Matriz de Redundancia y Puntos Únicos de Fallo (SPOF)

| Servicio / Componente | Estado actual | Riesgo / Limitación identificada | Medida aplicada o planificada |
| :--- | :--- | :--- | :--- |
| **Identidad y DNS (`cibernova.local`)** | Redundado a nivel de VM (`DC01` + `DC02`) | Ambos residen en el mismo nodo físico (`asix`). | Réplica activa AD/DNS entre `DC01` (`.11`) y `DC02` (`.12`). Pendiente prueba de conmutación ante caída de un DC. |
| **Almacenamiento de ficheros (`FS01`)** | VM 104 en instalación | Servicio único hasta desplegar réplica. | Uso de grupos `GG_*` para permisos NTFS/SMB y despliegue previsto de `FS02` / DFS. |
| **Perímetro (`FW01`) e Hipervisor (`asix`)** | Nodo bare-metal único | Hardware único compartido en laboratorio. | Aislamiento estricto en `vmbr1`, control de reglas `pf` y copias de seguridad externas de VMs. |

## 2. Política de Copias de Seguridad y Recuperación
- **Diferenciación técnica:** Los *snapshots* de Proxmox se emplean exclusivamente como puntos de restauración rápidos antes de cambios críticos en laboratorio, sin sustituir a una copia de seguridad externa.
- **Plan de respaldo:** Exportación programada de volcados completos (`vzdump`) de las VMs críticas (`FW01`, `DC01`, `DC02`, `SRV01`, `FS01`) y despliegue previsto de **Proxmox Backup Server (`BKP01`)** con prueba verificada de restauración.
