<#
.NOTES
    =====================================================================================
    ACTUALIZAR IMPRESORAS DE RED  -  v2.5
    =====================================================================================
    Nombre   : Actualizar Impresoras de RED
    Version  : 2.5
    Fecha    : 2026-11-27
    Creador  : Matías Ferrero - GitHub: matcarfer (https://github.com/matcarfer)
    Licencia : GNU GPL v3.0 o posterior (ver el archivo LICENSE)
    Requiere : Windows PowerShell 5.1 y permisos de administrador.

    LICENCIA
    Copyright (C) 2025-2026 Matías Ferrero
    Este programa es software libre: puede redistribuirlo y/o modificarlo bajo los
    terminos de la Licencia Publica General GNU (GNU GPL) publicada por la Free
    Software Foundation, ya sea la version 3 de la Licencia o (a su eleccion)
    cualquier version posterior.
    Este programa se distribuye con la esperanza de que sea util, pero SIN NINGUNA
    GARANTIA; ni siquiera la garantia implicita de COMERCIABILIDAD o de APTITUD PARA
    UN PROPOSITO PARTICULAR. Vea la Licencia Publica General GNU para mas detalles.
    Deberia haber recibido una copia junto con este programa (archivo LICENSE); si no,
    vea <https://www.gnu.org/licenses/>.

    DESCARGO DE RESPONSABILIDAD
    Este script se entrega "tal cual", sin garantia de ningun tipo. Su creador NO se
    hace cargo de NADA: ni de su funcionamiento, ni de danios, perdidas de configuracion
    o cualquier otra consecuencia de su uso. Quien lo ejecuta, lo modifica o lo
    distribuye lo hace bajo su propia y exclusiva responsabilidad.
    Recomendacion: probarlo primero en una PC de prueba y leer el log.

    USO DE INTELIGENCIA ARTIFICIAL
    Partes de este script (revision, correccion de errores, reorganizacion, comentarios
    e interfaz) se hicieron con asistencia de IA (Claude, de Anthropic), bajo la
    direccion, prueba y revision del creador. Como con cualquier codigo, reviselo antes
    de usarlo en su red.

    HISTORIAL DE VERSIONES (desde la publicacion en GitHub; detalle en CHANGELOG.md)
    Regla: cada release publicada lleva un numero de version nuevo.
    Regla: Actualizar_Impresoras_vX.Y.bat y Script_vX.Y.ps1 llevan SIEMPRE la misma version,
    tambien en el NOMBRE del archivo. Para sacar una version nueva: renombrar los 2 archivos
    y cambiar el numero en $VersionScript, en este encabezado y en VERSION del .bat
    (el script lo verifica al arrancar y avisa si no coinciden).
    2.5 - 2026-11-27 - Primera version publica.
          - Confirma que cada equipo sea impresora (SNMP o puertos 9100/631/515):
            un switch o una PC de la misma marca ya no se instalan.
          - Escanea automaticamente la subred de la PC (sin configurar la red).
            Hosts a escanear y subredes adicionales configurables en config.local.ps1.
          - Licencia GNU GPL v3, creditos, descargo y nota de uso de IA.
          - Menu final para abrir Administracion de impresion y/o Impresoras y
            escaneres (los 2 por defecto).
    Nota sobre usuarios: el script corre "elevado". Si quien lo ejecuta es
    administrador de la PC, todo queda en su propio perfil. Si se elevan permisos con
    OTRA cuenta (otro usuario admin), las conexiones de HKCU y la impresora
    predeterminada que se tocan son las de esa otra cuenta, no las del usuario.

    Codificacion: el archivo se guarda en UTF-8 CON BOM (asi PowerShell 5.1 lee bien la
    tilde de los creditos). Si se edita, guardarlo de nuevo en "UTF-8 con BOM"; si se
    guarda sin BOM, la tilde del nombre del creador se rompe en el log.

    Uso: doble clic en Actualizar_Impresoras_v2.5.bat (pide permisos de administrador).
    Red: configurar rangos y hosts en la seccion CONFIGURACION o en config.local.ps1.
    Documentacion completa: esta ayuda, o ejecutar  Get-Help .\Script_v2.5.ps1 -Full
    =====================================================================================

.SYNOPSIS
    ACTUALIZAR IMPRESORAS DE RED v2.5
    Reinstala desde cero las impresoras de red de la sede donde esta la PC.

.DESCRIPTION
    Este script deja las impresoras de red de la PC "como nuevas". Esta pensado para
    soporte tecnico: se ejecuta una vez, casi sin preguntas, y al final muestra
    un resultado tipo semaforo (VERDE / AMARILLO / ROJO) que dice que hacer.

    QUE HACE, PASO A PASO (lo que se ve en pantalla como [1/6] ... [6/6])
    ----------------------------------------------------------------------
    [0] Verifica que se ejecute como administrador. Si no, termina sin tocar nada.
        Anota en el log la impresora PREDETERMINADA que tenia el usuario (nombre, driver,
        puerto, IP, comentario, ubicacion), para poder elegir la mas parecida al final.
    [1] Reinicia la cola de impresion (servicio Spooler): la detiene, borra los
        trabajos trabados y la vuelve a iniciar.
    [2] Detecta la red PRINCIPAL de la PC (la conexion con puerta de enlace; ignora
        adaptadores virtuales y VPN) y calcula su subred automaticamente
        (ej: PC 192.168.1.57 -> subred 192.168.1.x). No hay que configurar la red.
    [3] ESCANEA esa subred (y las $SubredesAdicionales, si se configuraron) en las
        direcciones de $HostsAEscanear (por defecto .180 a .199). Primero hace ping a todas en paralelo y despues consulta por
        SNMP a las que respondieron para saber marca, modelo, serial y nombre.
        Si un equipo no responde SNMP, intenta deducir la marca por la MAC.
        CONFIRMACION: que la marca coincida NO alcanza (un switch HP o una PC HP tambien
        dicen "HP"). Solo se toma como impresora si ademas:
          - por SNMP se declara impresora (tipo de dispositivo = impresora, o responde
            el estandar de impresoras "Printer-MIB"), o
          - tiene abierto un puerto de impresion (TCP 9100, 631 o 515).
        Si no, figura como "No es impresora" y no se instala.
    [4] Busca, para cada marca encontrada, el driver mas nuevo ya instalado en la PC
        y muestra la tabla de equipos encontrados con lo que se va a hacer con cada uno.
        (Este script NO descarga ni instala drivers.)
    [5] SOLO SI hay al menos una impresora instalable (marca soportada + driver),
        borra lo viejo: conexiones del usuario (HKCU), impresoras de red, impresoras
        virtuales (OneNote/XPS/Fax), puertos TCP/IP y WSD, e iconos fantasma.
        Si no encontro nada instalable, NO borra nada: el usuario conserva lo que tenia.
    [6] Instala cada impresora con un puerto TCP/IP nuevo y muestra la tabla de resultados.
        Nombre de la impresora: serial > nombre de red > IMP_<ip>.
    Al final:
      - Resultado tipo semaforo, con instrucciones para el tecnico.
      - Un CSV con los equipos detectados (se desactiva con -SinInventario).
      - Menu para elegir la impresora predeterminada con las flechas. Arriba del menu
        se muestra cual era la predeterminada anterior, y la nueva impresora con la
        misma IP (o el mismo nombre) aparece marcada "ANTES" y ya seleccionada.
      - Menu para abrir los paneles de Windows: Administracion de impresion,
        Impresoras y escaneres, los 2 (predeterminado) o ninguno.

    PANTALLA vs LOG
    ---------------
    - PANTALLA: pensada para el tecnico. Solo pasos, tablas con colores y el resultado.
      Se ajusta a ~100 columnas para que entre en la ventana sin cortarse.
    - LOG: pensado para diagnosticar fallas. Guarda TODO: cada consulta, cada
      borrado, cada error, con fecha y hora, mas las mismas tablas de la pantalla.
      La PRIMERA linea del log es el resultado final (ej: "RESULTADO: AMARILLO - ...").

    MARCAS SOPORTADAS
    -----------------
    HP, Ricoh, Samsung, Lexmark, OKI y Xerox. Para sumar una marca nueva basta con
    agregar una linea en la tabla $Marcas de la seccion CONFIGURACION.

    QUE NO TOCA
    -----------
    - Impresoras USB.
    - "PDF24" y "Microsoft Print to PDF" (lista $ImpresorasAConservar).
    - Drivers instalados.

    ARCHIVOS QUE GENERA (en la carpeta del script)
    ----------------------------------------------
    - ScanAndInstall_Log_AAAA-MM-DD_HH-MM-SS.txt : log detallado de la ejecucion.
    - Inventario_Impresoras_AAAA-MM-DD_HH-MM-SS.csv : salvo que se ejecute con -SinInventario.
      Un equipo detectado por fila (separador ";", se abre directo con Excel).
      Si la carpeta no permite escribir, se guarda en C:\ProgramData\ActualizarImpresoras\.

    CODIGOS DE SALIDA (los muestra el .bat al terminar)
    ---------------------------------------------------
    0 = VERDE    : todas las impresoras soportadas se instalaron bien.
    1 = AMARILLO : alguna impresora quedo sin instalar (falta driver o hubo un error),
                   o no se encontro ninguna impresora instalable.
    2 = ROJO     : error grave (sin permisos, Spooler no arranca o la PC no tiene red).

.EXAMPLE
    Doble clic en Actualizar_Impresoras_v2.5.bat (pide permisos de administrador solo).

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1
    (desde una consola abierta como administrador)

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1 -SinInventario
    Igual que el anterior, pero sin guardar el CSV con los equipos detectados.

.PARAMETER SinInventario
    Si se indica, NO guarda el CSV con los equipos detectados. Por defecto SI se guarda.
#>

# Parametros de linea de comandos (deben ir antes que cualquier otra instruccion).
param (
    [switch]$SinInventario   # NO guarda el CSV de equipos detectados. Por defecto SI se guarda.
)


# =====================================================================================
#region CONFIGURACION
# Todo lo que se puede ajustar esta aca. El resto del script no deberia necesitar cambios.
# =====================================================================================

# Nombre y version que se muestran en pantalla, en el titulo de la ventana y en el log.
$NombreApp     = 'Actualizar Impresoras de RED'
$VersionScript = '2.5'

# Creditos y descargo: van SOLO al log (no se muestran en pantalla).
$Creador  = 'Matías Ferrero - GitHub: matcarfer (https://github.com/matcarfer)'
$Descargo = 'Software libre (GNU GPL v3). Se entrega tal cual, sin garantia. El creador no se hace cargo de nada: quien lo ejecuta lo hace bajo su propia responsabilidad.'

# -------------------------------------------------------------------------------------
# RED: QUE DIRECCIONES SE ESCANEAN
# -------------------------------------------------------------------------------------
# COMO FUNCIONA (no hay que configurar la red)
#   El script detecta solo la red PRINCIPAL de la PC (la conexion que tiene puerta de
#   enlace / gateway), se queda con los 3 primeros numeros de su IP (la "subred") y
#   escanea esa subred en los numeros finales que indique $HostsAEscanear.
#   Los adaptadores virtuales (Hyper-V, WSL, VirtualBox), las VPN sin gateway y las
#   direcciones 169.254.x (sin DHCP) se ignoran.
#
#   Ejemplo: PC con IP 192.168.1.57  ->  subred 192.168.1
#            $HostsAEscanear = 180..199  ->  escanea 192.168.1.180 a 192.168.1.199
#
#   Asi el MISMO script sirve en cualquier oficina: cada PC busca las impresoras de su
#   propia subred, siempre que la numeracion final de las impresoras sea la misma.
#
# $HostsAEscanear = ultimo numero de las IPs a escanear dentro de cada subred.
#   - Un rango continuo se escribe   inicio..fin      ej: @(180..199)  -> .180 a .199
#   - Numeros sueltos se separan con comas            ej: @(230, 231)
#   - Se pueden combinar con +                         ej: @(180..199) + @(230, 231)
#   - Solo numeros entre 1 y 254.
#   Cada numero agregado suma ~0 s si no hay nada en esa IP (el ping es en paralelo),
#   pero ~14 s si hay un equipo que no es impresora (ej: un server), porque espera SNMP.
#
# $SubredesAdicionales = OTRAS subredes para escanear ADEMAS de la de la PC (opcional).
#   Se escriben con los 3 primeros numeros, entre comillas simples y separadas por comas:
#       $SubredesAdicionales = @('10.20.30', '192.168.5')
#   En cada una se escanean los mismos numeros de $HostsAEscanear.
#   Vacio (@()) = solo la subred de la PC, que es lo normal.
#   Nota: en otras subredes no se puede leer la MAC (solo funciona en la propia), asi
#   que esas impresoras se detectan solo por SNMP o por sus puertos de impresion.
#
# VALORES POR DEFECTO (cambiarlos aca o, mejor, en config.local.ps1; ver abajo):
$HostsAEscanear      = @(180..199)
$SubredesAdicionales = @()
# CONFIGURACION LOCAL (opcional, recomendada)
#   Si junto al script existe un archivo "config.local.ps1", se carga aca y sus valores
#   reemplazan a los de arriba. Asi cada area guarda sus ajustes sin modificar el
#   script (y sin publicarlos: el archivo esta excluido en .gitignore).
#   Ejemplo de contenido (ver config.local.ejemplo.ps1):
#       $HostsAEscanear      = @(180..199) + @(230, 231)
#       $SubredesAdicionales = @('10.20.30')
#   Puede redefinir cualquier variable de esta seccion CONFIGURACION.
$ArchivoConfigLocal = Join-Path $PSScriptRoot 'config.local.ps1'
$ConfigLocalCargada = $false
if (Test-Path $ArchivoConfigLocal) {
    . $ArchivoConfigLocal
    $ConfigLocalCargada = $true
}

# Ping: milisegundos de espera por respuesta. Los equipos que no responden se
# reintentan una vez (algunas impresoras en reposo tardan en contestar el primero).
$PingTimeoutMs = 1500

# SNMP: comunidad de lectura, cantidad de reintentos y espera por consulta.
# Con 2 reintentos, un equipo que NO habla SNMP (ej: un server) demora ~14 s.
# Se deja asi a proposito: bajarlo arriesga no detectar impresoras lentas.
$ComunidadSnmp  = 'public'
$SnmpReintentos = 2
$SnmpTimeoutMs  = 3000

# Puertos TCP que solo tienen abiertos las impresoras de red. Se usan para confirmar que
# un equipo es impresora cuando SNMP no lo confirma (ej: una PC o un switch de la misma
# marca NO tienen estos puertos abiertos):
#   9100 = impresion directa (RAW / JetDirect), 631 = IPP, 515 = LPD.
# Se prueban en ese orden; alcanza con que uno responda. Espera por puerto en milisegundos.
$PuertosImpresion = @(9100, 631, 515)
$TcpTimeoutMs     = 1000

# Marcas soportadas. Para cada una:
#   Snmp      = expresion regular que se busca en la descripcion SNMP (sysDescr).
#   Driver    = patron (-like) para buscar el driver instalado. Se usa el de version mas alta.
#   OidSerial = OID privado del fabricante para el serial, si el estandar no responde.
# El ORDEN importa: se usa la primera marca que coincida.
$Marcas = [ordered]@{
    'HP'      = @{ Snmp = '\bHP\b|Hewlett'; Driver = 'HP Universal Printing PCL 6*'; OidSerial = $null }
    'Ricoh'   = @{ Snmp = 'Ricoh';          Driver = 'RICOH*';                       OidSerial = '.1.3.6.1.4.1.367.3.2.1.2.1.4.0' }  # "Machine ID"
    'Samsung' = @{ Snmp = 'Samsung';        Driver = 'Samsung*';                     OidSerial = $null }
    'Lexmark' = @{ Snmp = 'Lexmark';        Driver = 'Lexmark*';                     OidSerial = $null }
    'OKI'     = @{ Snmp = '\bOKI';          Driver = 'OKI*';                         OidSerial = $null }
    'Xerox'   = @{ Snmp = 'Xerox';          Driver = 'Xerox*';                       OidSerial = $null }
}

# OIDs SNMP estandar que se consultan (iguales para todas las marcas).
$OidSnmp = @{
    Descripcion = '.1.3.6.1.2.1.1.1.0'           # sysDescr: texto con marca y modelo. Si no responde, el equipo no habla SNMP.
    Nombre      = '.1.3.6.1.2.1.1.5.0'           # sysName: nombre de red que tiene configurado la impresora.
    Modelo      = '.1.3.6.1.2.1.25.3.2.1.3.1'    # hrDeviceDescr: modelo (Host Resources MIB).
    ModeloAlt   = '.1.3.6.1.2.1.43.5.1.1.16.1'   # prtGeneralPrinterName: modelo (Printer MIB), si falla el anterior.
    Serial      = '.1.3.6.1.2.1.43.5.1.1.17.1'   # prtGeneralSerialNumber: numero de serie (Printer MIB).
    # Para CONFIRMAR que el equipo es una impresora (un switch o una PC no los tienen):
    TipoEquipo  = '.1.3.6.1.2.1.25.3.2.1.2.1'    # hrDeviceType: en una impresora Windows lo devuelve como "...hrDevicePrinter" (o "...25.3.1.5").
    Insumos     = '.1.3.6.1.2.1.43.11.1.1.6.1.1' # prtMarkerSuppliesDescription: primer insumo (ej: toner). Solo en impresoras.
}

# Fabricante segun los primeros 6 digitos de la MAC (OUI).
# Solo se usa cuando el equipo no responde SNMP, o cuando SNMP no dice la marca.
$TablaOUI = @{
    '0010FA' = 'HP';      '080009' = 'HP';      '3C4A92' = 'HP';      '480FCF' = 'HP';      '846993' = 'HP'
    '0019E3' = 'Samsung'; '0021F7' = 'Samsung'; '5C0A5B' = 'Samsung'; '30CDA7' = 'Samsung'
    '0008C7' = 'Ricoh';   '000E7B' = 'Ricoh';   '002698' = 'Ricoh';   'B0C387' = 'Ricoh';   '583879' = 'Ricoh'
    '0020D8' = 'Lexmark'; '0021B7' = 'Lexmark'; '0060D1' = 'Lexmark'; '788C77' = 'Lexmark'
    '008087' = 'OKI';     '002536' = 'OKI'
    '0000AA' = 'Xerox';   '080037' = 'Xerox';   '9C934E' = 'Xerox';   '001CA8' = 'Xerox'
}

# Impresoras que NUNCA se borran (por nombre exacto). Las USB tampoco se borran.
$ImpresorasAConservar = @('PDF24', 'Microsoft Print to PDF')

# Impresoras virtuales que SI se borran (patron -like sobre el nombre).
$ImpresorasVirtualesABorrar = @('*OneNote*', '*XPS*', '*FAX*')

# $true = ademas vacia C:\Windows\Temp al reiniciar el Spooler. No es necesario para
# imprimir y siempre deja archivos en uso, por eso viene desactivado.
$LimpiarTempWindows = $false

# Fecha y hora de esta ejecucion: la usan el log y el inventario para llamarse igual.
$MarcaTiempo = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'

# Log de esta ejecucion, en la carpeta del script.
$ArchivoLog = Join-Path $PSScriptRoot "ScanAndInstall_Log_$MarcaTiempo.txt"

# Inventario CSV (salvo con -SinInventario). Si no se puede escribir en la carpeta del
# script, se usa la carpeta de respaldo.
$ArchivoInventario         = Join-Path $PSScriptRoot "Inventario_Impresoras_$MarcaTiempo.csv"
$CarpetaInventarioRespaldo = Join-Path $env:ProgramData 'ActualizarImpresoras'

# Pantalla: ancho deseado de la ventana (columnas) y cantidad total de pasos visibles.
$AnchoVentana = 110
$TotalPasos   = 6

#endregion


# =====================================================================================
#region FUNCIONES DE PANTALLA Y LOG
# Regla general:
#   - Write-Log escribe SOLO en el log (todo el detalle, con fecha y hora).
#     Si el nivel es WARN o ERROR, ademas lo anota para mostrarlo debajo del paso actual.
#   - Lo que ve el tecnico sale de Start-Paso / Complete-Paso / Write-Tabla /
#     Show-Resultado, que tambien copian lo que muestran al log.
# =====================================================================================

# Avisos (WARN / ERROR) del paso en curso. Complete-Paso los muestra y los vacia.
$script:AvisosPaso = $null

# Escribe una linea en el log. Niveles: INFO, OK, WARN, ERROR.
function Write-Log {
    param (
        [string]$Mensaje,
        [ValidateSet('INFO', 'OK', 'WARN', 'ERROR')][string]$Nivel = 'INFO'
    )
    $linea = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Nivel] $Mensaje"
    Add-Content -Path $ArchivoLog -Value $linea -Encoding UTF8
    if ($Nivel -in 'WARN', 'ERROR' -and $null -ne $script:AvisosPaso) {
        $script:AvisosPaso.Add([PSCustomObject]@{ Nivel = $Nivel; Texto = $Mensaje })
    }
}

