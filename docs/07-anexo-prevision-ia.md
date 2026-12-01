# 07. Anexo: Previsión de Recursos para Servicios de IA (Fase 2)

## 1. Objetivo del servicio en Fase 2
Despliegue de un asistente de Inteligencia Artificial local (basado en modelos LLM cuantizados mediante **Ollama** + interfaz web interna) conectado a la documentación técnica y procedimientos operativos de **CiberNova Solutions**, sin exposición de datos corporativos a servicios externos.

## 2. Dimensionamiento estimado sobre el nodo `asix`
El servidor físico `asix` dispone de **32 hilos de CPU** y **125,84 GiB de RAM** (con ~28 GiB asignados actualmente entre `FW01`, `DC01`, `SRV01`, `DC02` y `FS01`), dejando margen suficiente para alojar la máquina virtual dedicada **`IA01`** en la **VLAN 40 (`10.9.40.0/24`)**:

| Recurso | Asignación prevista para `IA01` | Justificación técnica |
| :--- | :--- | :--- |
| **Sistema Operativo** | Debian 13 / Ubuntu Server LTS | Entorno ligero para ejecución de contenedores y runtime de inferencia. |
| **vCPU** | 8 – 12 cores | Aceleración de inferencia CPU (AVX) para modelos cuantizados de 7B–8B parámetros. |
| **Memoria RAM** | 16 – 24 GiB | Carga completa del modelo en memoria (`Llama 3 / Mistral 7B Q4_K_M`) + base vectorial RAG. |
| **Almacenamiento** | 80 – 100 GiB (`local-lvm`) | Almacenamiento de pesos de modelos, índices vectoriales y logs de auditoría. |
| **Segmento de red** | `vmbr1` — VLAN 40 (`10.9.40.0/24`) | Aislamiento de tráfico de gestión y acceso controlado desde la red interna. |
