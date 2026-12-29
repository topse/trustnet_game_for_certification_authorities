#!/usr/bin/env bash
# Regenerates the OpenSSL-made samples of this folder. They are committed; run this only to change them.
# See README.md.
set -euo pipefail
cd "$(dirname "$0")"
export MSYS_NO_PATHCONV=1
tmp=$(mktemp -d)
# openssl.exe does not understand the /tmp paths of Git Bash.
if command -v cygpath >/dev/null; then tmp=$(cygpath -m "$tmp"); fi
trap 'rm -rf "$tmp"' EXIT

# Fixed keys the tests sign with.
for name in root ca other_root other_ca customer second attacker openssl; do
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "key_$name.pem" 2>/dev/null
done

cat > "$tmp/ext.cnf" <<'CNF'
[req]
distinguished_name = dn
prompt = no
[dn]
CN = unused
[root]
basicConstraints = critical,CA:TRUE
keyUsage = critical,keyCertSign,cRLSign
subjectKeyIdentifier = hash
[ca]
basicConstraints = critical,CA:TRUE,pathlen:0
keyUsage = critical,keyCertSign,cRLSign
nameConstraints = permitted;DNS:nordcert.trustnet.game
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
[leaf]
basicConstraints = critical,CA:FALSE
keyUsage = critical,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth,clientAuth
subjectAltName = DNS:shop.mueller.nordcert.trustnet.game,DNS:*.mueller.nordcert.trustnet.game,IP:10.0.0.1
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
1.2.3.4.5 = ASN1:UTF8String:unknown extension
[xca_ca_request]
basicConstraints = critical,CA:TRUE
keyUsage = keyCertSign,cRLSign
subjectKeyIdentifier = hash
CNF

# Root, company CA and customer certificate.
openssl req -x509 -new -config "$tmp/ext.cnf" -extensions root -key key_root.pem -sha256 \
  -days 3650 -subj "/CN=TrustNet Root/O=TrustNet" -out root.pem
openssl req -new -config "$tmp/ext.cnf" -key key_ca.pem -subj "/CN=NordCert CA/O=NordCert" -out "$tmp/ca.csr"
openssl x509 -req -in "$tmp/ca.csr" -CA root.pem -CAkey key_root.pem -sha256 -days 730 \
  -set_serial 0x1001 -extfile "$tmp/ext.cnf" -extensions ca -out ca.pem
# Names with umlauts go into a config file: a Windows command line would mangle them.
subject_config() { # file, CN, O, string mask
  sed "s/^prompt = no/prompt = no\nutf8 = yes\nstring_mask = $4/; s/^CN = unused/CN = $2\nO = $3/" "$tmp/ext.cnf" > "$1"
}
subject_config "$tmp/leaf.cnf" shop.mueller.nordcert.trustnet.game "Müller GmbH" utf8only
openssl req -new -config "$tmp/leaf.cnf" -key key_openssl.pem -out "$tmp/leaf.csr"
for digest in sha256 sha384 sha512 sha1; do
  openssl x509 -req -in "$tmp/leaf.csr" -CA ca.pem -CAkey key_ca.pem "-$digest" -days 365 \
    -set_serial 0x2002 -extfile "$tmp/ext.cnf" -extensions leaf -out "leaf_$digest.pem"
done
openssl x509 -in leaf_sha256.pem -outform DER -out leaf_sha256.der
openssl x509 -req -in "$tmp/leaf.csr" -CA ca.pem -CAkey key_ca.pem -sha256 -days 365 \
  -sigopt rsa_padding_mode:pss -set_serial 0x2003 -extfile "$tmp/ext.cnf" -extensions leaf -out leaf_pss.pem
openssl x509 -in leaf_sha256.pem -noout -text > "$tmp/text"
cat "$tmp/text" leaf_sha256.pem > leaf_with_text.pem

# The Root once more, signed by itself with another method.
openssl req -x509 -new -config "$tmp/ext.cnf" -extensions root -key key_root.pem -sha512 \
  -not_before 20261229000000Z -not_after 20361226000000Z -subj "/CN=TrustNet Root/O=TrustNet" -out root_sha512.pem

# A validity beyond 2049 is written as GeneralizedTime.
openssl req -x509 -new -config "$tmp/ext.cnf" -extensions root -key key_root.pem -sha256 \
  -not_before 20260101000000Z -not_after 20600101000000Z -subj "/CN=Long Lived" -out generalized_time.pem

# The string types a name can be written in (B_ASN1_* bit masks).
for pair in printable:0x0002 t61:0x0004 bmp:0x0800; do
  name="Muster CA"
  [ "${pair%:*}" = printable ] || name="Müller CA"
  subject_config "$tmp/mask.cnf" "$name" Test "MASK:${pair#*:}"
  openssl req -x509 -new -config "$tmp/mask.cnf" -extensions root -key key_openssl.pem -sha256 \
    -days 365 -out "name_${pair%:*}.pem"
done

# A CA request like XCA's CA template.
openssl req -new -config "$tmp/ext.cnf" -reqexts xca_ca_request -key key_ca.pem -sha256 \
  -subj "/CN=NordCert CA" -out ca_request.pem
openssl req -in ca_request.pem -outform DER -out ca_request.der

# An EC key.
openssl ecparam -name prime256v1 -genkey -noout -out private_ec.pem
openssl req -x509 -new -config "$tmp/ext.cnf" -extensions root -key private_ec.pem -sha256 -days 365 \
  -subj "/CN=Elliptic Root" -out ec.pem
openssl req -new -config "$tmp/ext.cnf" -key private_ec.pem -subj "/CN=Elliptic Request" -out ec_request.pem

# A revocation list with two revoked certificates.
: > "$tmp/index.txt"
cat > "$tmp/ca.cnf" <<CNF
[ca]
default_ca = d
[d]
database = $tmp/index.txt
default_md = sha256
default_crl_days = 30
crlnumber = $tmp/crlnumber
crl_extensions = crl_ext
[crl_ext]
authorityKeyIdentifier = keyid
CNF
echo 01 > "$tmp/crlnumber"
printf 'R\t360101000000Z\t261201120000Z\t2002\tunknown\t/CN=a\nR\t360101000000Z\t261202120000Z,keyCompromise\t2003\tunknown\t/CN=b\n' > "$tmp/index.txt"
openssl ca -config "$tmp/ca.cnf" -gencrl -cert ca.pem -keyfile key_ca.pem -out crl.pem 2>/dev/null
openssl crl -in crl.pem -outform DER -out crl.der

# Private keys in every format that must be recognised.
openssl pkey -in key_openssl.pem -traditional -out private_pkcs1.pem
openssl rsa -in key_openssl.pem -traditional -outform DER -out private_pkcs1.der 2>/dev/null
openssl pkcs8 -topk8 -nocrypt -in key_openssl.pem -outform DER -out private_pkcs8.der
openssl pkcs8 -topk8 -v2 aes-256-cbc -passout pass:test -in key_openssl.pem -out private_encrypted.pem
openssl pkcs8 -topk8 -v2 aes-256-cbc -passout pass:test -in key_openssl.pem -outform DER -out private_encrypted.der
openssl pkcs8 -topk8 -v1 PBE-SHA1-3DES -passout pass:test -in key_openssl.pem -outform DER -out private_encrypted_pbe.der
openssl pkey -in key_openssl.pem -traditional -aes256 -passout pass:test -out private_encrypted_rsa.pem
openssl pkcs12 -export -inkey key_openssl.pem -in name_printable.pem -passout pass:test -out private.p12
openssl ec -in private_ec.pem -outform DER -out private_ec.der 2>/dev/null