# Copia al log un bloque de texto tal cual (sin fecha), por ejemplo una tabla.
function Write-LogBloque {
    param ([string[]]$Lineas)
    Add-Content -Path $ArchivoLog -Value $Lineas -Encoding UTF8
}

# Devuelve el valor, o "-" si esta vacio. Para tablas y log.
function Format-Valor {
    param ($Valor)
    if ($Valor) { return [string]$Valor } else { return '-' }
}

# Agranda la ventana a $AnchoVentana columnas (si la pantalla lo permite) y pone el titulo.
# En algunas consolas (ej: Windows Terminal) no se puede cambiar el tamanio: se ignora.
function Initialize-Ventana {
    try {
        $raw = $Host.UI.RawUI
        $raw.WindowTitle = "$NombreApp v$VersionScript"
        $ancho = [Math]::Min($AnchoVentana, $raw.MaxPhysicalWindowSize.Width)
        $alto  = [Math]::Min(45, $raw.MaxPhysicalWindowSize.Height)
        $buffer = $raw.BufferSize
        if ($buffer.Width -lt $ancho) { $buffer.Width = $ancho; $raw.BufferSize = $buffer }
        $ventana = $raw.WindowSize
        $ventana.Width = $ancho
        if ($ventana.Height -lt $alto) { $ventana.Height = $alto }
        $raw.WindowSize = $ventana
    } catch { }
}

