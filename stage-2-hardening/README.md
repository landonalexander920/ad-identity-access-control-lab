# Stage 2: Secure the Windows Environment

Built and secured a small enterprise network for my SCIA 335 Network Security class at Frostburg State. Everything was done in VMware with a real Windows Server domain, not a simulation.

## What this is

Stage 1 was building the network from scratch: a domain controller (pharmacy.local) running Active Directory, DNS, and DHCP, plus two client machines joined to the domain, one for a Sales group and one for a Managers group with different access levels.

Stage 2 was locking it down. That's what this folder covers.

## What I secured

- **Firewall rules** - locked down inbound traffic to only the ports the network actually needs (HTTPS, FTP, SMTP, DNS, AD services), everything else blocked by default
- **Remote Desktop** - disabled on both client machines, only allowed on the domain controller and restricted to the Administrators group
- **VPN** - stood up a server-side VPN using Windows RRAS so remote access to the domain doesn't depend on exposing RDP to the internet
- **DNS hardening** - secure-only dynamic updates and DNS scavenging so stale or spoofed records don't stick around
- **Password policy** - fine-grained password policies (PSOs) for admins and managers with stricter length, age, and lockout rules than the domain default
- **Role-based admin rights** - only the Managers group got local admin rights on their machine, Sales did not
- **Logon banner** - required legal notice banner on login
- **Endpoint protection** - verified Microsoft Defender real-time and cloud-delivered protection was active
- **HTTPS/SSL** - SSL cert bound to the web server, traffic encrypted instead of plaintext HTTP
- **SMTP hardening** - mail server locked to authenticated users only, tested that it correctly refuses to relay to outside domains

## Why it's set up this way

Every control here maps back to a basic security idea: least privilege (Sales doesn't get admin rights or RDP), defense in depth (firewall plus endpoint protection plus access control, not just one layer), and not trusting the network by default (VPN instead of open RDP, authenticated SMTP instead of open relay).

## Full write-up

[`report/Stage2_Security_Report.pdf`](report/Stage2_Security_Report.pdf) has the complete report: what I did, why I did it, how I tested each control actually worked, and an honest look at what I'd still fix (there's a gap on Sales password length I flag in there instead of pretending everything's perfect).

Screenshots of the actual configuration and test results are in [`screenshots/`](screenshots/).

## Stack

Windows Server, Active Directory, DNS, DHCP, Group Policy, Windows Defender Firewall, RRAS (VPN), IIS, Microsoft Defender Antivirus, VMware.
