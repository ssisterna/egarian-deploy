# Certificado comodín *.egarian.com con renovación automática (F-20261009-7)

El certificado de los subdominios de las tiendas (`*.egarian.com`) lo emite Let's Encrypt con desafío DNS-01. DonWeb (Hostmar) no tiene API de DNS, así que el desafío lo atiende **acme-dns** en el propio servidor: `_acme-challenge.egarian.com` es un CNAME a una zona que contesta acme-dns, y certbot escribe ahí el TXT solo.

| Archivo | Va en el servidor | Permisos |
|---|---|---|
| `acme-dns.cfg` | `/etc/acme-dns/config.cfg` | root, 644 |
| `acme-dns.service` | `/etc/systemd/system/acme-dns.service` | root, 644 |
| `acmedns-auth.sh` | `/root/acme/acmedns-auth.sh` | root, 700 |
| `acmedns-cleanup.sh` | `/root/acme/acmedns-cleanup.sh` | root, 700 |
| `reload-apache.sh` | `/etc/letsencrypt/renewal-hooks/deploy/reload-apache.sh` | root, 755 |

Las credenciales de acme-dns (`/root/acme/acmedns.json`, 600) **no** van al repo: se generan al registrar la cuenta.

## Instalación en un servidor nuevo (con el OK literal del usuario; la hace main_ops)

1. Binario: `acme-dns_1.0_linux_amd64.tar.gz` de github.com/joohoi/acme-dns (release v1.0), verificar con `acme-dns_1.0_checksums.txt` (`sha256sum -c`) e instalar en `/usr/local/bin/acme-dns` (755).
2. Usuario de sistema: `useradd --system --home /var/lib/acme-dns --shell /usr/sbin/nologin acme-dns`; `/var/lib/acme-dns` del usuario, 700.
3. Copiar `acme-dns.cfg` y `acme-dns.service` (ajustar la IP si cambió), `systemctl daemon-reload && systemctl enable --now acme-dns`. Escucha en la IP pública:53 (UDP y TCP) y la API en 127.0.0.1:8053. No choca con `systemd-resolved`, que escucha sólo en 127.0.0.53.
4. Puerto 53 UDP y TCP abierto **en el firewall de DonWeb** (panel del VPS), además del firewall del sistema si lo hubiera. Probar desde afuera: `dig auth.egarian.com @<IP>` tiene que devolver la IP.
5. Registrar la cuenta: `umask 077; curl -sf -X POST http://127.0.0.1:8053/register > /root/acme/acmedns.json`. El campo `fulldomain` es el destino del CNAME.
6. Registros en la zona DNS de egarian.com en DonWeb:
   - `A     auth.egarian.com            -> <IP del servidor>`
   - `NS    auth.egarian.com            -> auth.egarian.com`
   - `CNAME _acme-challenge.egarian.com -> <fulldomain>` (borrar antes cualquier TXT `_acme-challenge`: no pueden convivir)
7. Copiar los ganchos (`acmedns-*.sh`, `reload-apache.sh`) y emitir o pasar el certificado a los ganchos nuevos:
   `certbot certonly --manual --preferred-challenges dns --manual-auth-hook /root/acme/acmedns-auth.sh --manual-cleanup-hook /root/acme/acmedns-cleanup.sh -d '*.egarian.com' --cert-name wildcard.egarian.com --agree-tos --non-interactive`
   (en un servidor que ya tiene el certificado, sólo cambiar `manual_auth_hook` y `manual_cleanup_hook` en `/etc/letsencrypt/renewal/wildcard.egarian.com.conf`).
8. Prueba sin intervención: `certbot renew --cert-name wildcard.egarian.com --dry-run --no-random-sleep-on-renew`.

A partir de ahí `certbot.timer` (dos veces por día) renueva solo cuando faltan 30 días y el gancho de deploy recarga Apache. Para mover el certificado de servidor sin reinstalar acme-dns alcanza con copiar `/etc/letsencrypt` completo, `/root/acme` y `/var/lib/acme-dns`, y cambiar el registro A de `auth.egarian.com`.

Detalle del servidor completo: `egarian-docs/agents/ops/servidor-produccion.md`.
