<#
.SYNOPSIS
    Aprovisionamiento automatizado de OUs, 89 usuarios y 10 grupos de seguridad en Active Directory.
.DESCRIPTION
    Importa usuarios desde usuarios_cibernova.csv (UTF-8, delimitador ';'), crea las unidades
    organizativas por departamento, da de alta las cuentas con splatting (@p) y las asigna
    a sus respectivos grupos globales GG_<Departamento>.
.NOTES
    Proyecto Intermodular ASIX - Grupo 9 (CiberNova Solutions)
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$CsvPath = "$env:USERPROFILE\Downloads\usuarios_cibernova.csv",

    [Parameter(Mandatory = $true)]
    [SecureString]$InitialPassword
)

Import-Module ActiveDirectory

if (-not (Test-Path -LiteralPath $CsvPath)) {
    throw "No se encuentra el archivo CSV en la ruta especificada: $CsvPath"
}

$DomainDN = (Get-ADDomain).DistinguishedName
$OUUsuarios = "OU=Usuarios,$DomainDN"
$OUGrupos   = "OU=Grupos,$DomainDN"

# 1. Creación de Unidades Organizativas base si no existen
foreach ($ou in @(
    @{ Name = "Usuarios"; Path = $DomainDN },
    @{ Name = "Grupos";   Path = $DomainDN }
)) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$($ou.Name)'" -SearchBase $ou.Path -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou.Name -Path $ou.Path -ProtectedFromAccidentalDeletion $true
    }
}

# 2. Importación de registros CSV
$Users = @(Import-Csv -LiteralPath $CsvPath -Delimiter ";" -Encoding UTF8)
Write-Host "Registros cargados desde CSV: $($Users.Count)" -ForegroundColor Cyan

foreach ($u in $Users) {
    $DeptNormalizado = ($u.Departamento -replace '[^a-zA-Z0-9]', '')
    $SubOU = "OU=$($u.Departamento),$OUUsuarios"

    # Crear Sub-OU de departamento si no existe
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$($u.Departamento)'" -SearchBase $OUUsuarios -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $u.Departamento -Path $OUUsuarios -ProtectedFromAccidentalDeletion $true
    }

    # Crear Grupo Global GG_<Departamento> si no existe
    $GroupName = "GG_$DeptNormalizado"
    if (-not (Get-ADGroup -Filter "Name -eq '$GroupName'" -SearchBase $OUGrupos -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $GroupName -SamAccountName $GroupName -GroupCategory Security -GroupScope Global -Path $OUGrupos
    }

    # Alta de usuario mediante splatting (@p) evitando duplicados
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.Usuario)'" -ErrorAction SilentlyContinue)) {
        $FullName = "$($u.Nombre) $($u.Apellido1) $($u.Apellido2)".Trim()
        $p = @{
            Name                  = $FullName
            GivenName             = $u.Nombre
            Surname               = "$($u.Apellido1) $($u.Apellido2)".Trim()
            SamAccountName        = $u.Usuario
            UserPrincipalName     = "$($u.Usuario)@cibernova.local"
            Department            = $u.Departamento
            Title                 = $u.Puesto
            City                  = $u.Sede
            Path                  = $SubOU
            AccountPassword       = $InitialPassword
            Enabled               = $true
            ChangePasswordAtLogon = $true
        }
        New-ADUser @p
    }

    # Asignación al grupo departamental
    Add-ADGroupMember -Identity $GroupName -Members $u.Usuario -ErrorAction SilentlyContinue
}

Write-Host "Aprovisionamiento completado correctamente." -ForegroundColor Green
