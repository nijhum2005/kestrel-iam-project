1. Objective

Implement and test Single Sign-On using OpenID Connect (OIDC) and SAML 2.0. Configure multi-factor authentication (MFA) for the Kestrel Logistics pilot users.

2. Environment

Identity Provider: Okta

OIDC application: Kestrel Federation Test

SAML application: Kestrel HR Portal

OIDC test application: Python Flask

SAML Service Provider: IAMShowcase

IT group: DEPT-IT

Finance group: DEPT-Finance

3. OIDC Implementation

Configured Kestrel Federation Test in Okta.

Created a local Flask application using Authlib to test OIDC authentication.

Implemented the Authorization Code flow and successfully authenticated Uma Silva. The application received and displayed the user's name, email and subject identifier.

Evidence: EV-025.

4. SAML Implementation

Configured Kestrel HR Portal as a SAML 2.0 application in Okta.

Configured the IAMShowcase Service Provider endpoints and the email attribute statement.

Tested SAML authentication using a Finance pilot account.

Evidence: EV-024.

5. Application Assignments

Configured application assignments using department groups:

Kestrel Federation Test → DEPT-IT

Kestrel HR Portal → DEPT-Finance

Evidence: EV-026 and EV-028.

6. MFA Configuration

Configured the Finance authentication policy in Okta.

The policy requires two factors and phishing-resistant authentication. Re-authentication frequency was configured according to the policy settings.

Tested authentication using a Finance pilot account and reviewed the resulting Okta authentication events.

Evidence: EV-027 and EV-029 (if included).

7. Troubleshooting

OIDC authentication

Initially encountered access-denied and policy-evaluation errors. Reviewed the application access policy and configured an access policy for the Kestrel OIDC test application.

The Flask application subsequently completed OIDC authentication successfully.

SAML authentication

Opening the ACS endpoint directly returned a message stating that no SAML response was found. This endpoint receives SAML responses and is not the SP-initiated login URL.

IAMShowcase requires Okta IdP metadata to generate its unique SP-initiated login URL.

8. Outcome

Successfully demonstrated OIDC authentication through the Flask test application and configured the SAML integration with IAMShowcase. Configured department-based application assignments and Finance MFA controls.

9. Limitations

The Flask OIDC application runs locally and is not production-hosted.

The Okta Integrator Free Plan has a 10-active-user limit.

The SAML integration uses an external test Service Provider rather than a production business application.
