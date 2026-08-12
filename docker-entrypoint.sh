#!/bin/sh
set -eu

CONF_DIR=/root/nut/conf
USERS_CONF="${CONF_DIR}/users.conf"
NUT_CONF="${CONF_DIR}/nut.conf"

mkdir -p "${CONF_DIR}" /root/nut/_NSPOUT /titles

# A mounted, empty conf volume hides the bundled config, which makes Nut fall
# back to its defaults (scan of the whole working directory and local drive
# access enabled)
if [ ! -f "${NUT_CONF}" ]; then
	cp /opt/nut-defaults/nut.conf "${NUT_CONF}"
fi

# Without a users.conf, Nut creates an implicit guest/guest account, so the
# server is effectively unauthenticated
if [ ! -f "${USERS_CONF}" ]; then
	NUT_USERNAME="${NUT_USERNAME:-nut}"
	if [ -z "${NUT_PASSWORD:-}" ]; then
		NUT_PASSWORD="$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 24)"
		echo "nut-server: no NUT_PASSWORD provided, generated credentials:"
		echo "nut-server:   username: ${NUT_USERNAME}"
		echo "nut-server:   password: ${NUT_PASSWORD}"
		echo "nut-server: set NUT_USERNAME/NUT_PASSWORD or mount ${USERS_CONF} to keep credentials across recreations."
	fi
	umask 077
	printf 'id|password|isAdmin\n%s|%s|1\n' "${NUT_USERNAME}" "${NUT_PASSWORD}" >"${USERS_CONF}"
	umask 022
elif grep -qi '^guest|guest' "${USERS_CONF}"; then
	echo "nut-server: WARNING ${USERS_CONF} still holds the default guest/guest account, replace it."
fi

unset NUT_PASSWORD

chmod 600 "${USERS_CONF}" 2>/dev/null || true

if [ "$(id -u)" != '0' ]; then
	exec "$@"
fi

chown -R nut:nut /root/nut /titles 2>/dev/null || true

exec gosu nut "$@"
