# Decision Log

## DEC-001: Entra ID is the authoritative directory
All 100 employees live in Entra ID Free. Okta only holds a pilot group, so one platform is the source of truth for identity.

## DEC-002: Okta is a 10-user pilot
The Okta Integrator Free plan allows 10 active users. IT and Finance are the pilot, which is also a realistic phased rollout.

## DEC-003: Business systems are represented by Entra groups and two test apps
Kestrel CRM uses an OIDC test app and Kestrel Payroll uses a SAML test app. HR Records is controlled by group membership. This keeps the project free while still giving the access review real data to compare.

## DEC-004: Use the free Default Directory as the company tenant
Microsoft only allows paid customers to create a new Workforce tenant, and a new personal Microsoft account has no directory of its own. So I renamed my existing free directory to Kestrel Logistics. Its domain contains part of my personal email, so I hide the domain in public screenshots and replace it with a placeholder in any exported user list before publishing.

## DEC-005: Business systems are represented by Entra security groups
Group-based assignment to apps needs a paid licence, so CRM, Payroll and HR Records access is held in groups named SYS-<system>-<level>. These groups record who should have access and are checked in the access review.

## DEC-006: Passwords and real domain stay off GitHub
Each user gets a random temporary password stored only on my computer. Public files use the placeholder domain kestrel-lab.onmicrosoft.com.

## DEC-007: Two emergency admin accounts
Two emergency Global Administrator accounts exist in case my normal admin account gets locked out. Their passwords are stored only on my computer in a private folder that is never uploaded. With Security Defaults switched on, these accounts cannot be excluded from MFA, which a paid Conditional Access policy would allow. I record this as a limitation.

## DEC-008: Contractors are internal accounts, not guest accounts
Guest invitations failed in this free tenant, both from my script (403, guest invitations not allowed) and from the portal (insufficient privileges), even though the invite setting allowed members and admins to invite. Rather than spend more time on it, I created the six contractors as internal accounts with the Contractors department, employee IDs and contract end dates. This is recorded as a limitation, and real guest accounts could be added later.z


## DEC-009: Direct application assignment instead of group assignment
Group-based assignment to enterprise applications requires Microsoft Entra ID P1 or P2, which is unavailable under my current free plan. Entra displayed a licensing warning when I attempted to assign the SYS-CRM-User group to Kestrel CRM. Instead, I assigned three individual users directly: the project administrator, one Sales Rep and one Sales Manager. The SYS-CRM security groups still record intended access for the wider workforce and will be used during the scripted access review. If the project moves to a paid Entra plan, group-based application assignment could replace individual assignments.

## DEC-010: Entra ID is the external Identity Provider for Okta
Kestrel Logistics uses Microsoft Entra ID as the external OpenID Connect (OIDC) Identity Provider for Okta. Entra ID handles primary authentication, while Okta acts as the downstream identity platform. The integration uses an Entra app registration, OIDC endpoints, client credentials and an Okta Identity Provider routing rule. This demonstrates federated authentication between two identity platforms without requiring a paid integration service. The implementation is a pilot and does not represent automated user provisioning or full identity lifecycle synchronisation.

## DEC-011: Separate administrator identities are maintained across platforms
The project administrator uses a personal Microsoft account (nijhum1167554@gmail.com) for the Kestrel Entra ID environment and a La Trobe student account (22221701@students.latrobe.edu.au) for the Okta organisation. These accounts are maintained separately because the two platforms were initially registered using different email addresses. The Entra ID email claim is used as the Okta Identity Provider username through idpuser.email. Account matching and automatic linking must be validated before treating the two identities as one person. This distinction is documented to avoid confusing separate administrator accounts with the fictional Kestrel Logistics workforce identities.

## DEC-012: Use a local Flask application to test OIDC

A local Python Flask application was developed using Authlib to test OpenID Connect authentication with the Kestrel Federation Test application in Okta. The Authorization Code flow was selected for the test. This provides a working browser-based test without requiring a separately hosted application or paid hosting. The application successfully authenticated a pilot user and retrieved the user's name, email and subject identifier. The Flask application is a test client, not a production business application.

## DEC-013: Use IAMShowcase as the SAML test Service Provider

IAMShowcase was selected as the external Service Provider for testing SAML 2.0 with the Kestrel HR Portal Okta application. This allows the project to demonstrate SAML authentication without building a separate production HR application. Okta IdP metadata is required by IAMShowcase to generate its unique SP-initiated SSO URL.

## DEC-014: Assign Okta test applications by department group

The Kestrel Federation Test OIDC application is assigned to DEPT-IT, while the Kestrel HR Portal SAML application is assigned to DEPT-Finance. Department-based group assignments were selected to demonstrate role-based application access rather than assigning each pilot user individually.

## DEC-015: Apply stronger MFA requirements to Finance

A dedicated Kestrel Finance MFA authentication policy was configured for the Finance application. The policy requires two authentication factors and phishing-resistant authentication. Re-authentication frequency is configured in the policy. This decision demonstrates stronger authentication requirements for access to Finance resources.
