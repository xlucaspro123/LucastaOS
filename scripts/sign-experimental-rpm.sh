#!/usr/bin/env bash
# Ephemeral CI signing key; never a release trust anchor.
set -euo pipefail
dir=$(realpath "$1")
export GNUPGHOME=$(mktemp -d)
trap 'rm -rf -- "$GNUPGHOME"' EXIT
chmod 700 "$GNUPGHOME"
gpg --batch --pinentry-mode loopback --passphrase '' --quick-generate-key 'Lucasta ephemeral CI build <ci@lucasta.invalid>' rsa3072 sign 1d
fingerprint=$(gpg --batch --with-colons --list-secret-keys | awk -F: '$1=="fpr" && !seen++ {print $10}')
test -n "$fingerprint"
gpg --batch --export --armor "$fingerprint" > "$GNUPGHOME/public.asc"
rpm --import "$GNUPGHOME/public.asc"
for package in "$dir"/*.rpm; do
  rpmsign --define "_openpgp_sign_id $fingerprint" --define "_openpgp_sign gpg" --addsign "$package"
  rpmkeys --checksig --verbose "$package"
done
