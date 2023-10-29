# Enterprise PKI & Centralized AAA: Windows AD CS + LDAPS + FortiGate + Cisco IOS-XE

Centralized administrative authentication and internal certificate trust linking **Windows Server Two-Tier AD CS PKI (Offline Root CA + Enterprise Issuing CA)**, **AD DS LDAPS (TCP 636)**, **Microsoft NPS RADIUS**, **Fortinet FortiGate LDAPS Admin RBAC**, and **Cisco IOS-XE AAA RADIUS Authentication & Accounting**.

Shared local `admin` passwords on switches and firewalls fail every security audit and create massive risk when an engineer leaves the company. This project eliminates shared credentials by tying every FortiGate and Cisco CLI/GUI login directly to Active Directory groups, secured by internal PKI certificates, while keeping a documented local Break-Glass fallback.

## Reference Architecture

![PKI & Centralized AAA Architecture](docs/images/architecture.png)

## Implementation Workflow

![PKI & AAA Rollout](docs/images/deployment-flow.png)

## Repository Structure

```text
hybrid-ad-pki-ldaps-fortigate-cisco-aaa/
├── microsoft-adcs-nps/
│   ├── CAPolicy-RootCA.inf                 # 4096-bit SHA256 Offline Root CA build policy
│   ├── CAPolicy-IssuingCA.inf              # Enterprise Issuing Sub-CA build policy
│   ├── Test-LDAPSAndCertHealth.ps1         # Validates TCP 636 TLS handshake & Issuing CA expiry
│   └── Audit-ADCSExpiringCerts.ps1         # Alerts 45 days before LDAPS/Firewall/NPS certs expire
├── fortinet-fortigate/
│   └── ldaps-admin-rbac.conf               # FortiGate LDAPS (TCP 636) bind + AD Group -> super_admin/read_only
├── cisco-networking/
│   └── ios-xe-aaa-radius-nps.cfg           # Cisco IOS-XE AAA RADIUS to NPS + Local Break-Glass fallback
└── docs/
    ├── deployment-guide.md
    └── verification-and-troubleshooting.md
```


## Operational Notes from Production

- Keep the Offline Root CA powered down after publishing the CRL to an HTTP CDP accessible by network appliances; FortiGate LDAPS binds fail silently if the Issuing CA SAN lacks the exact DC FQDN.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

End-to-end multi-vendor enterprise blueprint integrating Microsoft (Azure / Entra ID / AD CS / Intune / M365) with Fortinet FortiGate HA perimeter/SD-WAN and Cisco Catalyst/Edge switching & routing—reflecting real KSA & Egypt corporate infrastructure.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Microsoft Stack** | Azure Subscription (UAE North/West Europe), Entra ID P1/P2, Windows Server 2022 AD/NPS/PKI |
| **Fortinet Stack** | FortiGate HA pair (FortiOS 7.2/7.4) with SD-WAN, IPsec, SAML/LDAPS/FSSO |
| **Cisco Stack** | Cisco Catalyst 9500/9300 (IOS-XE 17.9+) for Core OSPF/HSRP, 802.1X NAC, QoS, L2 Security |
| **Ports** | TCP 443 (Azure/SAML), UDP 500/4500 (IPsec), TCP 179 (BGP), TCP 636 (LDAPS), UDP 1812/1813 (RADIUS) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/hybrid-ad-pki-ldaps-fortigate-cisco-aaa.git
   cd hybrid-ad-pki-ldaps-fortigate-cisco-aaa
   ```
2. **Stage & Apply Network/Firewall Configurations:**
   Take a full configuration backup first, update site IPs/ASNs/PSKs in `cisco-networking/ios-xe-aaa-radius-nps.cfg`, `fortinet-fortigate/ldaps-admin-rbac.conf`, and apply during the Friday 02:00–05:00 maintenance window.
3. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\microsoft-adcs-nps\Audit-ADCSExpiringCerts.ps1
   .\microsoft-adcs-nps\Test-LDAPSAndCertHealth.ps1
   ```

## Post-Deployment Verification Commands

```bash
Azure/Windows: Verify Bicep what-if/deployment, AD/Entra sync, and PowerShell audit scripts
FortiGate: get router info bgp summary && diagnose vpn ike gateway list && diagnose sys sdwan health-check
Cisco: show ip ospf neighbor && show authentication sessions && show policy-map interface
```

## KSA & Egypt Multi-Site Topology & IP Plan

![hybrid-ad-pki-ldaps-fortigate-cisco-aaa Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
