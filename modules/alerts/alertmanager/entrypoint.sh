#!/bin/sh

set -e
umask 077

mkdir -p /etc/alertmanager/secrets

printf '%s' "$DISCORD_WEBHOOK_URL" \
	>/tmp/webhook-url

exec /bin/alertmanager \
	--config.file=/etc/alertmanager/alertmanager.yml \
	--storage.path=/alertmanager
