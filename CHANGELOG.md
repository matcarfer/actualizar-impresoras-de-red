# Historial de cambios

Cada release publicada lleva un número de versión nuevo. El formato se basa en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [2.5] - 2026-11-27

Primera versión pública.

### Incluye
- Reinicio de la cola de impresión, escaneo de la subred (ping en paralelo + SNMP), borrado de impresoras/puertos/conexiones viejas e instalación con el driver ya instalado.
- Confirmación de que cada equipo es una impresora (SNMP `hrDevicePrinter` / Printer-MIB, o puertos TCP 9100/631/515): un switch o una PC de la misma marca no se instalan.
- Protección: si no hay ninguna impresora instalable, no se borra nada.
- Pantalla con pasos, tablas de colores y resultado tipo semáforo; log completo con el resultado en la primera línea.
- Inventario CSV opcional (`-SinInventario` lo desactiva).
- Menú con flechas para elegir la impresora predeterminada, mostrando cuál había antes.
- Escanea automáticamente la subred de la PC (red principal con puerta de enlace), sin configurar la red. Hosts a escanear y subredes adicionales configurables en `config.local.ps1` (no se publica).
- Licencia GNU GPL v3, créditos, descargo de responsabilidad y nota de uso de IA.
- Menú final para abrir los paneles de Windows: Administración de impresión (`printmanagement.msc`) y/o Impresoras y escáneres (`ms-settings:printers`); por defecto los 2.
