#!/bin/bash
# Erstellt EINMALIG ein eigenes Signatur-Zertifikat für TenClip und hilft beim Hinterlegen als GitHub-Secret.
# Damit signiert der automatische Build jede Version gleich, und die macOS-Freigabe
# „Bedienungshilfen“ bleibt nach Updates erhalten.
#
# Aufruf im Terminal (im Repo-Ordner):  ./scripts/create-signing-cert.sh
# Vorher TenClip beenden, damit die Werte nicht im TenClip-Verlauf landen.
set -euo pipefail

if pgrep -x TenClip > /dev/null; then
    echo "Bitte zuerst TenClip beenden (Menü → Beenden), dann dieses Skript erneut starten."
    exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"; pbcopy < /dev/null' EXIT
umask 077
cd "$WORK"

cat > cert.cnf <<'CNF'
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = TenClip Self-Signed Code Signing
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
subjectKeyIdentifier = hash
CNF

openssl req -x509 -newkey rsa:2048 -nodes -keyout key.pem -out cert.pem -days 3650 -config cert.cnf 2> /dev/null
PASSWORD="$(openssl rand -hex 24)"
# macOS bringt LibreSSL mit; OpenSSL 3 braucht für macOS-taugliche Dateien "-legacy".
LEGACY=""
if openssl version | grep -q "^OpenSSL 3"; then LEGACY="-legacy"; fi
openssl pkcs12 -export $LEGACY -inkey key.pem -in cert.pem -name "TenClip Self-Signed Code Signing" \
    -out cert.p12 -passout "pass:$PASSWORD"

SECRETS_URL="https://github.com/smannewitz-sys/mac-zwischenablage/settings/secrets/actions/new"

echo
echo "Zertifikat erstellt. Jetzt zwei Secrets bei GitHub anlegen."
echo
echo "SCHRITT 1 von 2"
base64 < cert.p12 | tr -d '\n' | pbcopy
echo "  Der erste Wert liegt jetzt in der Zwischenablage."
echo "  Im Browser öffnet sich: $SECRETS_URL"
echo "  Name:   TENCLIP_CERT_P12"
echo "  Secret: mit ⌘V einfügen, dann „Add secret“."
open "$SECRETS_URL"
read -r -p "  Fertig? Dann ↩ drücken. " _

echo
echo "SCHRITT 2 von 2"
printf '%s' "$PASSWORD" | pbcopy
echo "  Der zweite Wert liegt jetzt in der Zwischenablage."
echo "  Im Browser wieder „New repository secret“:"
echo "  Name:   TENCLIP_CERT_PASSWORD"
echo "  Secret: mit ⌘V einfügen, dann „Add secret“."
open "$SECRETS_URL"
read -r -p "  Fertig? Dann ↩ drücken. " _

echo
echo "Erledigt. Die Zwischenablage wird geleert und die Zertifikatsdateien gelöscht."
echo "Der nächste automatische Build signiert TenClip mit diesem Zertifikat."
