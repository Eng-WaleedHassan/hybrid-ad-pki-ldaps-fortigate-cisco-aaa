<#
.SYNOPSIS
    Tests LDAPS (TCP 636) TLS handshake and certificate expiration across all Domain Controllers.
#>
[CmdletBinding()]
param([string[]]$DomainControllers = @('dc01.corp.local', 'dc02.corp.local'))

foreach ($dc in $DomainControllers) {
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient($dc, 636)
        $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, ({ $true }))
        $ssl.AuthenticateAsClient($dc)
        $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
        [PSCustomObject]@{
            DomainController = $dc
            LDAPS_636        = 'OK'
            Subject          = $cert.Subject
            ExpiresUtc       = $cert.NotAfter.ToUniversalTime().ToString('u')
            DaysRemaining    = [math]::Round(($cert.NotAfter - (Get-Date)).TotalDays, 0)
        }
        $ssl.Close(); $tcp.Close()
    }
    catch {
        [PSCustomObject]@{ DomainController = $dc; LDAPS_636 = 'FAILED'; Subject = $_.Exception.Message; ExpiresUtc = $null; DaysRemaining = -1 }
    }
}
