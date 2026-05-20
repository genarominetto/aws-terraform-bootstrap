#!/usr/bin/env bash
set -Eeuo pipefail

PREFIX="[aws-init]"
VARS_FILE=".devcontainer/vars.env"
AWS_DIR="${HOME}/.aws"
ENV_EXPORT_FILE="${AWS_DIR}/aws-env.sh"
BASHRC="${HOME}/.bashrc"

die() {
  echo "${PREFIX} ERROR: $*" >&2
  exit 1
}

# check tools
command -v aws >/dev/null || die "aws cli not found"
command -v jq >/dev/null || die "jq not found"

# load vars
[[ -f "${VARS_FILE}" ]] || die "missing ${VARS_FILE}"

CLEAN_ENV="$(mktemp)"
tr -d '\r' < "${VARS_FILE}" > "${CLEAN_ENV}"

set -a
source "${CLEAN_ENV}"
set +a
rm -f "${CLEAN_ENV}"

AWS_ACCESS_KEY_ID="${aws_access_key_id:-}"
AWS_SECRET_ACCESS_KEY="${aws_secret_access_key:-}"
AWS_SESSION_TOKEN="${aws_session_token:-}"
AWS_DEFAULT_REGION="${aws_default_region:-}"

missing=()
[[ -z "${AWS_ACCESS_KEY_ID}" ]] && missing+=("aws_access_key_id")
[[ -z "${AWS_SECRET_ACCESS_KEY}" ]] && missing+=("aws_secret_access_key")
[[ -z "${AWS_DEFAULT_REGION}" ]] && missing+=("aws_default_region")

if (( ${#missing[@]} > 0 )); then
  die "missing vars: ${missing[*]}"
fi

export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_DEFAULT_REGION
export AWS_PROFILE="default"
if [[ -n "${AWS_SESSION_TOKEN}" ]]; then
  export AWS_SESSION_TOKEN
fi

# write credentials
mkdir -p "${AWS_DIR}"
chmod 700 "${AWS_DIR}"

cat > "${AWS_DIR}/credentials" <<EOF
[default]
aws_access_key_id = ${AWS_ACCESS_KEY_ID}
aws_secret_access_key = ${AWS_SECRET_ACCESS_KEY}
EOF

if [[ -n "${AWS_SESSION_TOKEN}" ]]; then
  echo "aws_session_token = ${AWS_SESSION_TOKEN}" >> "${AWS_DIR}/credentials"
fi

chmod 600 "${AWS_DIR}/credentials"

cat > "${AWS_DIR}/config" <<EOF
[default]
region = ${AWS_DEFAULT_REGION}
output = json
EOF
chmod 600 "${AWS_DIR}/config"

# persist exports
cat > "${ENV_EXPORT_FILE}" <<EOF
export AWS_ACCESS_KEY_ID='${AWS_ACCESS_KEY_ID}'
export AWS_SECRET_ACCESS_KEY='${AWS_SECRET_ACCESS_KEY}'
export AWS_DEFAULT_REGION='${AWS_DEFAULT_REGION}'
export AWS_PROFILE='default'
EOF

if [[ -n "${AWS_SESSION_TOKEN}" ]]; then
  echo "export AWS_SESSION_TOKEN='${AWS_SESSION_TOKEN}'" >> "${ENV_EXPORT_FILE}"
fi

chmod 600 "${ENV_EXPORT_FILE}"

if ! grep -q "aws-init start" "${BASHRC}" 2>/dev/null; then
  {
    echo ""
    echo "# aws-init start"
    echo "if [ -f \"${ENV_EXPORT_FILE}\" ]; then . \"${ENV_EXPORT_FILE}\"; fi"
    echo "# aws-init end"
  } >> "${BASHRC}"
fi

aws sts get-caller-identity || true
