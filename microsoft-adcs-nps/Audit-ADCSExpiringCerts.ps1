<#
.SYNOPSIS
    Queries Issuing CA for certificates expiring within WarningDays to prevent silent LDAPS/NPS outages.
#>
[CmdletBinding()]
param([int]$WarningDays = 45, [string]$OutputCsv = "./reports/adcs-expiring.csv")

$now = Get-Date
$cutoff = $now.AddDays($WarningDays)
$rows = certutil -view -restrict "Disposition=20,NotAfter>=$($now.ToString('MM/dd/yyyy')),NotAfter<=$($cutoff.ToString('MM/dd/yyyy'))" -out "RequestID,CommonName,CertificateTemplate,NotAfter" csv | ConvertFrom-Csv
$dir = Split-Path -Path $OutputCsv -Parent
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$rows | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Exported $(@($rows).Count) expiring certificates -> $OutputCsv"