# Cabecera grande del programa (pantalla) y de la ejecucion (log).
function Show-Cabecera {
    $linea = '=' * 104
    Clear-Host
    Write-Host ''
    Write-Host "  $linea" -ForegroundColor DarkCyan
    Write-Host "    $($NombreApp.ToUpper())" -ForegroundColor Cyan -NoNewline
    Write-Host "   v$VersionScript" -ForegroundColor DarkGray
    Write-Host "    PC: $env:COMPUTERNAME    Usuario: $env:USERNAME    $(Get-Date -Format 'dd/MM/yyyy HH:mm')" -ForegroundColor Gray
    Write-Host "  $linea" -ForegroundColor DarkCyan
    Write-Host ''
    Write-Log "$($NombreApp.ToUpper()) v$VersionScript | PC: $env:COMPUTERNAME | Usuario: $env:USERNAME"
    Write-Log "Creado por: $Creador"
    Write-Log "Descargo: $Descargo"
    if ($ConfigLocalCargada) { Write-Log "Configuracion local cargada: $ArchivoConfigLocal" }
    else                     { Write-Log 'Sin config.local.ps1: se usan los valores por defecto del script.' }
    Write-Log "Hosts a escanear: .$($HostsAEscanear -join ', .') | Subredes adicionales: $(if ($SubredesAdicionales) { $SubredesAdicionales -join ', ' } else { 'ninguna' })"
    Write-Log "Log: $ArchivoLog"
}

# Empieza un paso: escribe "[n/6] Texto ......" (sin salto de linea) y el titulo en el log.
# El paso se cierra con Complete-Paso, que escribe OK / AVISO / FALLA en la misma linea.
function Start-Paso {
    param ([int]$Numero, [string]$Texto)
    $script:AvisosPaso = New-Object System.Collections.Generic.List[object]
    try { $Host.UI.RawUI.WindowTitle = "$NombreApp v$VersionScript - Paso $Numero/$TotalPasos - $Texto" } catch { }
    Write-LogBloque @('', ('=' * 70))
    Write-Log "PASO $Numero/$TotalPasos - $Texto"
    Write-LogBloque @(('=' * 70))
    Write-Host ("  [$Numero/$TotalPasos] ") -ForegroundColor Cyan -NoNewline
    Write-Host ("$Texto ".PadRight(40, '.')) -ForegroundColor White -NoNewline
    # Se guarda donde termina la linea de puntos: ahi escriben Show-Avance y Complete-Paso.
    $script:PosicionPaso = try { $Host.UI.RawUI.CursorPosition } catch { $null }
    $script:TituloPaso   = "$NombreApp v$VersionScript - Paso $Numero/$TotalPasos - $Texto"
}

# Muestra el avance del paso en curso EN LA MISMA LINEA, despues de los puntos
# (ej: "consultando 192.168.1.230 (6 de 7)"), y tambien en el titulo de la ventana.
# Se usa en lugar de Write-Progress, cuya barra azul tapaba la parte de arriba de la pantalla.
function Show-Avance {
    param ([string]$Texto)
    try { $Host.UI.RawUI.WindowTitle = "$script:TituloPaso - $Texto" } catch { }
    if (-not $script:PosicionPaso) { return }
    try {
        $Host.UI.RawUI.CursorPosition = $script:PosicionPaso
        Write-Host (" $Texto".PadRight(55)) -ForegroundColor DarkGray -NoNewline
        $Host.UI.RawUI.CursorPosition = $script:PosicionPaso
    } catch { }
}

# Cierra el paso en curso. Si no se indica -Estado, se calcula solo:
# FALLA si hubo algun ERROR, AVISO si hubo algun WARN, OK si no hubo nada.
# Debajo muestra los avisos del paso (en amarillo o rojo).
function Complete-Paso {
    param ([ValidateSet('', 'OK', 'AVISO', 'FALLA')][string]$Estado = '', [string]$Detalle = '')
    # ToArray(): @() sobre una List generica falla en PowerShell 5.1 ("los tipos de argumentos no coinciden")
    $avisos = @(if ($script:AvisosPaso) { $script:AvisosPaso.ToArray() })
    if (-not $Estado) {
        if     (@($avisos | Where-Object { $_.Nivel -eq 'ERROR' }).Count) { $Estado = 'FALLA' }
        elseif ($avisos.Count)                                           { $Estado = 'AVISO' }
        else                                                             { $Estado = 'OK' }
    }
    $color = switch ($Estado) { 'OK' { 'Green' } 'AVISO' { 'Yellow' } default { 'Red' } }
    Show-Avance ''   # Borra el texto de avance que pudiera haber quedado en la linea
    try { $Host.UI.RawUI.WindowTitle = $script:TituloPaso } catch { }
    Write-Host (" $Estado".PadRight(7)) -ForegroundColor $color -NoNewline
    Write-Host " $Detalle" -ForegroundColor Gray
    foreach ($a in $avisos) {
        $c = if ($a.Nivel -eq 'ERROR') { 'Red' } else { 'Yellow' }
        Write-Host "        ! $($a.Texto)" -ForegroundColor $c
    }
    Write-Log "Resultado del paso: $Estado $Detalle"
    $script:AvisosPaso   = $null
    $script:PosicionPaso = $null
}

# Recorta o completa un texto para que ocupe exactamente $Ancho caracteres.
function Format-Celda {
    param ([string]$Texto, [int]$Ancho)
    if ($Texto.Length -gt $Ancho) { return $Texto.Substring(0, $Ancho - 2) + '..' }
    return $Texto.PadRight($Ancho)
}

# Muestra una tabla con titulo, encabezado y una fila por elemento, cada fila con su color.
#   -Columnas : lista de @{ Titulo = '...'; Ancho = n }
#   -Filas    : lista de @{ Celdas = @('...', '...'); Color = 'Green' }
# La misma tabla (sin colores) se copia al log.
function Write-Tabla {
    param ([string]$Titulo, [object[]]$Columnas, [object[]]$Filas)
    $sangria = '  '   # Mismo margen que las lineas de los pasos
    $armar = {
        param ($celdas)
        # $null -> "-" (dato desconocido); "" -> vacio (a proposito)
        $partes = for ($i = 0; $i -lt $Columnas.Count; $i++) {
            $v = $celdas[$i]
            Format-Celda $(if ($null -eq $v) { '-' } else { [string]$v }) $Columnas[$i].Ancho
        }
        $sangria + ($partes -join '  ')
    }
    $encabezado = & $armar @($Columnas | ForEach-Object { $_.Titulo })
    $separador  = $sangria + ('-' * ($encabezado.Length - $sangria.Length))

    Write-Host ''
    if ($Titulo) { Write-Host "$sangria$Titulo" -ForegroundColor Cyan }
    Write-Host $encabezado -ForegroundColor DarkCyan
    Write-Host $separador -ForegroundColor DarkGray
    $paraLog = @('', "$sangria$Titulo", $encabezado, $separador)
    foreach ($f in $Filas) {
        $texto = & $armar $f.Celdas
        Write-Host $texto -ForegroundColor $f.Color
        $paraLog += $texto
    }
    Write-Host ''
    Write-LogBloque ($paraLog + '')
}

# Resultado final tipo semaforo: una franja de color con el titulo y debajo las
# instrucciones para el tecnico. Guarda el resultado para ponerlo al principio del log.
function Show-Resultado {
    param ([ValidateSet('VERDE', 'AMARILLO', 'ROJO')][string]$Semaforo, [string]$Titulo, [string[]]$Lineas)
    $fondo = switch ($Semaforo) { 'VERDE' { 'DarkGreen' } 'AMARILLO' { 'DarkYellow' } default { 'DarkRed' } }
    $texto = switch ($Semaforo) { 'VERDE' { 'Green' }     'AMARILLO' { 'Yellow' }     default { 'Red' } }
    Write-Host ''
    Write-Host '  ' -NoNewline
    Write-Host ("  $Semaforo  -  $Titulo".PadRight(104)) -BackgroundColor $fondo -ForegroundColor White
    foreach ($l in $Lineas) { Write-Host "    $l" -ForegroundColor $texto }
    Write-Host ''
    $script:ResultadoFinal = "RESULTADO: $Semaforo - $Titulo"
    Write-LogBloque @('', ('=' * 70))
    Write-Log $script:ResultadoFinal
    foreach ($l in $Lineas) { Write-Log "  $l" }
}

# Termina el script: pone el resultado como PRIMERA linea del log (para verlo sin
# leer todo) y sale con el codigo indicado (0 verde, 1 amarillo, 2 rojo).
function Exit-Script {
    param ([int]$Codigo)
    try {
        $contenido = @(Get-Content -Path $ArchivoLog -Encoding UTF8)
        $primera   = if ($script:ResultadoFinal) { $script:ResultadoFinal } else { 'RESULTADO: desconocido' }
        Set-Content -Path $ArchivoLog -Value (@($primera, "Codigo de salida: $Codigo", '') + $contenido) -Encoding UTF8
    } catch { }
    Write-Host "  Log: $ArchivoLog" -ForegroundColor DarkGray
    exit $Codigo
}

