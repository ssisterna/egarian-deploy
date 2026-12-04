#!/bin/bash
# /root/acme/acmedns-auth.sh (root, 700) - F-20261009-7
# Gancho DNS-01 de certbot via acme-dns local (sin intervencion manual).
# Credenciales en /root/acme/acmedns.json (600; salen de POST http://127.0.0.1:8053/register, nunca al repo).
# _acme-challenge.egarian.com es CNAME a <subdominio>.auth.egarian.com (el fulldomain del registro).
set -eu
CFG=/root/acme/acmedns.json
read -r U K S < <(python3 -c "import json;d=json.load(open('$CFG'));print(d['username'],d['password'],d['subdomain'])")
curl -sf -o /dev/null -X POST -H "X-Api-User: $U" -H "X-Api-Key: $K" \
  -d "{\"subdomain\":\"$S\",\"txt\":\"$CERTBOT_VALIDATION\"}" http://127.0.0.1:8053/update
echo "$(date -Is) acme-dns actualizado para $CERTBOT_DOMAIN" >> /root/acme/auth.log
sleep 5