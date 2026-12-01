#!/usr/bin/env bash
# Metadata-only audit. Never install or execute candidate RPMs.
set -euo pipefail
[[ $# == 1 ]] || exit 2
out=$(realpath "$1")
test -d "$out"
project=https://download.copr.fedorainfracloud.org/results/nett00n/hyprland/
url="${project}fedora-45-x86_64/"
mkdir -p "$out/rpms"
mapfile -t packages < <(grep -Ev '^(#|[[:space:]]*$)' packages/fedora45-candidate.txt)
curl --fail --location --proto '=https' --output "$out/candidate-key.gpg" "${project}pubkey.gpg"
gpg --batch --show-keys --with-fingerprint "$out/candidate-key.gpg" > "$out/key-fingerprint.txt"
dnf -y --repofrompath="candidate,$url" --setopt=candidate.gpgcheck=1 --setopt=candidate.gpgkey="${project}pubkey.gpg" download --destdir="$out/rpms" "${packages[@]}"
# Isolated RPM database: cryptographic consistency with the fetched key,
# NOT independent authentication or source approval.
mkdir -p "$out/rpmdb"
rpm --dbpath "$out/rpmdb" --initdb
rpm --dbpath "$out/rpmdb" --import "$out/candidate-key.gpg"
for package in "$out"/rpms/*.rpm; do
  name=$(basename "$package")
  {
    rpmkeys --dbpath "$out/rpmdb" --checksig --verbose "$package"
    rpm -qp --queryformat 'Name: %{NAME}\nVersion: %{VERSION}-%{RELEASE}\nSource: %{SOURCERPM}\nURL: %{URL}\nLicense: %{LICENSE}\n' "$package"
    rpm -qp --scripts "$package"
    rpm -qp --triggers "$package"
    rpm -qpl "$package"
  } > "$out/$name.audit.txt" 2>&1
done
(cd "$out/rpms" && sha256sum *.rpm) > "$out/SHA256SUMS"
cat "$out/key-fingerprint.txt"
cat "$out/SHA256SUMS"
echo 'Candidate signature consistency and metadata only. Trust approval remains pending.'