#endregion


# =====================================================================================
#region FUNCIONES DE DETECCION (red, SNMP, MAC, marca, driver)
# =====================================================================================

# Detecta la red PRINCIPAL de la PC: la interfaz que tiene ruta por defecto (gateway),
# eligiendo la de menor costo (metrica) si hay varias. Asi se ignoran adaptadores
# virtuales (Hyper-V, WSL, VirtualBox), VPN sin gateway y direcciones 169.254 (sin DHCP).
# Devuelve IP, subred (3 primeros numeros) e interfaz, o $null si la PC no tiene red.
function Get-LocalSubnet {
    $todas = (Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
              Where-Object { $_.InterfaceAlias -notlike '*Loopback*' } |
              ForEach-Object { "$($_.IPAddress) ($($_.InterfaceAlias))" })
    Write-Log "IPs de la PC: $($todas -join ', ')"

    $rutas = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
               Sort-Object { $_.RouteMetric + $_.InterfaceMetric })
    foreach ($ruta in $rutas) {
        $ip = Get-NetIPAddress -AddressFamily IPv4 -InterfaceIndex $ruta.InterfaceIndex -ErrorAction SilentlyContinue |
              Where-Object { $_.IPAddress -notlike '169.254.*' } | Select-Object -First 1
        if ($ip) {
            Write-Log "Red principal: interfaz '$($ip.InterfaceAlias)', IP $($ip.IPAddress), gateway $($ruta.NextHop)"
            return [PSCustomObject]@{
                IP       = $ip.IPAddress
                Subred   = $ip.IPAddress.Substring(0, $ip.IPAddress.LastIndexOf('.'))
                Interfaz = $ip.InterfaceAlias
            }
        }
    }
    return $null
}
# Hace ping a todas las IPs AL MISMO TIEMPO y devuelve las que respondieron,
# en el mismo orden en que se pidieron. Las que no responden se reintentan una vez.
# (Hacerlo en serie tardaba ~50 segundos; en paralelo tarda ~2-3.)
function Find-RespondingHosts {
    param ([string[]]$IPs)
    $vivos = New-Object System.Collections.Generic.List[string]
    $pendientes = $IPs
    for ($intento = 1; $intento -le 2 -and $pendientes; $intento++) {
        $pruebas = foreach ($ip in $pendientes) {
            [PSCustomObject]@{
                IP    = $ip
                Tarea = (New-Object System.Net.NetworkInformation.Ping).SendPingAsync($ip, $PingTimeoutMs)
            }
        }
        # WaitAll lanza excepcion si algun ping falla de forma rara; igual se revisa uno por uno abajo.
        try { [System.Threading.Tasks.Task]::WaitAll([System.Threading.Tasks.Task[]]@($pruebas | ForEach-Object { $_.Tarea })) } catch { }
        foreach ($p in $pruebas) {
            if ($p.Tarea.Status -eq 'RanToCompletion' -and $p.Tarea.Result.Status -eq 'Success') { $vivos.Add($p.IP) }
        }
        $pendientes = @($pendientes | Where-Object { $vivos -notcontains $_ })
    }
    # Devolver en el orden original
    return @($IPs | Where-Object { $vivos -contains $_ })
}

# Lee la MAC de una IP desde la tabla ARP de Windows (el ping previo la carga).
# Solo funciona para equipos de la misma subred, que es el caso de este script.
function Get-MacFromArp {
    param ([string]$IP)
    $m = arp -a $IP | Select-String '([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}' | Select-Object -First 1
    if ($m) { return $m.Matches[0].Value.ToUpper() }
    return $null
}

# Devuelve el fabricante segun la MAC (tabla $TablaOUI) o $null si no se conoce.
function Get-MacVendor {
    param ([string]$Mac)
    if (-not $Mac) { return $null }
    $oui = ($Mac -replace '[:-]', '').Substring(0, 6)
    return $TablaOUI[$oui]
}

# Devuelve la marca (clave de $Marcas) que aparece en un texto, o $null.
function Get-BrandFromText {
    param ([string]$Texto)
    foreach ($marca in $Marcas.Keys) {
        if ($Texto -match $Marcas[$marca].Snmp) { return $marca }
    }
    return $null
}

# Lee un OID en una sesion SNMP ya abierta. Si el OID no existe, el componente de
# Windows lanza una excepcion ("variable desconocida"): se captura, se reabre la
# sesion por las dudas y se devuelve $null, asi un dato faltante no frena el resto.
function Get-SnmpOid {
    param ($Sesion, [string]$IP, [string]$Oid)
    try {
        $v = $Sesion.Get($Oid)
        if ($v) { return ([string]$v).Trim([char]0, ' ') }   # Algunos equipos agregan caracteres nulos al final
    } catch {
        Write-Log "  SNMP $IP $Oid -> sin respuesta ($($_.Exception.Message.Trim()))"
        try { $Sesion.Close() } catch { }
        try { $Sesion.Open($IP, $ComunidadSnmp, $SnmpReintentos, $SnmpTimeoutMs) } catch { }
    }
    return $null
}

# Devuelve el primer puerto de impresion abierto en la IP (9100, 631 o 515), o $null.
# Sirve para confirmar que un equipo es impresora cuando SNMP no lo confirma.
function Test-PuertoImpresion {
    param ([string]$IP)
    foreach ($puerto in $PuertosImpresion) {
        $cliente = New-Object System.Net.Sockets.TcpClient
        try {
            # ConnectAsync + Wait: espera como maximo $TcpTimeoutMs (Connect normal puede tardar ~20 s)
            if ($cliente.ConnectAsync($IP, $puerto).Wait($TcpTimeoutMs) -and $cliente.Connected) { return $puerto }
        } catch {
            # Conexion rechazada o error de red: ese puerto no esta abierto
        } finally {
            $cliente.Close()
        }
    }
    return $null
}

# Consulta por SNMP (una sola sesion por equipo) descripcion, marca, serial, modelo y nombre.
# Ademas busca EVIDENCIA de que el equipo es una impresora (tipo de dispositivo o Printer-MIB).
# Devuelve $null si el equipo no responde SNMP.
function Read-SnmpDevice {
    param ([string]$IP)
    $sesion = New-Object -ComObject OlePrn.OleSNMP
    try {
        $sesion.Open($IP, $ComunidadSnmp, $SnmpReintentos, $SnmpTimeoutMs)

        $descripcion = Get-SnmpOid $sesion $IP $OidSnmp.Descripcion
        if (-not $descripcion) { return $null }   # No habla SNMP: no tiene sentido seguir preguntando
        Write-Log "  SNMP $IP sysDescr: $descripcion"
        $marca = Get-BrandFromText $descripcion

        # Serial: primero el OID estandar; si no hay, el OID privado de la marca (ej: Ricoh)
        $serial = Get-SnmpOid $sesion $IP $OidSnmp.Serial
        $serialEstandar = $serial   # Se guarda aparte: el estandar es evidencia de impresora, el privado no
        if (-not $serial -and $marca -and $Marcas[$marca].OidSerial) {
            Write-Log "  SNMP $IP sin serial estandar; se prueba el OID privado de $marca"
            $serial = Get-SnmpOid $sesion $IP $Marcas[$marca].OidSerial
        }

        # Modelo: dos OIDs posibles; si ninguno responde, se busca "PID:" en la descripcion
        $modelo = Get-SnmpOid $sesion $IP $OidSnmp.Modelo
        if (-not $modelo) { $modelo = Get-SnmpOid $sesion $IP $OidSnmp.ModeloAlt }
        if (-not $modelo -and $descripcion -match 'PID:([^,]+)') { $modelo = $Matches[1].Trim() }

        $nombre = Get-SnmpOid $sesion $IP $OidSnmp.Nombre

        # Evidencia de que es impresora (de la mas clara a la menos clara).
        # Un switch o una PC de la misma marca no tienen ninguna de estas.
        $evidencia = $null
        $tipo = Get-SnmpOid $sesion $IP $OidSnmp.TipoEquipo
        if ($tipo -match '25\.3\.1\.5$|hrDevicePrinter$')                                        { $evidencia = 'SNMP: tipo impresora' }
        elseif ($serialEstandar)                                               { $evidencia = 'SNMP: Printer-MIB (serial)' }
        elseif (Get-SnmpOid $sesion $IP $OidSnmp.ModeloAlt)                    { $evidencia = 'SNMP: Printer-MIB (nombre)' }
        elseif (Get-SnmpOid $sesion $IP $OidSnmp.Insumos)                      { $evidencia = 'SNMP: Printer-MIB (insumos)' }
        Write-Log "  SNMP $IP tipo de equipo: $(Format-Valor $tipo) -> evidencia de impresora: $(Format-Valor $evidencia)"

        return [PSCustomObject]@{
            Descripcion = $descripcion
            Marca       = $marca
            Serial      = $serial
            Modelo      = $modelo
            Nombre      = $nombre
            Evidencia   = $evidencia
        }
    } catch {
        Write-Log "  SNMP $IP error inesperado: $($_.Exception.Message)"
        return $null
    } finally {
        try { $sesion.Close() } catch { }
    }
}

