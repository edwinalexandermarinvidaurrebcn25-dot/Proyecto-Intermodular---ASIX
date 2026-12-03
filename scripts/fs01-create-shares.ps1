<#
.SYNOPSIS
    Crea las 10 carpetas departamentales de CiberNova Solutions, configura ACLs NTFS
    sin herencia y publica los recursos compartidos SMB con enumeración basada en acceso.
.NOTES
    Proyecto Intermodular ASIX - Grupo 9 (CiberNova Solutions)
#>

$deps = @(
    'Direccion', 'Administracion', 'RRHH', 'Comercial', 'Marketing',
    'Consultoria', 'Desarrollo', 'Sistemas', 'Soporte', 'Legal'
)

$root   = 'C:\CiberNova\Departamentos'
$admins = ([Security.Principal.SecurityIdentifier]'S-1-5-32-544').Translate([Security.Principal.NTAccount]).Value

foreach ($d in $deps) {
    $g = "CIBERNOVA\GG_$d"
    $r = Join-Path $root $d

    New-Item -ItemType Directory -Force -Path $r | Out-Null

    # Deshabilitar herencia y asignar Full Control a Administradores/SYSTEM y Modify al grupo GG_*
    icacls $r /inheritance:r /grant:r "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" "$($g):(OI)(CI)M" | Out-Null

    # Crear recurso SMB si no existe con Access-Based Enumeration activado
    if (-not (Get-SmbShare -Name $d -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name $d -Path $r -ChangeAccess $g -FullAccess $admins -FolderEnumerationMode AccessBased | Out-Null
    }
}
