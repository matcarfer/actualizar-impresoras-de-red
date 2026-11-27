@echo off
REM ==================================================================================
REM  ACTUALIZAR IMPRESORAS DE RED  -  v2.5
REM
REM  Creador  : Matías Ferrero  -  GitHub: matcarfer  (https://github.com/matcarfer)
REM  Licencia : GNU GPL v3.0 o posterior. Software libre, SIN NINGUNA GARANTIA.
REM             Ver el archivo LICENSE o https://www.gnu.org/licenses/
REM  Descargo : el creador NO se hace cargo de NADA. Quien lo ejecuta, lo modifica o
REM             lo distribuye lo hace bajo su propia y exclusiva responsabilidad.
REM  IA       : hecho con asistencia de IA (Claude, de Anthropic), bajo la direccion,
REM             prueba y revision del creador.
REM ==================================================================================
REM
REM  Actualizar_Impresoras_vX.Y.bat
REM  Lanza Script_vX.Y.ps1 (misma carpeta y MISMA version) con permisos de administrador.
REM
REM  - Si ya tiene permisos: ejecuta el script y muestra el codigo de salida.
REM  - Si no los tiene: se vuelve a abrir solo pidiendo permisos (ventana de UAC).
REM    Si el .bat esta en una unidad de red (ej: R:), se relanza con la ruta UNC
REM    (\\servidor\recurso\...), porque la sesion elevada no ve las unidades mapeadas.
REM
REM  Codigos de salida del script:
REM    0 = todo instalado   1 = alguna impresora sin instalar   2 = error grave
REM ==================================================================================

REM VERSION: el .bat y el script tienen que tener SIEMPRE la misma version, tambien en el
REM NOMBRE del archivo (Actualizar_Impresoras_v2.5.bat ejecuta Script_v2.5.ps1).
REM Version nueva: renombrar los 2 archivos y cambiar el numero aca y en el script
REM ($VersionScript y encabezado). El script compara las versiones al arrancar.
set "VERSION_ACTUALIZAR_IMPRESORAS=2.5"
set "SCRIPT=Script_v%VERSION_ACTUALIZAR_IMPRESORAS%.ps1"
title Actualizar Impresoras de RED v%VERSION_ACTUALIZAR_IMPRESORAS%

net session >nul 2>&1
if %errorlevel% neq 0 goto :ELEVAR

if not exist "%~dp0%SCRIPT%" (
    echo ERROR: no se encuentra %SCRIPT% en esta carpeta.
    echo El .bat y el script tienen que estar juntos y tener la misma version.
    pause
    exit /b 2
)
echo Permisos de administrador verificados. Ejecutando %SCRIPT%...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0%SCRIPT%"
set "CODIGO=%errorlevel%"
echo.
echo %SCRIPT% finalizado. Codigo de salida: %CODIGO%
echo   (0 = todo instalado, 1 = alguna impresora sin instalar, 2 = error grave)
echo.
pause
exit /b %CODIGO%

:ELEVAR
echo Solicitando permisos de administrador...
REM Convierte la letra de unidad de red a ruta UNC y relanza este .bat elevado.
set "BAT_ACTUAL=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p = $env:BAT_ACTUAL; $u = (Get-CimInstance Win32_LogicalDisk -Filter ('DeviceID=''' + $p.Substring(0,2) + '''')).ProviderName; if ($u) { $p = $u + $p.Substring(2) }; $q = [char]34; try { Start-Process -FilePath $env:ComSpec -ArgumentList ('/c ' + $q + $q + $p + $q + $q) -Verb RunAs -ErrorAction Stop } catch { Write-Host 'No se otorgaron permisos de administrador.'; exit 1 }"
if %errorlevel% neq 0 (
    echo.
    echo No se pudo continuar sin permisos de administrador.
    pause
)
exit /b
