# Rotación de logs del servidor (F-20261016-464)

Dos archivos para Egarian-App:

- `egarian-logs` → `/etc/logrotate.d/egarian-logs` (root, 644): la regla de rotación.
- `logrotate-egarian.conf` → `/etc/systemd/system/logrotate.service.d/egarian.conf` (root, 644): permite escribir en `/usr/local/etc/pm2_logs` y `/usr/local/etc/backups` a la corrida del timer, que tiene `ProtectSystem=full` (verificado el 02/12 con `systemctl cat logrotate.service`).

Aplicación (sólo con el OK literal del usuario; la hace main_ops):

1. Subir `egarian-logs` a `/tmp` y simular: `logrotate -d /tmp/egarian-logs` (no toca nada).
2. Copiar la regla a `/etc/logrotate.d/egarian-logs` y el drop-in a `/etc/systemd/system/logrotate.service.d/egarian.conf`, `chmod 644` los dos, `systemctl daemon-reload` (no reinicia ningún servicio), y volver a simular con `logrotate -d /etc/logrotate.conf`.
3. Primera corrida real, forzada desde la consola: `logrotate -f /etc/logrotate.d/egarian-logs` (sin estado previo, la semanal recién rotaría en una semana). Una sola corrida forzada por día: con `dateext`, una segunda el mismo día se saltea con «destination already exists».
4. Al día siguiente: tamaños de los archivos y de sus copias, que Mongo y PM2 siguen escribiendo, y que la corrida nocturna del timer terminó bien (`systemctl status logrotate.service`, `journalctl -u logrotate.service --since yesterday` sin «Read-only file system»).

Ningún servicio de la plataforma se reinicia. Detalle y verificación: `egarian-docs/agents/ops/logs-servidor.md`.
