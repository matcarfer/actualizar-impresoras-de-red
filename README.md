# Actualizar Impresoras de RED

Script de PowerShell para Windows que **reinstala desde cero las impresoras de red** de una PC: reinicia la cola de impresión, busca las impresoras de su subred, borra las configuraciones viejas e instala cada impresora con el driver que ya tiene la PC.

Está pensado para soporte técnico: se ejecuta con doble clic, casi sin preguntas, y al final muestra un resultado tipo semáforo (**VERDE / AMARILLO / ROJO**) que le dice al técnico qué hacer.

![Captura de pantalla](docs/captura.png)

> ⚠️ **Descargo de responsabilidad:** este software se entrega "tal cual", **sin ninguna garantía**. El creador **no se hace cargo de nada**: ni de su funcionamiento, ni de daños, pérdidas de configuración o cualquier otra consecuencia de su uso. Quien lo ejecuta, lo modifica o lo distribuye lo hace bajo su propia y exclusiva responsabilidad. **Pruébelo primero en una PC de prueba.**

---

## Qué hace

| Paso | Acción |
|---|---|
| 0 | Verifica permisos de administrador y anota la impresora predeterminada actual. |
| 1 | Reinicia la cola de impresión (Spooler) y borra trabajos trabados. |
| 2 | Detecta sola la red principal de la PC y su subred (más las subredes adicionales, si se configuraron). |
| 3 | Escanea la subred: ping en paralelo, luego SNMP (marca, modelo, serial, nombre). Confirma que cada equipo **sea una impresora** (SNMP o puertos 9100/631/515), así un switch o una PC de la misma marca no se instalan. |
| 4 | Busca el driver más nuevo **ya instalado** para cada marca y muestra la tabla de equipos encontrados. |
| 5 | **Solo si hay algo para instalar**, borra impresoras de red, conexiones, puertos TCP/IP y WSD, e íconos fantasma. Si no hay nada instalable, no borra nada. |
| 6 | Instala cada impresora con un puerto TCP/IP nuevo. Nombre: serial > nombre de red > `IMP_<ip>`. |
| Fin | Resultado semáforo, inventario CSV, menú con flechas para elegir la impresora predeterminada (marca cuál se parece a la que había antes) y menú para abrir **Administración de impresión** y/o **Impresoras y escáneres** (los 2 por defecto). |

**Marcas soportadas:** HP, Ricoh, Samsung, Lexmark, OKI y Xerox (se agregan en la tabla `$Marcas`).

**No toca:** impresoras USB, "PDF24", "Microsoft Print to PDF" ni los drivers instalados. **No descarga ni instala drivers.**

## Requisitos

- Windows 10/11 con **Windows PowerShell 5.1**.
- Permisos de administrador (el `.bat` los pide solo).
- Los **drivers de cada marca ya instalados** en la PC.
- Impresoras con SNMP v1 habilitado (comunidad `public` por defecto).

## Uso

1. Descargar `Actualizar_Impresoras_vX.Y.bat` y `Script_vX.Y.ps1` (X.Y = versiÃ³n, ej: 2.5) en la misma carpeta. Los 2 tienen que ser **de la misma versiÃ³n**: el `.bat` ejecuta el script de su misma versiÃ³n.
2. Configurar la red (ver abajo).
3. Doble clic en `Actualizar_Impresoras_vX.Y.bat`.

Desde una consola de administrador:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1 -SinInventario   # sin CSV
Get-Help .\Script_v2.5.ps1 -Full                                                       # ayuda completa
```

## Configurar la red

**No hay que configurar la red.** El script detecta solo la red principal de la PC (la conexión con puerta de enlace; ignora adaptadores virtuales y VPN), se queda con su subred (los 3 primeros números de la IP) y escanea esa subred en los números finales configurados. Ejemplo: PC `192.168.1.57` → escanea `192.168.1.180` a `192.168.1.199`.

Para cambiar **qué** se escanea, copiar `config.local.ejemplo.ps1` como **`config.local.ps1`** (en la misma carpeta) y editar:

```powershell
# Ultimo numero de las IPs a escanear: rangos con .. y sueltos con comas.
$HostsAEscanear = @(180..199) + @(230, 231)

# Otras subredes para escanear ademas de la de la PC (opcional).
$SubredesAdicionales = @('10.20.30')
```

`config.local.ps1` está en `.gitignore`: sus datos no se publican. La explicación detallada de cada opción está en la sección **CONFIGURACION** del script.

## Archivos que genera

| Archivo | Contenido |
|---|---|
| `ScanAndInstall_Log_AAAA-MM-DD_HH-MM-SS.txt` | Log completo para diagnóstico. La primera línea es el resultado. |
| `Inventario_Impresoras_AAAA-MM-DD_HH-MM-SS.csv` | Equipos detectados (separador `;`, se abre con Excel). Se desactiva con `-SinInventario`. |

## Códigos de salida

| Código | Semáforo | Significado |
|---|---|---|
| 0 | VERDE | Todas las impresoras se instalaron. |
| 1 | AMARILLO | Alguna quedó sin instalar (falta driver o error), o no había nada instalable. |
| 2 | ROJO | Error grave: sin permisos, el Spooler no arranca o la PC no tiene red. |

## Limitaciones conocidas

- El script corre elevado: si se elevan permisos con **otra cuenta** de administrador, las conexiones de usuario y la impresora predeterminada que se tocan son las de esa cuenta.
- Si hay varios drivers de una marca, se usa el de versión más alta en el nombre (`(vX.Y.Z)`); si ninguno tiene versión, el primero que encuentra.
- Equipos que no responden SNMP se identifican por la MAC (solo misma subred) y deben tener un puerto de impresión abierto.

## Uso de inteligencia artificial

Partes de este proyecto (revisión, corrección de errores, reorganización, comentarios, interfaz y documentación) se hicieron con asistencia de IA (**Claude, de Anthropic**), bajo la dirección, prueba y revisión del creador. Como con cualquier código, revíselo antes de usarlo en su red.

## Licencia

Copyright (C) 2025-2026 Matías Ferrero.

Este programa es **software libre**: puede redistribuirlo y/o modificarlo bajo los términos de la **Licencia Pública General GNU versión 3** (o, a su elección, cualquier versión posterior), publicada por la Free Software Foundation. Se distribuye **SIN NINGUNA GARANTÍA**. Ver el archivo [LICENSE](LICENSE).

## Creador

**Matías Ferrero** — GitHub: [matcarfer](https://github.com/matcarfer)

Historial de cambios: [CHANGELOG.md](CHANGELOG.md)
