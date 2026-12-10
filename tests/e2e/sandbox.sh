#!/bin/bash
# End-to-end checks for authchain against the local sandbox (run `vendor/bin/sandbox up` first).
set -euo pipefail

base="${SANDBOX_URL:-http://localhost:${SANDBOX_PORT:-8080}}/simplesaml"
fail() { echo "e2e: $1" >&2; exit 1; }

saml_login() {
    local user=$1 pass=$2 jar form page saml_resp acs
    jar=$(mktemp)
    trap 'rm -f "$jar"' RETURN

    form=$(curl -fsS -b "$jar" -c "$jar" -L -o /dev/null -w '%{url_effective}' \
        "$base/module.php/saml/sp/login/default-sp?ReturnTo=$base/module.php/core/welcome")

    page=$(curl -fsS -b "$jar" -c "$jar" -L "$form" \
        --data-urlencode "username=$user" \
        --data-urlencode "password=$pass")

    # If login succeeded, the IdP returns a POST binding form with SAMLResponse to the SP ACS.
    saml_resp=$(sed -n 's/.*name="SAMLResponse" value="\([^"]*\)".*/\1/p' <<< "$page" | head -1)
    acs=$(sed -n 's/.*action="\([^"]*\)".*/\1/p' <<< "$page" | head -1)

    if [[ -n "$saml_resp" && -n "$acs" ]]; then
        # Decode HTML entities (&amp;) in ACS URL if any, and decode SAMLResponse XML for inspection.
        acs="${acs//&amp;/&}"
        curl -fsS -b "$jar" -c "$jar" -L "$acs" --data-urlencode "SAMLResponse=$saml_resp" >/dev/null
        base64 -d <<< "$saml_resp"
        return 0
    fi

    echo "$page"
    return 1
}

echo "==> E2E 1/3: login via second source in chain (alice -> first-source)"
xml_alice=$(saml_login "alice" "alicepass") || fail "alice login failed"
grep -q '<saml:AttributeValue[^>]*>alice</saml:AttributeValue>' <<< "$xml_alice" || fail "alice uid missing in SAMLResponse"
grep -q '<saml:AttributeValue[^>]*>first-source</saml:AttributeValue>' <<< "$xml_alice" || fail "first-source marker missing in SAMLResponse"

echo "==> E2E 2/3: login via third source in chain (bob -> second-source)"
xml_bob=$(saml_login "bob" "bobpass") || fail "bob login failed"
grep -q '<saml:AttributeValue[^>]*>bob</saml:AttributeValue>' <<< "$xml_bob" || fail "bob uid missing in SAMLResponse"
grep -q '<saml:AttributeValue[^>]*>second-source</saml:AttributeValue>' <<< "$xml_bob" || fail "second-source marker missing in SAMLResponse"

echo "==> E2E 3/3: invalid password is rejected across all chained sources"
if saml_login "bob" "wrongpass" >/dev/null 2>&1; then
    fail "invalid password unexpectedly succeeded"
fi

echo "==> All authchain E2E sandbox tests passed."