# Escanea UNA subred y devuelve un objeto por cada equipo que respondio al ping.
# Cada objeto tiene todo lo que se sabe del equipo; las columnas Driver, Impresora,
# Accion y Resultado se completan mas adelante.
# En pantalla solo se ve una barra de progreso; el detalle va al log.
function Find-Printers {
    param ([string]$Subred)

    $ips = $HostsAEscanear | ForEach-Object { "$Subred.$_" }
    Show-Avance "ping a $($ips.Count) direcciones..."
    Write-Log "Ping a $($ips.Count) direcciones: $($ips -join ', ')"
    $vivos = @(Find-RespondingHosts -IPs $ips)
    Write-Log "Respondieron $($vivos.Count): $($vivos -join ', ')"

    $dispositivos = @()
    $n = 0
    foreach ($ip in $vivos) {
        $n++
        Show-Avance "consultando $ip ($n de $($vivos.Count))"
        Write-Log "Consultando $ip por SNMP..."
        $mac      = Get-MacFromArp -IP $ip
        $marcaMac = Get-MacVendor -Mac $mac
        $snmp     = Read-SnmpDevice -IP $ip
        # El DNS inverso tarda varios segundos cuando no hay registro: solo se consulta si SNMP no dio el nombre.
        $nombreDns = $null
        if (-not ($snmp -and $snmp.Nombre)) {
            $nombreDns = try { [System.Net.Dns]::GetHostEntry($ip).HostName } catch { $null }
        }

        if ($snmp) {
            $deteccion = 'SNMP'
            $marca     = $snmp.Marca
            if (-not $marca -and $marcaMac) { $marca = $marcaMac; $deteccion = 'SNMP+MAC' }  # SNMP no dijo la marca
            $modelo    = $snmp.Modelo
            $serial    = $snmp.Serial
            $nombre    = if ($snmp.Nombre) { $snmp.Nombre } else { $nombreDns }
        } else {
            Write-Log "  $ip no responde SNMP. Se intenta identificar por la MAC."
            $deteccion = 'MAC'
            $marca     = $marcaMac
            $modelo    = $null
            $serial    = $null
            $nombre    = $nombreDns
        }

        # CONFIRMACION: una marca conocida no alcanza (un switch HP o una PC HP tambien son "HP").
        # Si SNMP no dio evidencia de impresora, se prueba si tiene un puerto de impresion abierto.
        # Sin evidencia, se descarta: la marca queda en MarcaDescartada y Marca queda vacia,
        # asi el resto del script lo trata como "No es impresora".
        $evidencia       = if ($snmp) { $snmp.Evidencia } else { $null }
        $marcaDescartada = $null
        if ($marca -and -not $evidencia) {
            Show-Avance "verificando puertos de impresion en $ip"
            $puertoAbierto = Test-PuertoImpresion -IP $ip
            if ($puertoAbierto) { $evidencia = "puerto TCP $puertoAbierto abierto" }
        }
        if ($marca -and -not $evidencia) {
            Write-Log "  $ip parece $marca pero NO es impresora (sin Printer-MIB ni puertos $($PuertosImpresion -join '/')). Se descarta."
            $marcaDescartada = $marca
            $marca = $null
        }

        $d = [PSCustomObject]@{
            IP            = $ip
            Marca         = $marca
            Modelo        = $modelo
            Serial        = $serial
            Nombre        = $nombre
            MAC           = $mac
            FabricanteMAC = $marcaMac
            Deteccion     = $deteccion
            Evidencia     = $evidencia
            MarcaDescartada = $marcaDescartada
            Driver        = $null
            Impresora     = $null
            Accion        = $null
            Resultado     = $null
        }
        Write-Log ("  $ip -> Marca: $(Format-Valor $d.Marca) | Modelo: $(Format-Valor $d.Modelo) | " +
                   "Serial: $(Format-Valor $d.Serial) | Nombre: $(Format-Valor $d.Nombre) | " +
                   "MAC: $(Format-Valor $d.MAC) ($(Format-Valor $d.FabricanteMAC)) | Deteccion: $deteccion | " +
                   "Es impresora: $(Format-Valor $d.Evidencia)")
        $dispositivos += $d
    }
    return $dispositivos
}

# Devuelve el nombre del driver instalado mas nuevo que coincide con el patron, o $null.
# "Mas nuevo" = el numero mas alto en "(vX.Y.Z)" dentro del nombre (asi los nombra HP).
# Si ninguno tiene version en el nombre, devuelve el primero que encuentre.
function Get-LatestDriver {
    param ([string]$Patron)
    $drivers = Get-PrinterDriver -ErrorAction SilentlyContinue | Where-Object { $_.Name -like $Patron }
    if (-not $drivers) { return $null }
    $conVersion = $drivers | ForEach-Object {
        $m = [regex]::Match($_.Name, '\(v([\d\.]+)\)')
        [PSCustomObject]@{ Name = $_.Name; Version = if ($m.Success) { [Version]$m.Groups[1].Value } else { [Version]'0.0' } }
    }
    return ($conVersion | Sort-Object Version -Descending | Select-Object -First 1).Name
}

# Modelo "limpio" para mostrar: sin el serial repetido ni la version de firmware final
# (ej: "Marca Modelo123 SERIAL0001 ABCD.123.456" -> "Marca Modelo123").
function Get-ModeloLimpio {
    param ($Dispositivo)
    $modelo = $Dispositivo.Modelo
    if (-not $modelo) { return $null }
    $limpio = $modelo
    if ($Dispositivo.Serial) { $limpio = $limpio -replace [regex]::Escape($Dispositivo.Serial), '' }
    $limpio = ($limpio -replace '\s+[A-Za-z0-9]+\.\d+\.\d+\s*$', '' -replace '\s{2,}', ' ').Trim()
    if (-not $limpio) { $limpio = $modelo }
    return $limpio
}

#endregion


# =====================================================================================
#region FUNCIONES DE LIMPIEZA (Spooler, impresoras, puertos, iconos fantasma)
# =====================================================================================

# Reinicia el servicio de impresion y borra los trabajos trabados.
# Devuelve $true si el Spooler quedo funcionando.
function Reset-Spooler {
    Write-Log 'Deteniendo el servicio Spooler...'
    try {
        Stop-Service -Name 'Spooler' -Force -ErrorAction Stop
    } catch {
        Write-Log "No se pudo detener el Spooler: $($_.Exception.Message)" 'ERROR'
        return $false
    }
    # Si el proceso quedo colgado, se mata para liberar los archivos de la cola.
    Stop-Process -Name 'spoolsv' -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3

    Write-Log 'Borrando trabajos de impresion trabados...'
    $cola = "$env:SystemRoot\System32\spool\PRINTERS\*.*"
    Remove-Item -Path $cola -Force -ErrorAction SilentlyContinue
    if (Test-Path $cola) { Write-Log 'Algunos trabajos de impresion no se pudieron borrar.' 'WARN' }
    else                 { Write-Log 'Cola de impresion vacia.' 'OK' }

    if ($LimpiarTempWindows) {
        Write-Log 'Limpiando C:\Windows\Temp (opcion activada en la configuracion)...'
        Remove-Item -Path "$env:SystemRoot\Temp\*.*" -Force -Recurse -ErrorAction SilentlyContinue
    }

    Write-Log 'Iniciando el servicio Spooler...'
    try {
        Start-Service -Name 'Spooler' -ErrorAction Stop
        Start-Sleep -Seconds 2
    } catch {
        Write-Log "No se pudo iniciar el Spooler: $($_.Exception.Message)" 'ERROR'
        return $false
    }
    $estado = (Get-Service -Name 'Spooler').Status
    if ($estado -ne 'Running') {
        Write-Log "El Spooler no quedo funcionando. Estado: $estado" 'ERROR'
        return $false
    }
    Write-Log 'Spooler funcionando.' 'OK'
    return $true
}

# Borra las conexiones a impresoras compartidas del usuario (HKCU\Printers\Connections).
# Cada conexion es una SUBCLAVE del registro (ej: ",,servidor,impresora"), no un valor.
# Devuelve cuantas borro.
function Remove-UserPrinterConnections {
    $conexiones = @(Get-ChildItem -Path 'HKCU:\Printers\Connections' -ErrorAction SilentlyContinue)
    Write-Log "Conexiones a impresoras compartidas del usuario: $($conexiones.Count)"
    $borradas = 0
    foreach ($c in $conexiones) {
        try {
            Remove-Item -Path $c.PSPath -Recurse -Force -ErrorAction Stop
            Write-Log "Conexion borrada: $($c.PSChildName)" 'OK'
            $borradas++
        } catch {
            Write-Log "No se pudo borrar la conexion $($c.PSChildName): $($_.Exception.Message)" 'ERROR'
        }
    }
    return $borradas
}

# Borra los dispositivos PnP de clase PrintQueue que Windows deja al borrar una impresora.
# Sin esto, cada reinstalacion deja un icono "fantasma" duplicado en Dispositivos e impresoras.
#   -Name          : borra los dispositivos con ese nombre.
#   -SoloFantasmas : borra los que ya no estan presentes (restos de impresoras borradas).
# La cola raiz "SWD\PRINTENUM\PRINTQUEUES" no se toca nunca.
function Remove-PrintQueueDevice {
    param ([string]$Name, [switch]$SoloFantasmas)
    $devs = Get-PnpDevice -Class PrintQueue -ErrorAction SilentlyContinue |
        Where-Object { $_.InstanceId -ne 'SWD\PRINTENUM\PRINTQUEUES' }
    if ($Name)          { $devs = $devs | Where-Object { $_.FriendlyName -eq $Name } }
    if ($SoloFantasmas) { $devs = $devs | Where-Object { -not $_.Present } }
    foreach ($d in $devs) {
        $salida = pnputil /remove-device "$($d.InstanceId)" 2>&1
        if ($LASTEXITCODE -eq 0) { Write-Log "  Icono eliminado: $($d.FriendlyName) ($($d.InstanceId))" }
        else                     { Write-Log "  No se pudo eliminar el icono $($d.InstanceId): $salida" 'WARN' }
    }
}

# Borra las impresoras de red (puerto TCP/IP o WSD) y las virtuales de $ImpresorasVirtualesABorrar.
# Conserva las USB y las de $ImpresorasAConservar.
# Devuelve un objeto con la lista de borradas y de conservadas.
function Remove-NetworkPrinters {
    $impresoras = @(Get-Printer -ErrorAction SilentlyContinue)
    Write-Log "Impresoras instaladas antes de borrar: $($impresoras.Count)"
    $borradas    = @()
    $conservadas = @()
    foreach ($imp in $impresoras) {
        $puerto     = Get-PrinterPort -Name $imp.PortName -ErrorAction SilentlyContinue
        $esDeRed    = $puerto -and ($puerto.Name -like 'IP_*' -or $puerto.Name -like 'WSD-*' -or $puerto.Description -like '*TCP/IP*')
        $esVirtual  = @($ImpresorasVirtualesABorrar | Where-Object { $imp.Name -like $_ }).Count -gt 0
        $esUsb      = $puerto -and $puerto.Name -like 'USB*'
        $conservar  = $esUsb -or ($ImpresorasAConservar -contains $imp.Name)

        if (($esDeRed -or $esVirtual) -and -not $conservar) {
            try {
                Remove-Printer -Name $imp.Name -ErrorAction Stop
                Write-Log "Impresora borrada: $($imp.Name) (puerto $($imp.PortName))" 'OK'
                Remove-PrintQueueDevice -Name $imp.Name
                $borradas += $imp.Name
            } catch {
                Write-Log "No se pudo borrar la impresora $($imp.Name): $($_.Exception.Message)" 'ERROR'
            }
        } else {
            Write-Log "Se conserva: $($imp.Name) (puerto $($imp.PortName))"
            $conservadas += $imp.Name
        }
    }
    Write-Log 'Limpiando iconos fantasma de impresoras ya borradas...'
    Remove-PrintQueueDevice -SoloFantasmas
    return [PSCustomObject]@{ Borradas = $borradas; Conservadas = $conservadas }
}

