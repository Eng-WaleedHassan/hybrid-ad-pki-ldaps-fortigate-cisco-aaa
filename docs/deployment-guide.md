# Deployment Order
1. Stand up Two-Tier AD CS using `CAPolicy-RootCA.inf` (Offline Root) and `CAPolicy-IssuingCA.inf` (Enterprise Sub-CA), then verify LDAPS on all DCs using `Test-LDAPSAndCertHealth.ps1`.
2. Import the Issuing CA cert onto FortiGate and apply `ldaps-admin-rbac.conf`.
3. Configure NPS Network Policy returning `Service-Type = Administrative` and `Cisco-AV-Pair = shell:priv-lvl=15` for `GRP-NetSec-SuperAdmins`, then apply `ios-xe-aaa-radius-nps.cfg`.
