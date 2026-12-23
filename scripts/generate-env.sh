#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-.env}"

if [ -e "$ENV_FILE" ]; then
    echo "$ENV_FILE already exists; refusing to overwrite it." >&2
    exit 1
fi

generate_secret() {
    if command -v openssl >/dev/null 2>&1; then
        openssl rand -hex 32
        return
    fi

    if [ -r /dev/urandom ]; then
        od -An -N32 -tx1 /dev/urandom | tr -d ' \n'
        return
    fi

    echo "Neither openssl nor /dev/urandom is available." >&2
    return 1
}

SUBSCRIPTION_JWT_SECRET="$(generate_secret)"
ADMIN_API_KEY="$(generate_secret)"

umask 077
cat >"$ENV_FILE" <<EOF
SUBSCRIPTION_JWT_SECRET=$SUBSCRIPTION_JWT_SECRET
ADMIN_API_KEY=$ADMIN_API_KEY
EOF

echo "Created $ENV_FILE with secure environment keys (permissions $(stat -c '%a' "$ENV_FILE"))."
echo "Load it with: set -a; source $ENV_FILE; set +a"