# Borra los puertos TCP/IP y WSD que quedaron sin uso. Devuelve cuantos borro.
# (Un puerto en uso por una impresora conservada no se puede borrar: se anota en el log.)
function Remove-NetworkPorts {
    $puertos = @(Get-PrinterPort -ErrorAction SilentlyContinue |
                 Where-Object { $_.Description -like '*TCP/IP*' -or $_.Name -like 'WSD-*' })
    Write-Log "Puertos TCP/IP y WSD encontrados: $($puertos.Count)"
    $borrados = 0
    foreach ($p in $puertos) {
        try {
            Remove-PrinterPort -Name $p.Name -ErrorAction Stop
            Write-Log "Puerto borrado: $($p.Name)" 'OK'
            $borrados++
        } catch {
            Write-Log "No se pudo borrar el puerto $($p.Name) (probablemente en uso): $($_.Exception.Message)"
        }
    }
    return $borrados
}

#endregion


# =====================================================================================
#region FUNCIONES DE INSTALACION Y CIERRE (instalar, inventario, predeterminada)
# =====================================================================================

# Nombre con el que se instala la impresora: serial > nombre de red > IMP_<ip>.
# El serial es lo mas estable: no cambia aunque cambien la IP o el nombre de red.
function Get-PrinterInstallName {
    param ($Dispositivo)
    if ($Dispositivo.Serial) { return $Dispositivo.Serial }
    if ($Dispositivo.Nombre) { return ($Dispositivo.Nombre -replace '\.local$', '') }
    return "IMP_$($Dispositivo.IP)"
}

# Instala una impresora: crea un puerto TCP/IP nuevo y agrega la impresora con su driver.
# Comentario de la impresora: "<modelo limpio> <nombre> <ip>".
# Completa $Dispositivo.Impresora y $Dispositivo.Resultado.
function Install-NetworkPrinter {
    param ($Dispositivo)
    $nombre     = Get-PrinterInstallName $Dispositivo
    $modelo     = Get-ModeloLimpio $Dispositivo
    if (-not $modelo) { $modelo = $Dispositivo.Marca }
    $comentario = "$modelo $nombre $($Dispositivo.IP)"
    $Dispositivo.Impresora = $nombre
    Write-Log "Instalando $($Dispositivo.Marca) $($Dispositivo.IP) como '$nombre' (driver: $($Dispositivo.Driver))"

    if (Get-Printer -Name $nombre -ErrorAction SilentlyContinue) {
        Write-Log "Ya existe una impresora llamada '$nombre'. Se deja como esta." 'WARN'
        $Dispositivo.Resultado = 'Ya existia'
        return
    }

    # El puerto lleva fecha y hora para que nunca choque con un puerto viejo que no se
    # haya podido borrar (por ejemplo, uno en uso por otra impresora).
    $puerto = "IP_$($Dispositivo.IP)_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    try {
        Add-PrinterPort -Name $puerto -PrinterHostAddress $Dispositivo.IP -ErrorAction Stop
        Add-Printer -Name $nombre -DriverName $Dispositivo.Driver -PortName $puerto -Comment $comentario -ErrorAction Stop
        Write-Log "Instalada: '$nombre' - $comentario (puerto $puerto)" 'OK'
        $Dispositivo.Resultado = 'Instalada'
    } catch {
        Write-Log "Fallo la instalacion de '$nombre': $($_.Exception.Message)" 'ERROR'
        $Dispositivo.Resultado = "Error: $($_.Exception.Message)"
    }
}

# Guarda un CSV con una fila por equipo detectado (separador ";" para Excel en espanol).
# Se omite si el script se ejecuto con -SinInventario.
# Si la carpeta del script no permite escribir, se guarda en la carpeta de respaldo.
function Export-Inventario {
    param ($Dispositivos, [string]$IPLocal)
    if ($SinInventario) { Write-Log 'Inventario CSV desactivado (-SinInventario).'; return }
    if (-not $Dispositivos) { return }
    $fecha = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $filas = $Dispositivos | ForEach-Object {
        [PSCustomObject]@{
            Fecha         = $fecha
            PC            = $env:COMPUTERNAME
            Usuario       = $env:USERNAME
            IP_PC         = $IPLocal
            IP            = $_.IP
            Marca         = $_.Marca
            Modelo        = $_.Modelo
            Serial        = $_.Serial
            NombreRed     = $_.Nombre
            MAC           = $_.MAC
            FabricanteMAC = $_.FabricanteMAC
            Deteccion     = $_.Deteccion
            Evidencia     = $_.Evidencia
            MarcaDescartada = $_.MarcaDescartada
            Impresora     = $_.Impresora
            Driver        = $_.Driver
            Resultado     = if ($_.Resultado) { $_.Resultado } else { $_.Accion }
        }
    }
    try {
        $filas | Export-Csv -Path $ArchivoInventario -NoTypeInformation -Delimiter ';' -Encoding UTF8 -ErrorAction Stop
        Write-Log "Inventario guardado: $ArchivoInventario" 'OK'
    } catch {
        Write-Log "No se pudo escribir $ArchivoInventario ($($_.Exception.Message)). Se usa la carpeta de respaldo."
        try {
            New-Item -ItemType Directory -Path $CarpetaInventarioRespaldo -Force | Out-Null
            $respaldo = Join-Path $CarpetaInventarioRespaldo (Split-Path $ArchivoInventario -Leaf)
            $filas | Export-Csv -Path $respaldo -NoTypeInformation -Delimiter ';' -Encoding UTF8 -ErrorAction Stop
            Write-Log "Inventario guardado en: $respaldo" 'OK'
        } catch {
            Write-Log "Tampoco se pudo guardar el inventario de respaldo: $($_.Exception.Message)"
        }
    }
}

# Devuelve la IP a la que apunta un puerto de impresora, o $null.
# Primero pregunta al puerto (puertos TCP/IP); si no, busca una IP dentro del nombre
# del puerto (ej: "IP_192.168.1.191_20260101_120000").
function Get-IPDePuerto {
    param ([string]$NombrePuerto)
    if (-not $NombrePuerto) { return $null }
    $puerto = Get-PrinterPort -Name $NombrePuerto -ErrorAction SilentlyContinue
    if ($puerto -and $puerto.PrinterHostAddress) { return $puerto.PrinterHostAddress }
    if ($NombrePuerto -match '(\d{1,3}\.){3}\d{1,3}') { return $Matches[0] }
    return $null
}

# Lee la impresora predeterminada que tenia el usuario ANTES de que el script toque nada.
# Puede estar mal configurada (driver equivocado, IP vieja, etc.): no importa, solo sirve
# de referencia para elegir la nueva predeterminada en el menu final.
# Queda en el log y se muestra arriba del menu. Devuelve $null si no habia ninguna.
function Get-PredeterminadaAnterior {
    $p = Get-CimInstance -ClassName Win32_Printer -Filter 'Default=TRUE' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $p) {
        Write-Log 'Predeterminada anterior: no habia ninguna.'
        return $null
    }
    $a = [PSCustomObject]@{
        Nombre     = $p.Name
        Driver     = $p.DriverName
        Puerto     = $p.PortName
        IP         = Get-IPDePuerto $p.PortName
        Comentario = $p.Comment
        Ubicacion  = $p.Location
        Servidor   = $p.ServerName   # Solo si era una impresora compartida de un servidor
    }
    Write-Log ("Predeterminada anterior: Nombre: $(Format-Valor $a.Nombre) | Driver: $(Format-Valor $a.Driver) | " +
               "Puerto: $(Format-Valor $a.Puerto) | IP: $(Format-Valor $a.IP) | Comentario: $(Format-Valor $a.Comentario) | " +
               "Ubicacion: $(Format-Valor $a.Ubicacion) | Servidor: $(Format-Valor $a.Servidor)")
    return $a
}

