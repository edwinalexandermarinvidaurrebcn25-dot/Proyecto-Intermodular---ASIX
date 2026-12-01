<#
.SYNOPSIS
    Crea y vincula la GPO de bloqueo automático de pantalla tras 10 minutos de inactividad.
.DESCRIPTION
    Configura los valores del registro en rama de usuario (HKCU\Control Panel\Desktop)
    y vincula la directiva a OU=Usuarios,DC=cibernova,DC=local.
.NOTES
    Proyecto Intermodular ASIX - Grupo 9 (CiberNova Solutions)
#>

Import-Module GroupPolicy
Import-Module ActiveDirectory

$GpoName  = "G9 - Bloqueo de pantalla"
$TargetOU = "OU=Usuarios,$((Get-ADDomain).DistinguishedName)"
$RegKey   = "HKCU\Control Panel\Desktop"

# Crear GPO si no existe previamente
if (-not (Get-GPO -Name $GpoName -ErrorAction SilentlyContinue)) {
    New-GPO -Name $GpoName -Comment "Bloqueo de sesion por inactividad (600s) - CiberNova Solutions" | Out-Null
}

# Configurar parámetros de protector de pantalla y bloqueo seguro
Set-GPRegistryValue -Name $GpoName -Key $RegKey -ValueName "ScreenSaveActive"    -Type String -Value "1"
Set-GPRegistryValue -Name $GpoName -Key $RegKey -ValueName "ScreenSaveTimeOut"   -Type String -Value "600"
Set-GPRegistryValue -Name $GpoName -Key $RegKey -ValueName "ScreenSaverIsSecure" -Type String -Value "1"
Set-GPRegistryValue -Name $GpoName -Key $RegKey -ValueName "SCRNSAVE.EXE"        -Type String -Value "scrnsave.scr"

# Vincular GPO al contenedor de usuarios
New-GPLink -Name $GpoName -Target $TargetOU -LinkEnabled Yes -ErrorAction SilentlyContinue | Out-Null

# Verificación de estado y enlace
Get-GPO -Name $GpoName
Get-GPInheritance -Target $TargetOU | Select-Object -ExpandProperty GpoLinks
