# Stage 3: Validate and Improve Security (AI Collaborator)

The goal was to prove my Stage 2 controls actually work, using AI as a second set of eyes but making every final decision myself.

Full write up: [`report/SCIA335_Stage3_Report_Landon_Alexander.pdf`](report/SCIA335_Stage3_Report_Landon_Alexander.pdf)

## How it worked

```
Collect evidence  ->  AI reviews it  ->  I verify  ->  Fix  ->  Retest
(PowerShell)          (ChatGPT)          (real tests)
```

1. **Snapshot** all 3 VMs before touching anything.
2. **Collect.** One read only script ([`scripts/Stage3-Collect.ps1`](scripts/Stage3-Collect.ps1)) pulls 13 checks into a single text file. It changes nothing. I ran it on DC01 and the Manager client.
3. **Sanitize and send.** I swapped out the domain name, IPs and usernames before giving the evidence to ChatGPT.
4. **Verify.** I tested 2 of its findings myself instead of just trusting them.
5. **Fix and retest** one real weakness.

## Results

| Control | AI said | I found | Final |
|---|---|---|---|
| HTTPS on IIS | Partially Verified | HTTP on port 80 still loaded unencrypted | **Fixed**, then Verified |
| Firewall | Not Verified | On for every profile, but has leftover allow rules | Partially Verified |
| RDP restriction | Not Verified | Off on clients. Left on for DC01 on purpose for admin access | Partially Verified |
| TLS versions | Insufficient Evidence | Agree, the registry is empty so OS defaults apply | Insufficient Evidence |
| Password and lockout | Partially Verified | Resultant policy on a real Manager shows a threshold of 4 | Verified |
| Role based admin rights | Verified | Managers Staff in local Admins, no Sales | Verified |
| Logon banner | Verified | Agree | Verified |
| Defender | Not Verified (Critical) | Running. Old signatures are because the lab has no internet on purpose | Partially Verified |
| Audit policy | Verified | Agree | Verified |

## The fix

The AI flagged that HTTP was still open next to HTTPS. I confirmed it in a browser, then removed only the unencrypted binding:

```powershell
Remove-WebBinding -Name "Default Web Site" -Protocol http -Port 80
```

On the retest, HTTP timed out and HTTPS still worked. Screenshots `10` through `14` in [`evidence/`](evidence/) show before, fix and after.

## Where the AI was wrong

- It rated the 2020 Defender signatures **Critical**. It didn't know the lab is cut off from the internet by design, so the signatures can't update.
- It called Sales having no lockout threshold a weakness. That was an actual business requirement.
- It counted the firewall's `NotConfigured` inbound action against it. `NotConfigured` just falls back to the Windows default, which is Block.

AI is good at spotting patterns in raw output. It doesn't have the context to know why something was set up that way. That part is still on the human.

## Folder guide

| Folder | What's inside |
|---|---|
| `scripts/` | The read only evidence collector |
| `evidence/` | Script output and the verification, fix and retest screenshots |
| `ai-review/` | ChatGPT's full assessment (screenshots) |
| `report/` | The final report (PDF and Word) |