# Menu para elegir la impresora predeterminada CON LAS FLECHAS del teclado.
#   ARRIBA / ABAJO : mueve la seleccion. Arranca en la impresora "ANTES" (misma IP o
#                    mismo nombre que la predeterminada anterior); si no hay, en la actual.
#   ENTER          : confirma. Si esta marcada "No cambiar (salir)", no cambia nada.
#   ESC            : sale sin cambiar nada.
# Antes de fijarla se desactiva "Permitir que Windows administre la impresora
# predeterminada", porque si no Windows la cambia solo.
# Si la consola no permite leer teclas (ej: ejecucion sin ventana), no cambia nada.
function Select-DefaultPrinter {
    param ($Anterior)   # Resultado de Get-PredeterminadaAnterior (puede ser $null)
    $impresoras = @(Get-CimInstance -ClassName Win32_Printer -ErrorAction SilentlyContinue | Sort-Object Name)
    if ($impresoras.Count -eq 0) { return }
    $n = $impresoras.Count   # La opcion numero $n (la ultima) es "No cambiar (salir)"

    # Cual de las impresoras de ahora se parece a la predeterminada anterior:
    # primero por IP (la impresora fisica es la misma), si no por nombre.
    $iAnterior = -1
    if ($Anterior) {
        for ($i = 0; $i -lt $n -and $iAnterior -lt 0; $i++) {
            if ($Anterior.IP -and (Get-IPDePuerto $impresoras[$i].PortName) -eq $Anterior.IP) { $iAnterior = $i }
        }
        for ($i = 0; $i -lt $n -and $iAnterior -lt 0; $i++) {
            if ($impresoras[$i].Name -eq $Anterior.Nombre) { $iAnterior = $i }
        }
    }

    # Arma el texto de la fila $i. La fila elegida lleva ">" adelante.
    $armarFila = {
        param ([int]$i, [bool]$marcada)
        $flecha = if ($marcada) { '>' } else { ' ' }
        if ($i -lt $n) {
            $p = $impresoras[$i]
            $estado = if ($p.Default) { 'ACTUAL' } elseif ($i -eq $iAnterior) { 'ANTES' } else { '' }
            $celdas = @($p.Name, $(if ($p.Comment) { $p.Comment } else { '-' }), $estado)
        } else {
            $celdas = @('No cambiar (salir)', '', '')
        }
        "  $flecha " + (Format-Celda $celdas[0] 26) + '  ' + (Format-Celda $celdas[1] 62) + '  ' + (Format-Celda $celdas[2] 7)
    }
    # Dibuja la fila $i: la elegida resaltada (fondo celeste), la actual en verde,
    # la parecida a la anterior en amarillo.
    $dibujarFila = {
        param ([int]$i, [bool]$marcada)
        $texto = & $armarFila $i $marcada
        if     ($marcada)                 { Write-Host $texto -ForegroundColor Black -BackgroundColor Cyan }
        elseif ($i -ge $n)                { Write-Host $texto -ForegroundColor DarkGray }
        elseif ($impresoras[$i].Default)  { Write-Host $texto -ForegroundColor Green }
        elseif ($i -eq $iAnterior)        { Write-Host $texto -ForegroundColor Yellow }
        else                              { Write-Host $texto -ForegroundColor White }
    }

    # Titulo, ayuda y encabezado
    $encabezado = '    ' + (Format-Celda 'Impresora' 26) + '  ' + (Format-Celda 'Comentario' 62) + '  ' + (Format-Celda 'Estado' 7)
    Write-Host ''
    Write-Host '  IMPRESORA PREDETERMINADA' -ForegroundColor Cyan
    # Referencia: la que tenia el usuario antes de ejecutar (aunque estuviera mal configurada)
    if ($Anterior) {
        Write-Host '  Antes de ejecutar era: ' -ForegroundColor Gray -NoNewline
        Write-Host (Format-Celda "$($Anterior.Nombre)   IP: $(Format-Valor $Anterior.IP)   Driver: $(Format-Valor $Anterior.Driver)" 80).TrimEnd() -ForegroundColor Yellow
        Write-Host (Format-Celda "                        Puerto: $(Format-Valor $Anterior.Puerto)   Comentario: $(Format-Valor $Anterior.Comentario)" 104).TrimEnd() -ForegroundColor DarkYellow
    } else {
        Write-Host '  Antes de ejecutar no habia impresora predeterminada.' -ForegroundColor Gray
    }
    Write-Host '  Flechas ARRIBA/ABAJO para elegir, ENTER para confirmar, ESC para salir sin cambiar.' -ForegroundColor Gray
    Write-Host $encabezado -ForegroundColor DarkCyan
    Write-Host ('  ' + ('-' * ($encabezado.Length - 2))) -ForegroundColor DarkGray
    Write-LogBloque (@('', '  IMPRESORA PREDETERMINADA', $encabezado) + @(0..$n | ForEach-Object { & $armarFila $_ $false }))

    # Seleccion inicial: la parecida a la anterior; si no hay, la predeterminada actual;
    # si tampoco hay, "No cambiar".
    $sel = $n
    for ($i = 0; $i -lt $n; $i++) { if ($impresoras[$i].Default) { $sel = $i } }
    if ($iAnterior -ge 0) { $sel = $iAnterior }

    # Primer dibujo completo. La fila de arriba se calcula DESPUES de dibujar, por si la
    # pantalla se desplazo al escribir.
    for ($i = 0; $i -le $n; $i++) { & $dibujarFila $i ($i -eq $sel) }
    $resultado = $null
    try {
        $yInicio = $Host.UI.RawUI.CursorPosition.Y - ($n + 1)
        try { [Console]::CursorVisible = $false } catch { }
        while (-not $resultado) {
            $tecla = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
            $anterior = $sel
            switch ($tecla.VirtualKeyCode) {
                38 { if ($sel -gt 0)  { $sel-- } }   # Flecha arriba
                40 { if ($sel -lt $n) { $sel++ } }   # Flecha abajo
                36 { $sel = 0 }                      # Inicio
                35 { $sel = $n }                     # Fin
                13 { $resultado = 'ENTER' }
                27 { $resultado = 'ESC' }
            }
            if ($sel -ne $anterior) {
                # Redibuja solo las dos filas que cambiaron
                $Host.UI.RawUI.CursorPosition = New-Object System.Management.Automation.Host.Coordinates 0, ($yInicio + $anterior)
                & $dibujarFila $anterior $false
                $Host.UI.RawUI.CursorPosition = New-Object System.Management.Automation.Host.Coordinates 0, ($yInicio + $sel)
                & $dibujarFila $sel $true
            }
        }
        $Host.UI.RawUI.CursorPosition = New-Object System.Management.Automation.Host.Coordinates 0, ($yInicio + $n + 1)
    } catch {
        Write-Log "No se pudo mostrar el menu con flechas: $($_.Exception.Message)"
        $resultado = 'ESC'
    } finally {
        try { [Console]::CursorVisible = $true } catch { }
    }

    if ($resultado -eq 'ESC' -or $sel -eq $n) {
        Write-Log "Impresora predeterminada: sin cambios ($resultado)."
        Write-Host ''
        Write-Host '  Predeterminada: sin cambios.' -ForegroundColor Gray
        Write-Host ''
        return
    }
    $elegida = $impresoras[$sel]
    try {
        # LegacyDefaultPrinterMode = 1 -> Windows deja de elegir la predeterminada por su cuenta.
        Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Windows' `
                         -Name 'LegacyDefaultPrinterMode' -Value 1 -Type DWord -ErrorAction Stop
        $r = Invoke-CimMethod -InputObject $elegida -MethodName SetDefaultPrinter -ErrorAction Stop
        if ($r.ReturnValue -eq 0) {
            Write-Log "Impresora predeterminada: $($elegida.Name)" 'OK'
            Write-Host "  Predeterminada: $($elegida.Name)" -ForegroundColor Green
        } else {
            Write-Log "Windows rechazo el cambio de predeterminada (codigo $($r.ReturnValue))." 'ERROR'
            Write-Host '  No se pudo cambiar la predeterminada.' -ForegroundColor Red
        }
    } catch {
        Write-Log "No se pudo fijar la impresora predeterminada: $($_.Exception.Message)" 'ERROR'
        Write-Host '  No se pudo cambiar la predeterminada.' -ForegroundColor Red
    }
    Write-Host ''
}

# Menu final: abrir los paneles de Windows para revisar las impresoras.
#   - Administracion de impresion (printmanagement.msc): consola completa de colas,
#     drivers y puertos. Solo existe en Windows Pro/Enterprise/Education.
#   - Impresoras y escaneres (Configuracion de Windows, ms-settings:printers).
# Se elige con las flechas: los 2 (predeterminado), uno solo, o ninguno. ESC = ninguno.
# Si la consola no permite leer teclas, no abre nada.
function Open-PanelesImpresion {
    $opciones = @(
        'Abrir los 2 paneles'
        'Solo Administracion de impresion  (printmanagement.msc)'
        'Solo Impresoras y escaneres  (Configuracion de Windows)'
        'Ninguno (salir)'
    )
    $sel = 0   # Predeterminado: los 2

    Write-Host ''
    Write-Host '  ABRIR PANELES DE IMPRESION' -ForegroundColor Cyan
    Write-Host '  Flechas ARRIBA/ABAJO para elegir, ENTER para confirmar, ESC para no abrir nada.' -ForegroundColor Gray
    $dibujar = {
        param ([int]$i, [bool]$marcada)
        $texto = '  ' + $(if ($marcada) { '>' } else { ' ' }) + ' ' + $opciones[$i].PadRight(70)
        if ($marcada) { Write-Host $texto -ForegroundColor Black -BackgroundColor Cyan }
        else          { Write-Host $texto -ForegroundColor White }
    }
    for ($i = 0; $i -lt $opciones.Count; $i++) { & $dibujar $i ($i -eq $sel) }

    $resultado = $null
    try {
        $yInicio = $Host.UI.RawUI.CursorPosition.Y - $opciones.Count
        try { [Console]::CursorVisible = $false } catch { }
        while (-not $resultado) {
            $tecla = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
            $anterior = $sel
            switch ($tecla.VirtualKeyCode) {
                38 { if ($sel -gt 0) { $sel-- } }                       # Flecha arriba
                40 { if ($sel -lt $opciones.Count - 1) { $sel++ } }     # Flecha abajo
                13 { $resultado = 'ENTER' }
                27 { $resultado = 'ESC' }
            }
            if ($sel -ne $anterior) {
                $Host.UI.RawUI.CursorPosition = New-Object System.Management.Automation.Host.Coordinates 0, ($yInicio + $anterior)
                & $dibujar $anterior $false
                $Host.UI.RawUI.CursorPosition = New-Object System.Management.Automation.Host.Coordinates 0, ($yInicio + $sel)
                & $dibujar $sel $true
            }
        }
        $Host.UI.RawUI.CursorPosition = New-Object System.Management.Automation.Host.Coordinates 0, ($yInicio + $opciones.Count)
    } catch {
        Write-Log "No se pudo mostrar el menu de paneles: $($_.Exception.Message)"
        $resultado = 'ESC'
    } finally {
        try { [Console]::CursorVisible = $true } catch { }
    }
    if ($resultado -eq 'ESC') { $sel = 3 }

    # Que abrir segun la opcion elegida
    $abrirAdmin   = $sel -in 0, 1
    $abrirAjustes = $sel -in 0, 2
    Write-Log "Paneles de impresion: opcion elegida '$($opciones[$sel])'."

    if ($abrirAdmin) {
        try {
            Start-Process -FilePath 'printmanagement.msc' -ErrorAction Stop
            Write-Log 'Abierto: Administracion de impresion.' 'OK'
            Write-Host '  Abriendo Administracion de impresion...' -ForegroundColor Green
        } catch {
            # Windows Home no trae printmanagement.msc
            Write-Log "No se pudo abrir Administracion de impresion: $($_.Exception.Message)"
            Write-Host '  Administracion de impresion no esta disponible en esta PC (Windows Home?).' -ForegroundColor Yellow
        }
    }
    if ($abrirAjustes) {
        try {
            Start-Process -FilePath 'ms-settings:printers' -ErrorAction Stop
            Write-Log 'Abierto: Impresoras y escaneres.' 'OK'
            Write-Host '  Abriendo Impresoras y escaneres...' -ForegroundColor Green
        } catch {
            Write-Log "No se pudo abrir Impresoras y escaneres: $($_.Exception.Message)"
            Write-Host '  No se pudo abrir Impresoras y escaneres.' -ForegroundColor Yellow
        }
    }
    if (-not $abrirAdmin -and -not $abrirAjustes) { Write-Host '  No se abre ningun panel.' -ForegroundColor Gray }
    Write-Host ''
}

#endregion


# =====================================================================================
#region PROGRAMA PRINCIPAL
# Se lee de arriba hacia abajo como una receta. Cada paso llama a funciones de arriba.
# =====================================================================================

