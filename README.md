# Lab 6: Automated IAM Security Audit, Log Triage & JML Governance (PowerShell)

## Executive Summary
This project demonstrates an automated **Identity & Access Management (IAM) Security Audit and Incident Triage pipeline** built in **Windows PowerShell**. Rather than relying on manual portal clicks, the script correlates HR Joiner-Mover-Leaver (JML) feeds, Role-Based Access Control (RBAC) assignments, and Entra ID-style sign-in logs to detect orphaned privileged accounts, standing admin rights, and legacy authentication MFA bypass attacks.

---

## Architecture & Audit Workflow
The audit script ingests three structured enterprise datasets and runs automated compliance and threat-hunting filters:

1. **HR Lifecycle Feed (`hr_jml_feed.csv`):** Identifies terminated employees (`Leaver`) requiring immediate account suspension and group revocation.
2. **RBAC & Directory Role Inventory (`rbac_assignments.csv`):** Audits standing (`Permanent`) administrative privileges vs. Just-In-Time (`Eligible`) Privileged Identity Management (PIM) assignments, and flags stale accounts inactive for `> 90 days`.
3. **Authentication Sign-In Logs (`signin_logs.csv`):** Hunts for `High`-risk sessions, impossible travel anomalies, and legacy authentication protocols (`POP3`, `SMTP`) used to bypass Multi-Factor Authentication (MFA).

---

## Key Security Findings & Incident Correlation

| Finding ID | Identity | Detection Vector | Risk & Impact | SC-300 Remediation Control |
| :--- | :--- | :--- | :--- | :--- |
| **IAM-001** | `b.reyes@jpmclab.com` (Former Contractor) | Correlated across all 3 feeds: Marked `Leaver` in HR, inactive `114 days`, held `Permanent Global Administrator`, and authenticated via `SMTP` from Amsterdam NL. | **Critical:** Orphaned standing Global Admin account actively abused from an anomalous foreign IP. | Immediately disable account (`AccountEnabled = False`), revoke refresh tokens, remove directory roles, and enforce automated JML offboarding workflows. |
| **IAM-002** | `k.villanueva@jpmclab.com` (Accounts Payable Clerk) | Held improper `Permanent Global Administrator` role; targeted by `POP3` brute-force from Bucharest RO followed by a Taguig PH browser login 3 minutes later. | **High:** Severe violation of Least Privilege + legacy protocol MFA bypass + impossible travel. | Strip standing Global Admin role, enforce Conditional Access policy blocking legacy authentication (`POP3`/`IMAP`/`SMTP`) via Conditional Access, and trigger mandatory password + MFA reset. |
| **IAM-003** | `l.garcia@jpmclab.com` (Account Specialist) | Assigned `Permanent` `User Administrator` role instead of JIT access. | **Medium:** Standing privilege increases attack surface if credentials are phished. | Convert assignment to `Eligible` via **Microsoft Entra Privileged Identity Management (PIM)** requiring MFA and business justification. |

---

## How to Run the Audit Locally

### Prerequisites
* Windows 10 / Windows 11 with built-in **Windows PowerShell 5.1+** or **PowerShell 7+** (no external modules or cloud licenses required).

### Execution Steps
1. Clone this repository and navigate into the lab directory:
   ```powershell
   git clone https://github.com
   cd iam-powershell-log-triage-governance-lab/IAM-Challenge-Lab
   ```
2. Run the automated audit script:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
   .\iam_security_audit.ps1
   ```

---

## Core PowerShell Techniques Demonstrated
* **Object-Oriented Pipeline (`|`):** Chaining `Import-Csv`, `Where-Object`, `Format-Table`, and `Export-Csv` for structured log parsing.
* **Type Casting & Filtering:** Using `[int]` casting with `-gt` comparison operators for threshold-based stale account detection (`> 90 days`).
* **Incident Correlation:** Cross-referencing HR lifecycle status, directory role assignments, and authentication telemetry to prioritize critical remediation.

---

## Skills & Frameworks Mapped
* **Microsoft SC-300:** Identity Governance, Privileged Identity Management (PIM), Access Reviews, Conditional Access (Blocking Legacy Auth), Sign-In Log Analysis.
* **Security Frameworks:** Zero Trust Architecture, Principle of Least Privilege (PoLP), Joiner-Mover-Leaver (JML) Lifecycle Governance, SOX / ISO 27001 Access Auditing.
