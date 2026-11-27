<p align="center"><img src="docs/icon.png" width="96" alt="Actualizar Impresoras de RED"></p>

<h1 align="center">Actualizar Impresoras de RED</h1>

<h2 align="center"><a href="https://github.com/matcarfer/actualizar-impresoras-de-red/releases/download/v2.5/Actualizar_Impresoras_v2.5.zip">⬇ Descargar v2.5 (ZIP)</a></h2>

<p align="center">
  <b>Español</b> · <a href="README.en.md">English</a><br><br>
  <a href="https://cafecito.app/matcarfer">☕ Cafecito</a> · <a href="https://www.matecito.co/matcarfer">🧉 Matecito</a> · <a href="https://link.mercadopago.com.ar/matcarfer">💙 Mercado Pago</a> · <a href="https://ko-fi.com/matcarfer">☕ Ko-fi</a> · <a href="https://www.patreon.com/matcarfer">❤ Patreon</a> · <a href="https://github.com/sponsors/matcarfer">💖 GitHub Sponsors</a>
</p>

<p align="center">
Reinstala desde cero las impresoras de red de una PC: reinicia la cola de impresión, busca las impresoras de su subred, borra lo viejo e instala cada una con el driver que ya tiene la PC.<br>
<b>Compatible con Windows 10 a 11 (PowerShell 5.1).</b>
</p>

<p align="center">
  <img src="docs/captura.png" width="90%" alt="Actualizar Impresoras de RED">
</p>

**Cómo se usa:** descomprimí el ZIP en una carpeta y hacé doble clic en `Actualizar_Impresoras_v2.5.bat`. Pide permisos de administrador solo. Al final muestra un semáforo (**VERDE / AMARILLO / ROJO**), te deja elegir la impresora predeterminada con las flechas y abrir los paneles de impresión.

> ⚠️ **Probalo primero en una PC de prueba.** Borra las impresoras de red y sus puertos antes de reinstalarlas. Se entrega tal cual: el creador **no se hace cargo de nada**.

**Marcas:** HP, Ricoh, Samsung, Lexmark, OKI y Xerox. **No toca** impresoras USB, PDF ni drivers. **No descarga drivers:** tienen que estar instalados.

<details><summary>Qué hace, paso a paso</summary>

| Paso | Acción |
|---|---|
| 0 | Verifica permisos de administrador y anota la impresora predeterminada actual. |
| 1 | Reinicia la cola de impresión (Spooler) y borra trabajos trabados. |
| 2 | Detecta sola la red principal de la PC y su subred (más las subredes adicionales, si se configuraron). |
| 3 | Ping en paralelo y SNMP (marca, modelo, serial, nombre). Confirma que cada equipo **sea una impresora** (SNMP o puertos 9100/631/515): un switch o una PC de la misma marca no se instalan. |
| 4 | Busca el driver más nuevo **ya instalado** para cada marca y muestra la tabla de equipos. |
| 5 | **Solo si hay algo para instalar**, borra impresoras de red, conexiones, puertos TCP/IP y WSD, e íconos fantasma. |
| 6 | Instala cada impresora con un puerto TCP/IP nuevo. Nombre: serial > nombre de red > `IMP_<ip>`. |
| Fin | Semáforo, inventario CSV, menú para elegir la predeterminada (marca cuál había antes) y menú para abrir **Administración de impresión** y/o **Impresoras y escáneres**. |

</details>

<details><summary>Configurar la red (opcional)</summary>

No hace falta. Escanea la subred de la PC (los 3 primeros números de su IP) en los hosts `.180` a `.199`. Ejemplo: PC `192.168.1.57` → `192.168.1.180` a `192.168.1.199`.

Para cambiarlo, copiá `config.local.ejemplo.ps1` como **`config.local.ps1`** en la misma carpeta y editá:

```powershell
$HostsAEscanear      = @(180..199) + @(230, 231)   # ultimo numero de las IPs
$SubredesAdicionales = @('10.20.30')               # otras subredes (opcional)
```

El detalle de cada opción está en la sección **CONFIGURACION** del script.

</details>

<details><summary>Requisitos, consola y archivos que genera</summary>

- Windows 10 a 11 con **Windows PowerShell 5.1** y permisos de administrador.
- Drivers de cada marca **ya instalados**.
- Impresoras con SNMP v1 (comunidad `public`).
- El `.bat` y el `.ps1` tienen que ser **de la misma versión**.

Desde una consola de administrador:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1 -SinInventario   # sin CSV
Get-Help .\Script_v2.5.ps1 -Full                                                       # ayuda completa
```

| Archivo | Contenido |
|---|---|
| `ScanAndInstall_Log_AAAA-MM-DD_HH-MM-SS.txt` | Log completo para diagnóstico. La primera línea es el resultado. |
| `Inventario_Impresoras_AAAA-MM-DD_HH-MM-SS.csv` | Equipos detectados (separador `;`). Se desactiva con `-SinInventario`. |

| Código de salida | Semáforo | Significado |
|---|---|---|
| 0 | VERDE | Todas las impresoras se instalaron. |
| 1 | AMARILLO | Alguna quedó sin instalar, o no había nada instalable (en ese caso no borra nada). |
| 2 | ROJO | Sin permisos, el Spooler no arranca o la PC no tiene red. |

</details>

<details><summary>Limitaciones conocidas</summary>

- Si se elevan permisos con **otra cuenta** de administrador, las conexiones de usuario y la predeterminada que se tocan son las de esa cuenta.
- Con varios drivers de una marca usa el de versión más alta en el nombre (`(vX.Y.Z)`); si ninguno tiene versión, el primero.
- Un equipo sin SNMP se identifica por la MAC (solo misma subred) y tiene que tener un puerto de impresión abierto.

</details>

<details><summary>Si Windows o el antivirus avisa</summary>

El `.bat` y el `.ps1` no están firmados. Son texto: podés abrirlos y leer todo lo que hacen antes de ejecutarlos.

</details>

**Código abierto** con asistencia de IA (Claude, de Anthropic), bajo la dirección, prueba y revisión del creador. Cambios: [CHANGELOG.md](CHANGELOG.md).

<p align="center">
  <a href="https://github.com/matcarfer/biblioteca">📚 Biblioteca de software</a>
</p>

---

<sub>Por <b>Matías Ferrero</b> (<a href="https://github.com/matcarfer">matcarfer</a>). Software libre: <a href="LICENSE">GPL-3.0-or-later</a> (<a href="LICENSE.en">texto oficial</a>). Se ofrece tal cual, sin garantía; usalo bajo tu responsabilidad. Las donaciones son voluntarias.</sub>
