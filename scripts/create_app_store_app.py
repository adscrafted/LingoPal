#!/usr/bin/env python3
"""
Create an app in App Store Connect using the App Store Connect API.
Uses only standard library + PyJWT.
"""

import jwt
import time
import json
import urllib.request
import ssl
from pathlib import Path

# App Store Connect API credentials
KEY_ID = "JCRNZUGXZ3"
ISSUER_ID = "5210488e-2060-4ef4-9cf7-d0b7975a92e0"
KEY_FILE = Path.home() / ".appstoreconnect" / "AuthKey_JCRNZUGXZ3.p8"

# App details
BUNDLE_ID = "com.lingopal.app"
APP_NAME = "LingoPal"
SKU = "LINGOPAL2024"
PRIMARY_LOCALE = "en-US"

def generate_jwt_token():
    """Generate a JWT token for App Store Connect API."""
    with open(KEY_FILE, 'r') as f:
        private_key = f.read()

    # Token expires in 20 minutes
    expiration_time = int(time.time()) + 20 * 60

    headers = {
        "alg": "ES256",
        "kid": KEY_ID,
        "typ": "JWT"
    }

    payload = {
        "iss": ISSUER_ID,
        "iat": int(time.time()),
        "exp": expiration_time,
        "aud": "appstoreconnect-v1"
    }

    token = jwt.encode(payload, private_key, algorithm="ES256", headers=headers)
    return token

def make_request(url, method="GET", data=None, token=None):
    """Make an HTTP request to the App Store Connect API."""
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }

    if data:
        data = json.dumps(data).encode('utf-8')

    req = urllib.request.Request(url, data=data, headers=headers, method=method)

    # Create SSL context
    ctx = ssl.create_default_context()

    try:
        with urllib.request.urlopen(req, context=ctx) as response:
            return {
                "status": response.status,
                "data": json.loads(response.read().decode('utf-8'))
            }
    except urllib.error.HTTPError as e:
        return {
            "status": e.code,
            "data": json.loads(e.read().decode('utf-8')) if e.read else None
        }

def create_bundle_id(token):
    """Register the bundle ID in App Store Connect."""
    url = "https://api.appstoreconnect.apple.com/v1/bundleIds"

    data = {
        "data": {
            "type": "bundleIds",
            "attributes": {
                "identifier": BUNDLE_ID,
                "name": APP_NAME,
                "platform": "IOS"
            }
        }
    }

    response = make_request(url, method="POST", data=data, token=token)

    if response["status"] == 201:
        print(f"✅ Bundle ID '{BUNDLE_ID}' created successfully!")
        return response["data"]["data"]["id"]
    elif response["status"] == 409:
        print(f"⚠️  Bundle ID '{BUNDLE_ID}' already exists. Fetching existing...")
        return get_bundle_id(token)
    else:
        print(f"❌ Failed to create bundle ID: {response['status']}")
        print(json.dumps(response["data"], indent=2) if response["data"] else "No response data")
        return None

def get_bundle_id(token):
    """Get an existing bundle ID."""
    url = f"https://api.appstoreconnect.apple.com/v1/bundleIds?filter[identifier]={BUNDLE_ID}"

    response = make_request(url, token=token)

    if response["status"] == 200 and response["data"]["data"]:
        return response["data"]["data"][0]["id"]
    return None

def create_app(token, bundle_id_resource_id):
    """Create the app in App Store Connect."""
    url = "https://api.appstoreconnect.apple.com/v1/apps"

    data = {
        "data": {
            "type": "apps",
            "attributes": {
                "name": APP_NAME,
                "primaryLocale": PRIMARY_LOCALE,
                "sku": SKU,
                "bundleId": BUNDLE_ID
            },
            "relationships": {
                "bundleId": {
                    "data": {
                        "type": "bundleIds",
                        "id": bundle_id_resource_id
                    }
                }
            }
        }
    }

    response = make_request(url, method="POST", data=data, token=token)

    if response["status"] == 201:
        app_data = response["data"]["data"]
        print(f"✅ App '{APP_NAME}' created successfully!")
        print(f"   App ID: {app_data['id']}")
        return app_data["id"]
    elif response["status"] == 409:
        print(f"⚠️  App '{APP_NAME}' already exists.")
        return get_app(token)
    else:
        print(f"❌ Failed to create app: {response['status']}")
        print(json.dumps(response["data"], indent=2) if response["data"] else "No response data")
        return None

def get_app(token):
    """Get an existing app."""
    url = f"https://api.appstoreconnect.apple.com/v1/apps?filter[bundleId]={BUNDLE_ID}"

    response = make_request(url, token=token)

    if response["status"] == 200 and response["data"]["data"]:
        return response["data"]["data"][0]["id"]
    return None

def main():
    print("🚀 Creating LingoPal in App Store Connect...\n")

    # Generate JWT token
    print("🔑 Generating authentication token...")
    try:
        token = generate_jwt_token()
        print("   Token generated successfully!\n")
    except Exception as e:
        print(f"❌ Failed to generate token: {e}")
        print("   Make sure PyJWT is installed: pip3 install PyJWT")
        return

    # Create bundle ID
    print("📱 Creating bundle ID...")
    bundle_id_resource_id = create_bundle_id(token)

    if not bundle_id_resource_id:
        print("❌ Failed to create or find bundle ID. Exiting.")
        return

    print(f"   Bundle ID resource: {bundle_id_resource_id}\n")

    # Create app
    print("📲 Creating app...")
    app_id = create_app(token, bundle_id_resource_id)

    if app_id:
        print(f"\n✅ App setup complete!")
        print(f"   Bundle ID: {BUNDLE_ID}")
        print(f"   App ID: {app_id}")
        print(f"   SKU: {SKU}")

        print(f"\n📦 In-App Purchase configuration:")
        print("   Auto-renewable subscriptions must be configured in App Store Connect UI")
        print("   Product IDs to configure:")
        print(f"   - com.lingopal.weekly (LingoPal Weekly) - $6.99/week")
        print(f"   - com.lingopal.monthly (LingoPal Monthly) - $12.99/month")
        print(f"   - com.lingopal.annual (LingoPal Annual) - $79.99/year")

        print(f"\n📝 Next steps:")
        print(f"   1. Go to App Store Connect: https://appstoreconnect.apple.com")
        print(f"   2. Configure auto-renewable subscriptions")
        print(f"   3. Add app screenshots")
        print(f"   4. Fill in app metadata")
        print(f"   5. Submit for review")
    else:
        print("❌ Failed to create app.")

if __name__ == "__main__":
    main()