Initialize-Ventana
Show-Cabecera

# --- Paso 0: permisos de administrador (el .bat ya los pide; esto es por si se corre suelto)
$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
           [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $esAdmin) {
    Write-Log 'Sin permisos de administrador.' 'ERROR'
    Show-Resultado 'ROJO' 'Faltan permisos de administrador' @("Ejecute Actualizar_Impresoras_v$VersionScript.bat (pide los permisos solo).")
    Exit-Script 2
}

# Control de version: el .bat y este script tienen que tener SIEMPRE la misma version.
# El .bat la deja en la variable de entorno VERSION_ACTUALIZAR_IMPRESORAS. Si no coincide,
# se avisa (no se frena: el script sigue funcionando igual).
if ($env:VERSION_ACTUALIZAR_IMPRESORAS -and $env:VERSION_ACTUALIZAR_IMPRESORAS -ne $VersionScript) {
    Write-Log "Version distinta: el .bat es v$($env:VERSION_ACTUALIZAR_IMPRESORAS) y el script es v$VersionScript." 'WARN'
    Write-Host "  AVISO: el .bat es v$($env:VERSION_ACTUALIZAR_IMPRESORAS) y el script es v$VersionScript. Deberian ser la misma version." -ForegroundColor Yellow
    Write-Host ''
}

# Antes de tocar nada: anotar cual era la impresora predeterminada (va al log y al menu final).
$predeterminadaAnterior = Get-PredeterminadaAnterior

# --- Paso 1: reiniciar la cola de impresion --------------------------------------------
Start-Paso 1 'Reiniciando la cola de impresion'
$spoolerOk = Reset-Spooler
Complete-Paso
if (-not $spoolerOk) {
    Show-Resultado 'ROJO' 'El servicio de impresion no arranca' @('No se toco ninguna impresora.', 'Reinicie la PC y vuelva a ejecutar. Si sigue igual, avise a soporte.')
    Exit-Script 2
}

# --- Paso 2: subred de la PC ----------------------------------------------------------
Start-Paso 2 'Detectando la red de la PC'
$red = Get-LocalSubnet
if (-not $red) {
    Write-Log 'La PC no tiene ninguna conexion de red con puerta de enlace (gateway).' 'ERROR'
    Complete-Paso 'FALLA'
    Show-Resultado 'ROJO' 'La PC no tiene conexion de red' @('No se toco ninguna impresora.', 'Verifique el cable de red o el wifi y vuelva a ejecutar.')
    Exit-Script 2
}
# Subredes a escanear: la de la PC + las adicionales (sin repetir). Se aceptan con o sin
# el cuarto numero ('10.20.30', '10.20.30.x', '10.20.30.0'): se toman los 3 primeros.
$subredes = @($red.Subred)
foreach ($s in $SubredesAdicionales) {
    if ([string]$s -match '^\s*(\d{1,3}\.\d{1,3}\.\d{1,3})') {
        if ($subredes -notcontains $Matches[1]) { $subredes += $Matches[1] }
    } else {
        Write-Log "Subred adicional mal escrita, se ignora: '$s' (formato: '10.20.30')" 'WARN'
    }
}
Write-Log "IP de la PC: $($red.IP) -> se escanea: $(($subredes | ForEach-Object { "$_.x" }) -join ', ') ($($HostsAEscanear.Count) direcciones por subred: .$($HostsAEscanear -join ', .'))"
$detalleRed = "IP $($red.IP)  (subred $($red.Subred).x)"
if ($subredes.Count -gt 1) { $detalleRed += "  + $($subredes.Count - 1) adicional(es)" }
Complete-Paso '' $detalleRed

# --- Paso 3: escaneo ------------------------------------------------------------------
Start-Paso 3 'Buscando impresoras'
$dispositivos = @(foreach ($s in $subredes) { Find-Printers -Subred $s })
$conMarca = @($dispositivos | Where-Object { $_.Marca })
Complete-Paso 'OK' "$($dispositivos.Count) equipos, $($conMarca.Count) impresoras"

# --- Paso 4: driver para cada impresora + tabla de lo encontrado ----------------------
Start-Paso 4 'Buscando drivers'
$driverPorMarca = @{}
foreach ($marca in $Marcas.Keys) {
    $driverPorMarca[$marca] = Get-LatestDriver -Patron $Marcas[$marca].Driver
    Write-Log "Driver $marca : $(Format-Valor $driverPorMarca[$marca])"
}
foreach ($d in $dispositivos) {
    if (-not $d.Marca)                      { $d.Accion = 'No es impresora' }
    elseif (-not $driverPorMarca[$d.Marca]) { $d.Accion = 'Falta driver' }
    else                                    { $d.Accion = 'Se instala'; $d.Driver = $driverPorMarca[$d.Marca] }
}
$marcasVistas  = @($conMarca | ForEach-Object { $_.Marca } | Select-Object -Unique)
$marcasConDrv  = @($marcasVistas | Where-Object { $driverPorMarca[$_] })
$marcasSinDrv  = @($marcasVistas | Where-Object { -not $driverPorMarca[$_] })
$detalleDrv    = if ($marcasSinDrv) { "faltan drivers: $($marcasSinDrv -join ', ')" } else { 'todas las marcas tienen driver' }
Complete-Paso $(if ($marcasSinDrv) { 'AVISO' } else { 'OK' }) $detalleDrv

if ($dispositivos) {
    $filas = foreach ($d in $dispositivos) {
        @{
            Celdas = @($d.IP, $(if ($d.Marca) { $d.Marca } else { $d.MarcaDescartada }), (Get-ModeloLimpio $d), $d.Serial, $(if ($d.Accion -eq 'Falta driver') { "Falta driver $($d.Marca)" } else { $d.Accion }))
            Color  = switch ($d.Accion) { 'Se instala' { 'Green' } 'Falta driver' { 'Yellow' } default { 'DarkGray' } }
        }
    }
    Write-Tabla -Titulo 'EQUIPOS ENCONTRADOS' -Filas $filas -Columnas @(
        @{ Titulo = 'IP';     Ancho = 15 }
        @{ Titulo = 'Marca';  Ancho = 8  }
        @{ Titulo = 'Modelo'; Ancho = 36 }
        @{ Titulo = 'Serial'; Ancho = 17 }
        @{ Titulo = 'Accion'; Ancho = 22 }
    )
}

# Seguridad: si no hay nada para instalar, no se borra nada.
$instalables = @($dispositivos | Where-Object { $_.Driver })
if ($instalables.Count -eq 0) {
    Export-Inventario $dispositivos $red.IP
    $lineas = @('No se borro ni se instalo nada: quedan las impresoras que ya habia.')
    if ($marcasSinDrv) { $lineas += "Instale el driver de: $($marcasSinDrv -join ', ') y vuelva a ejecutar." }
    else               { $lineas += 'Verifique que las impresoras esten encendidas y en red, y vuelva a ejecutar.' }
    Show-Resultado 'AMARILLO' 'No hay impresoras para instalar' $lineas
    Exit-Script 1
}

# --- Paso 5: borrar lo viejo ----------------------------------------------------------
Start-Paso 5 'Borrando impresoras viejas'
$conexiones = Remove-UserPrinterConnections
$borrado    = Remove-NetworkPrinters
$puertos    = Remove-NetworkPorts
Complete-Paso '' "$(@($borrado.Borradas).Count) borradas, $(@($borrado.Conservadas).Count) conservadas, $puertos puertos, $conexiones conexiones"

# --- Paso 6: instalar ------------------------------------------------------------------
Start-Paso 6 'Instalando impresoras'
$n = 0
foreach ($d in $instalables) {
    $n++
    Show-Avance "$($d.Marca) $($d.IP) ($n de $($instalables.Count))"
    Install-NetworkPrinter $d
}
$instaladas = @($instalables | Where-Object { $_.Resultado -in 'Instalada', 'Ya existia' })
Complete-Paso '' "$($instaladas.Count) de $($instalables.Count) instaladas"

$filas = foreach ($d in $instalables) {
    @{
        Celdas = @($d.Impresora, (Get-ModeloLimpio $d), $d.IP, $d.Resultado)
        Color  = if ($d.Resultado -in 'Instalada', 'Ya existia') { 'Green' } else { 'Red' }
    }
}
Write-Tabla -Titulo 'IMPRESORAS INSTALADAS' -Filas $filas -Columnas @(
    @{ Titulo = 'Impresora'; Ancho = 20 }
    @{ Titulo = 'Modelo';    Ancho = 36 }
    @{ Titulo = 'IP';        Ancho = 15 }
    @{ Titulo = 'Resultado'; Ancho = 27 }
)

# --- Inventario CSV (salvo con -SinInventario) --------------------------------------------------------
Export-Inventario $dispositivos $red.IP

# --- Resultado final (semaforo) --------------------------------------------------------
# Pendientes = impresoras de marca soportada que NO quedaron instaladas.
$pendientes = @($dispositivos | Where-Object { $_.Marca -and $_.Resultado -notin 'Instalada', 'Ya existia' })
if ($pendientes.Count -eq 0) {
    Show-Resultado 'VERDE' "Todo OK - $($instaladas.Count) impresora(s) instalada(s)" @()
    $codigo = 0
} else {
    $lineas = @()
    foreach ($p in $pendientes) {
        $motivo = if ($p.Accion -eq 'Falta driver') { "falta driver $($p.Marca)" } else { 'error al instalar (ver log)' }
        $lineas += "$($p.IP)  $(Format-Valor (Get-ModeloLimpio $p)): $motivo"
    }
    if (@($pendientes | Where-Object { $_.Accion -eq 'Falta driver' }).Count) {
        $lineas += "-> Instale el driver de: $(@($pendientes | Where-Object { $_.Accion -eq 'Falta driver' } | ForEach-Object { $_.Marca } | Select-Object -Unique) -join ', ') y vuelva a ejecutar."
    }
    if (@($pendientes | Where-Object { $_.Accion -ne 'Falta driver' }).Count) {
        $lineas += '-> Hubo errores de instalacion: avise a soporte.'
    }
    Show-Resultado 'AMARILLO' "$($instaladas.Count) instalada(s), $($pendientes.Count) sin instalar" $lineas
    $codigo = 1
}

# --- Impresora predeterminada ---------------------------------------------------------
Select-DefaultPrinter -Anterior $predeterminadaAnterior

# --- Paneles de Windows para revisar las impresoras (los 2 por defecto) ----------------
Open-PanelesImpresion

Exit-Script $codigo

#endregion
