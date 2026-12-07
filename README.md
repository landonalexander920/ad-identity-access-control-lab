# Active Directory Identity and Access Control Lab

I built a Windows domain for a fictional pharmacy, controlled who can access what by job role, then audited my own controls to prove they actually work.

**Landon Alexander** | Cybersecurity student, Frostburg State University | Cybersecurity Intern (GRC and vendor risk), Pittsburgh Water and Sewer Authority

---

## IAM skills this project shows

| IAM skill | What I did | Proof |
|---|---|---|
| **Role-based access control** | Grouped users by job function (Sales Staff, Managers Staff, IT) and tied every permission to the group, never to individual users | [Stage 1](stage-1-build/) |
| **Tiered authentication policy** | Fine-grained password policies by privilege level: admins lock out after 2 bad attempts, managers after 4, Sales stays on the domain default | [Stage 2](stage-2-hardening/) |
| **Least privilege** | Only Managers get local admin rights, granted through a Restricted Groups GPO. Sales stay standard users and can't install software | [Stage 2](stage-2-hardening/) |
| **Privileged access** | RDP off on the workstations and kept only on the domain controller for admins, backed by the 2-attempt admin lockout | [Stage 2](stage-2-hardening/) |
| **Access verification** | Didn't stop at "the policy exists." Checked the *resultant* policy on a real Manager account to prove it was actually applied | [Stage 3](stage-3-validation/) |
| **Control auditing** | Collected evidence with a read-only script, had AI review it, verified its findings myself, then fixed and retested a real weakness | [Stage 3](stage-3-validation/) |
| **Audit logging** | Logged successful and failed logons and account lockouts so access events can be traced | [Stage 2](stage-2-hardening/) |

## The 30 second version

- **Built** a `pharmacy.local` domain: 1 Windows Server 2022 domain controller and 2 Windows 11 clients on an isolated network.
- **Secured** it with role-based policies, least privilege, HTTPS, firewall rules, a VPN and SMTP hardening.
- **Audited** 9 controls with ChatGPT's help: verified 5, partially verified 3, and flagged 1 as needing more evidence. I proved 2 of its findings with real tests, fixed one weakness (unencrypted HTTP), and documented where the AI was wrong because it was missing context.

## Project stages

| Stage | Focus | Folder |
|---|---|---|
| 1. Build | Domain, DNS, DHCP, OUs, role-based security groups, users, IIS/FTP/SMTP | [`stage-1-build`](stage-1-build/) |
| 2. Harden | Password and lockout policies, least privilege, RDP restriction, firewall, VPN, HTTPS, banner, Defender, audit policy | [`stage-2-hardening`](stage-2-hardening/) |
| 3. Validate | Read-only evidence collection, AI-assisted review, independent verification, fix and retest | [`stage-3-validation`](stage-3-validation/) |

Each folder has a README, screenshots of the real lab, and the full report as a PDF.

## Scope

This was my semester project for SCIA 335 (Network Security). It's an on-premises Active Directory lab, so it covers identity and access in a Windows domain. Cloud identity (Entra ID, MFA, Conditional Access) is the next thing I'm building.

**Tools:** Windows Server 2022, Active Directory, Group Policy, fine-grained password policies, PowerShell, IIS, Windows Defender Firewall, RRAS VPN, VMware Workstation
