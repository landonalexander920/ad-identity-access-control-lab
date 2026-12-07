# Stage3-Collect.ps1
# SCIA 335 Stage 3 - read-only evidence collector. Changes NO settings.
# Run on DC01 and on one client:  powershell -ExecutionPolicy Bypass -File .\Stage3-Collect.ps1

$out = "$env:USERPROFILE\Desktop\Stage3_Evidence_$env:COMPUTERNAME.txt"
"Host: $env:COMPUTERNAME   Date: $(Get-Date)" | Out-File $out

function Run($title, [scriptblock]$cmd) {
    "`n===== $title =====" | Out-File $out -Append
    try   { & $cmd | Out-String -Width 200 | Out-File $out -Append }
    catch { "SKIPPED/ERROR: $($_.Exception.Message)" | Out-File $out -Append }
}

# ---- Communication security ----
Run "1 HTTPS bindings (IIS)"      { Import-Module WebAdministration -ErrorAction Stop; Get-WebBinding | Select protocol, bindingInformation }
Run "1 Certificates"              { Get-ChildItem Cert:\LocalMachine\My | Select Subject, NotAfter }
Run "2 Firewall profiles"         { Get-NetFirewallProfile | Select Name, Enabled, DefaultInboundAction }
Run "2 Inbound allow rules"       { Get-NetFirewallRule -Enabled True -Direction Inbound -Action Allow | Select DisplayName, Profile | Sort DisplayName }
Run "3 RDP (1 = disabled)"        { (Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server').fDenyTSConnections }
Run "4 Port checks to DC01"       { 443,3389,25,21 | ForEach-Object { Test-NetConnection DC01 -Port $_ -WarningAction SilentlyContinue | Select RemotePort, TcpTestSucceeded } }
Run "5 TLS protocol registry"     { Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols' -Recurse | Get-ItemProperty | Select PSChildName, Enabled, DisabledByDefault }

# ---- Access control ----
Run "6 Default password policy"   { Get-ADDefaultDomainPasswordPolicy }
Run "6 Fine-grained policies"     { Get-ADFineGrainedPasswordPolicy -Filter * | Select Name, Precedence, LockoutThreshold, MinPasswordLength, AppliesTo }
Run "7 Local Administrators"      { Get-LocalGroupMember Administrators }
Run "8 Logon banner"              { Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' | Select legalnoticecaption, legalnoticetext }
Run "9 Defender"                  { Get-MpComputerStatus | Select AMServiceEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated }
Run "10 Audit policy"             { auditpol /get /category:"Logon/Logoff" }

Write-Host "Done. Saved to $out"
