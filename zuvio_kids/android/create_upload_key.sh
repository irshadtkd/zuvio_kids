#!/bin/bash
# Creates the Google Play upload key and android/key.properties.
# Run it once, from anywhere:  bash android/create_upload_key.sh
set -eu
umask 077 # only you can read the files made here

KEY="$HOME/zuviokids-upload.jks"
PROPS="$(cd "$(dirname "$0")" && pwd)/key.properties"

# Never replace an existing key: updates must be signed with the same one
for file in "$KEY" "$PROPS"; do
  if [ -e "$file" ]; then
    echo "Stopped: $file already exists. Nothing was changed."
    exit 1
  fi
done

# Prefer the Java inside Android Studio; a Mac's own keytool may be a stub
KEYTOOL="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
[ -x "$KEYTOOL" ] || KEYTOOL="$(command -v keytool || true)"
if [ -z "$KEYTOOL" ] || ! "$KEYTOOL" -help >/dev/null 2>&1; then
  echo "Stopped: Java's keytool was not found. Install Android Studio first."
  exit 1
fi

read -r -p "Your name or company name: " OWNER
OWNER="$(printf '%s' "$OWNER" | tr -d '\\,+"<>;=#')"
[ -n "$OWNER" ] || { echo "Stopped: a name is needed."; exit 1; }

read -r -s -p "Choose a password (12 or more letters and numbers): " UPLOAD_KEY_PASSWORD; echo
read -r -s -p "Type it again: " AGAIN; echo
[ "$UPLOAD_KEY_PASSWORD" = "$AGAIN" ] || { echo "Stopped: the passwords differ."; exit 1; }
if ! printf '%s' "$UPLOAD_KEY_PASSWORD" | LC_ALL=C grep -Eq '^[A-Za-z0-9]{12,}$'; then
  echo "Stopped: use 12 or more letters and numbers, without spaces or symbols."
  exit 1
fi
export UPLOAD_KEY_PASSWORD

"$KEYTOOL" -genkeypair -keystore "$KEY" -storetype PKCS12 -alias upload \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=$OWNER" \
  -storepass:env UPLOAD_KEY_PASSWORD -keypass:env UPLOAD_KEY_PASSWORD

cat > "$PROPS" <<EOF
storePassword=$UPLOAD_KEY_PASSWORD
keyPassword=$UPLOAD_KEY_PASSWORD
keyAlias=upload
storeFile=$KEY
EOF

echo
"$KEYTOOL" -list -v -keystore "$KEY" -storepass:env UPLOAD_KEY_PASSWORD |
  grep -E "Alias name|Valid from|SHA256:|SHA-256:" || true
echo
echo "Done. Back up these two things somewhere safe, away from this Mac:"
echo "  1. $KEY"
echo "  2. the password you just chose"
