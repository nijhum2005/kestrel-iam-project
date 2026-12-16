# Decision Log

## DEC-001: Entra ID is the authoritative directory
All 100 employees live in Entra ID Free. Okta only holds a pilot group, so one platform is the source of truth for identity.

## DEC-002: Okta is a 10-user pilot
The Okta Integrator Free plan allows 10 active users. IT and Finance are the pilot, which is also a realistic phased rollout.

## DEC-003: Business systems are represented by Entra groups and two test apps
Kestrel CRM uses an OIDC test app and Kestrel Payroll uses a SAML test app. HR Records is controlled by group membership. This keeps the project free while still giving the access review real data to compare.

## DEC-004: Use the free Default Directory as the company tenant
Microsoft only allows paid customers to create a new Workforce tenant, and a new personal Microsoft account has no directory of its own. So I renamed my existing free directory to Kestrel Logistics. Its domain contains part of my personal email, so I hide the domain in public screenshots and replace it with a placeholder in any exported user list before publishing.
