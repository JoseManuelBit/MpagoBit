# Generar certificados SSL auto-firmados para Node.js
$certPath = "C:\DEVNode\MPagoBit\ssl"
if (!(Test-Path $certPath)) {
    New-Item -ItemType Directory -Path $certPath | Out-Null
}

# Crear certificado auto-firmado
$cert = New-SelfSignedCertificate -DnsName "dev.bit.com.ar", "localhost", "10.15.118.56" `
    -CertStoreLocation "cert:\CurrentUser\My" `
    -KeyExportPolicy Exportable `
    -NotAfter (Get-Date).AddYears(2)

Write-Host "✅ Certificado creado: $($cert.Thumbprint)"

# Exportar como PFX
$pwd = ConvertTo-SecureString -String "bitsoft2024" -Force -AsPlainText
$pfxPath = Join-Path $certPath "server.pfx"
Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $pwd | Out-Null

# Exportar certificado público (CRT)
$certBytes = $cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert)
$certPem = "-----BEGIN CERTIFICATE-----`n"
$certPem += [System.Convert]::ToBase64String($certBytes, [System.Base64FormattingOptions]::InsertLineBreaks)
$certPem += "`n-----END CERTIFICATE-----"
Set-Content -Path (Join-Path $certPath "server.crt") -Value $certPem

# Exportar clave privada
$rsaKey = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
$keyBytes = $rsaKey.ExportRSAPrivateKey()
$keyPem = "-----BEGIN RSA PRIVATE KEY-----`n"
$keyPem += [System.Convert]::ToBase64String($keyBytes, [System.Base64FormattingOptions]::InsertLineBreaks)
$keyPem += "`n-----END RSA PRIVATE KEY-----"
Set-Content -Path (Join-Path $certPath "server.key") -Value $keyPem

Write-Host "✅ Archivos creados:"
Write-Host "   - $certPath\server.crt (Certificado)"
Write-Host "   - $certPath\server.key (Clave privada)"
Write-Host "   - $certPath\server.pfx (Certificado completo)"
