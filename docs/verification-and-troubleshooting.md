# Safety & Troubleshooting
- **Always keep an active console or second SSH session open** when applying `aaa authentication login VTY-AAA` on Cisco until you successfully test a new SSH login with your AD account.
- **FortiGate LDAPS Test**: Run `diagnose test authserver ldap AD-LDAPS-DC01 <username> <password>` before removing local admin accounts.
