# =====================================================================================
#  config.local.ejemplo.ps1  -  EJEMPLO de configuracion local
#
#  1. Copiar este archivo como "config.local.ps1" en la MISMA carpeta que Script_vX.Y.ps1.
#  2. Cambiar los valores segun su red.
#  El script lo carga solo y estos valores reemplazan a los por defecto.
#  "config.local.ps1" esta en .gitignore: sus datos no se publican.
#  La subred de la PC se detecta sola; aca solo se ajusta QUE se escanea.
#  Explicacion completa: Script_vX.Y.ps1, seccion CONFIGURACION > RED.
# =====================================================================================

# Ultimo numero de las IPs a escanear dentro de cada subred.
# Rango continuo: inicio..fin   |   Sueltos: separados por comas   |   Combinar con +
$HostsAEscanear = @(180..199) + @(230, 231)

# Otras subredes para escanear ADEMAS de la de la PC (3 primeros numeros).
# Vacio = solo la subred de la PC (lo normal).
$SubredesAdicionales = @()
# $SubredesAdicionales = @('10.20.30', '192.168.5')

# Tambien se puede redefinir cualquier otra variable de la seccion CONFIGURACION, ej:
# $ComunidadSnmp = 'public'
# $ImpresorasAConservar = @('PDF24', 'Microsoft Print to PDF')
