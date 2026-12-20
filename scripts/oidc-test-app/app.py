
import os

from flask import Flask, redirect, session, url_for
from authlib.integrations.flask_client import OAuth
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY")

if not app.secret_key:
    raise RuntimeError("FLASK_SECRET_KEY is missing from your .env file.")

issuer = os.getenv("OKTA_ISSUER")
client_id = os.getenv("OKTA_CLIENT_ID")
client_secret = os.getenv("OKTA_CLIENT_SECRET")

if not all([issuer, client_id, client_secret]):
    raise RuntimeError("Check OKTA_ISSUER, OKTA_CLIENT_ID and OKTA_CLIENT_SECRET in .env.")

oauth = OAuth(app)

oauth.register(
    name="okta",
    client_id=client_id,
    client_secret=client_secret,
    server_metadata_url=f"{issuer}/.well-known/openid-configuration",
    client_kwargs={
        "scope": "openid profile email"
    }
)


@app.route("/")
def home():
    user = session.get("user")

    if user:
        return f"""
        <h1>Kestrel Logistics - OIDC Test</h1>
        <h2>Login successful</h2>
        <p><b>Name:</b> {user.get('name', 'Not provided')}</p>
        <p><b>Email:</b> {user.get('email', 'Not provided')}</p>
        <p><b>Subject ID:</b> {user.get('sub', 'Not provided')}</p>
        <a href="/logout">Sign out</a>
        """

    return """
    <h1>Kestrel Logistics - OIDC Test</h1>
    <p>Test application for Okta OpenID Connect authentication.</p>
    <a href="/login">Sign in with Okta</a>
    """


@app.route("/login")
def login():
    redirect_uri = "http://localhost:5000/callback"
    print("FLASK REDIRECT URI:", redirect_uri)
    return oauth.okta.authorize_redirect(redirect_uri)


@app.route("/callback")
def callback():
    token = oauth.okta.authorize_access_token()
    user = token.get("userinfo")

    if not user:
        return "Login completed, but no user information was returned.", 400

    session["user"] = dict(user)
    return redirect(url_for("home"))


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("home"))


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
