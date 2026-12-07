# Stage 1: Build the Windows Domain

Before I could secure anything, I had to build the network. This stage is a small pharmacy company domain built from scratch in VMware.

Full write-up: [`report/SCIA335_Stage1_Report_Landon_Alexander.pdf`](report/SCIA335_Stage1_Report_Landon_Alexander.pdf) (Word version in the same folder)

## The setup

| Machine | OS | Role | IP |
|---|---|---|---|
| DC01 | Windows Server 2022 | Domain controller: AD DS, DNS, DHCP, IIS, FTP, SMTP | 192.168.54.1 |
| CLIENT1-SALES | Windows 11 Pro | Sales workstation | 192.168.54.2 |
| CLIENT2-MGR | Windows 11 Pro | Manager workstation | 192.168.54.3 |

All three sit on a private VMware LAN segment (Lab-54) with no internet and no outside access.

## What I built

- **Domain:** a new forest called `pharmacy.local`, with DNS installed alongside AD.
- **DHCP:** a scope that hands out .100 to .200 so it never collides with my static IPs, authorized in AD.
- **OUs and groups by role:** a Pharmacy OU with Sales, Managers and IT under it. Users sit in Global security groups (Sales Staff, Managers Staff), and the IT admin is in Domain Admins. Every user has to change their password at first logon.
- **Services:** an IIS site, an FTP site limited to the Sales and Managers groups, and SMTP with relay limited to my subnet so it isn't an open relay.
- **Role based logins:** I joined both clients and checked with `whoami /groups` that each user lands in the right group.

## Problems I hit and fixed

- **FTP blocked:** ping worked but port 21 failed. `netstat` showed FTP was listening, so the firewall was the problem. I allowed port 21 for my lab subnet only, not everyone.
- **DHCP not authorized:** I set it up before promoting the DC, so I had to authorize it afterward.
- **VMware Easy Install license error** and a **wrong time zone** on DC01.

## Why it matters for Stage 2

I made the groups by role on purpose. Stage 2 hangs everything off them: different lockout policies, local admin rights for Managers only, and FTP access by group. Stage 1 also left gaps I flagged for later, like FTP sending passwords in plain text and a leftover local account on the clients.
