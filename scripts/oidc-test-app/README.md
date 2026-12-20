# Kestrel Logistics OIDC Test App

A Flask web application used to test OpenID Connect authentication with Okta.

## Features
- Redirects users to Okta for authentication.
- Handles the OIDC callback.
- Retrieves user information from the ID token.
- Displays the authenticated user's name, email and subject ID.
- Supports local sign-out.

## Run locally
1. Install dependencies: `pip install -r requirements.txt`
2. Configure the environment variables in `.env`.
3. Run: `py app.py`
4. Open `http://localhost:5000`.
