# Limitations of the free tier and compensating controls

| What a paid tenant would use | What I used instead |
|---|---|
| Dynamic groups (Entra ID P1) | A script reads the HR file and sets group membership |
| Conditional Access (P1) | Security Defaults for MFA, plus Okta sign-on policies for the pilot |
| Access reviews (Governance) | Scripted exports of users, groups and roles compared to the Role Baseline |
| Group-based app assignment (P1) | Security groups hold intended access, and a few users are assigned directly to the CRM app to prove the control |
| Excluding emergency accounts from MFA | Not possible with Security Defaults, so the emergency accounts are documented and monitored |
| Guest (external) contractor accounts | Guest invitations were refused in this tenant, so contractors are internal accounts identified by department, job title and employee ID |
| Long sign-in and audit log history | Exports taken regularly, because free retention is short |
