#!/bin/bash
# /etc/letsencrypt/renewal-hooks/deploy/reload-apache.sh (root, 755) - F-20261009-7
# Recarga Apache (sin cortar conexiones) despues de renovar un certificado.
apache2ctl configtest && systemctl reload apache2