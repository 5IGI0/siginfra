#!/bin/sh
# Builds the runner config with a `server.connections` entry (replaces the
# deprecated `create-runner-file`), then starts the daemon.
#
# The runner was registered in Forgejo by forgejo_setup.sh with
# `forgejo-cli actions register --secret`: the token is the secret itself and
# the UUID is made of the bytes of its first 16 characters.
set -eu

: "${FORGEJO_SHARED_SECRET:?}" "${FORGEJO_URL:?}"

PREFIX=$(printf "%s" "$FORGEJO_SHARED_SECRET" | cut -c1-16)
HEX=$(printf "%s" "$PREFIX" | od -An -tx1 | tr -d " \n")
UUID=$(echo "$HEX" | sed -E 's/^(.{8})(.{4})(.{4})(.{4})(.{12})$/\1-\2-\3-\4-\5/')

CONFIG=/tmp/config.yml
sed "s|^  connections:.*|  connections:\n    forgejo:\n      url: ${FORGEJO_URL}\n      uuid: ${UUID}\n      token: ${FORGEJO_SHARED_SECRET}|" \
    /data/config.yml > "$CONFIG"
chmod 600 "$CONFIG"

exec forgejo-runner daemon --config "$CONFIG"
