#!/usr/bin/env bash
# Generate example lab certificates. Overwrites existing files.
# Usage: gen-lab-certs.sh [env] [domain]
set -euo pipefail

env_name="${1:-prod}"
domain="${2:-lab.internal}"
services=(gitlab apt-repo haproxy)
out="$(cd "$(dirname "$0")" && pwd)/${env_name}"

# The CA key only lives in this temporary directory
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$out/ca"
cat > "$tmp/ca.cnf" <<EOF
[req]
distinguished_name = dn
x509_extensions = v3_ca
prompt = no
[dn]
O = Example Lab
CN = Example Lab Root CA
[v3_ca]
basicConstraints = critical,CA:TRUE
keyUsage = critical,keyCertSign,cRLSign
subjectKeyIdentifier = hash
EOF
openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 3650 \
  -config "$tmp/ca.cnf" -keyout "$tmp/ca.key" -out "$out/ca/root-ca.crt" 2>/dev/null

for svc in "${services[@]}"; do
  mkdir -p "$out/$svc"
  cat > "$tmp/ext.cnf" <<EOF
basicConstraints = critical,CA:FALSE
keyUsage = critical,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:${svc}.${domain}
EOF
  openssl req -new -newkey rsa:2048 -nodes -sha256 \
    -subj "/O=Example Lab/CN=${svc}.${domain}" \
    -keyout "$out/$svc/privkey.pem" -out "$tmp/$svc.csr" 2>/dev/null
  openssl x509 -req -sha256 -days 825 -in "$tmp/$svc.csr" \
    -CA "$out/ca/root-ca.crt" -CAkey "$tmp/ca.key" -set_serial "0x$(openssl rand -hex 8)" \
    -extfile "$tmp/ext.cnf" -out "$tmp/$svc.crt" 2>/dev/null
  cat "$tmp/$svc.crt" "$out/ca/root-ca.crt" > "$out/$svc/fullchain.pem"
  chmod 600 "$out/$svc/privkey.pem"
  echo "Created $out/$svc (${svc}.${domain})"
done
