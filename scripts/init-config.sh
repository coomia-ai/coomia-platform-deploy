#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="${COOMIA_ENV_FILE:-$ROOT/compose/.env}"

CURRENT_RELEASE="$(sed -n 's/^CURRENT_RELEASE=//p' "$ROOT/CURRENT_RELEASE")"
[[ "$CURRENT_RELEASE" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || {
  echo "error: CURRENT_RELEASE contains an invalid release identifier" >&2
  exit 1
}
APPLICATION_IMAGES_FILE="$ROOT/releases/$CURRENT_RELEASE/application-images.env"
INFRASTRUCTURE_IMAGES_FILE="$ROOT/releases/$CURRENT_RELEASE/infrastructure-images.env"
[[ -f "$APPLICATION_IMAGES_FILE" && -f "$INFRASTRUCTURE_IMAGES_FILE" ]] || {
  echo "error: CURRENT_RELEASE does not have a complete image catalog" >&2
  exit 1
}

# Validate the selected default before shell substitution strips blank duplicates.
# Use the same literal path identity and exact owner rule as verify-package.sh.
selected_image() {
  local name="$1" owner="$2" foreign="$3" value="${!1:-}"
  if [[ -z "$value" ]]; then
    if ! value="$(awk -v prefix="$name=" '
      index($0, prefix) == 1 {
        if (FILENAME == ARGV[1]) {
          count++
          selected = substr($0, length(prefix) + 1)
        } else {
          foreign++
        }
      }
      END {
        if (count != 1 || foreign != 0 || selected == "") exit 1
        print selected
      }
    ' "$owner" "$foreign" 2>/dev/null)"; then
      echo "error: $name must have one nonempty declaration in its shared image catalog" >&2
      return 1
    fi
  fi
  # Preserve explicit publisher-supplied overrides, but check the effective
  # value against the existing Compose installer's immutable digest syntax.
  if [[ ! "$value" =~ ^[^[:space:]]+@sha256:[0-9a-f]{64}$ ]] \
    || [[ "$value" == *@sha256:0000000000000000000000000000000000000000000000000000000000000000 ]]; then
    echo "error: $name must be an immutable image RepoDigest" >&2
    return 1
  fi
  printf '%s' "$value"
}

PLATFORM_API_IMAGE="$(selected_image PLATFORM_API_IMAGE "$APPLICATION_IMAGES_FILE" "$INFRASTRUCTURE_IMAGES_FILE")"
PLATFORM_UI_IMAGE="$(selected_image PLATFORM_UI_IMAGE "$APPLICATION_IMAGES_FILE" "$INFRASTRUCTURE_IMAGES_FILE")"
FLINK_LOCAL_IMAGE="$(selected_image FLINK_LOCAL_IMAGE "$APPLICATION_IMAGES_FILE" "$INFRASTRUCTURE_IMAGES_FILE")"
POSTGRES_IMAGE="$(selected_image POSTGRES_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
OBJECT_STORAGE_IMAGE="$(selected_image OBJECT_STORAGE_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
NESSIE_IMAGE="$(selected_image NESSIE_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
TUGRAPH_IMAGE="$(selected_image TUGRAPH_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
DORIS_FE_IMAGE="$(selected_image DORIS_FE_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
DORIS_BE_IMAGE="$(selected_image DORIS_BE_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
KAFKA_IMAGE="$(selected_image KAFKA_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"
REDIS_IMAGE="$(selected_image REDIS_IMAGE "$INFRASTRUCTURE_IMAGES_FILE" "$APPLICATION_IMAGES_FILE")"

if [[ -L "$ENV_FILE" || ( -e "$ENV_FILE" && ! -f "$ENV_FILE" ) ]]; then
  echo "error: $ENV_FILE must be a regular file, not a symbolic link" >&2
  exit 1
fi
if [[ -e "$ENV_FILE" && "${1:-}" != "--force" ]]; then
  echo "error: $ENV_FILE already exists; use --force only after backing it up" >&2
  exit 1
fi

command -v openssl >/dev/null 2>&1 || {
  echo "error: openssl is required" >&2
  exit 1
}

secret() {
  local bytes="$1" value
  if ! value="$(openssl rand -hex "$bytes")" \
    || [[ ! "$value" =~ ^[0-9a-f]+$ || "${#value}" -ne $((2 * bytes)) ]]; then
    echo "error: random credential generation failed" >&2
    return 1
  fi
  printf '%s' "$value"
}

# Generate and validate all credentials before creating or replacing any file.
postgres_password="$(secret 24)"
object_storage_secret="$(secret 24)"
doris_password="$(secret 24)"
redis_password="$(secret 24)"
tugraph_password="$(secret 24)"
jwt_secret="$(secret 32)"
delivery_report_secret="$(secret 32)"
flink_control_token="$(secret 32)"
[[ "$jwt_secret" != "$delivery_report_secret" ]] || {
  echo "error: application signing secrets must be different" >&2
  exit 1
}
if ! generated_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  || [[ ! "$generated_at" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]]; then
  echo "error: configuration timestamp generation failed" >&2
  exit 1
fi
home_data="${HOME:?HOME is required}/.local/share/coomia-platform"
umask 077
env_dir="$(dirname -- "$ENV_FILE")"
mkdir -p -- "$env_dir"

# Stage on the destination filesystem. A failed operation must not truncate
# the prior configuration or expose partially written credentials.
tmp_env=""
cleanup() {
  if [[ -n "$tmp_env" ]]; then rm -f -- "$tmp_env"; fi
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
tmp_env="$(mktemp -- "$env_dir/.coomia-env.XXXXXXXXXX")"
chmod 600 -- "$tmp_env"
cat > "$tmp_env" <<EOF
# Generated by scripts/init-config.sh on $generated_at.
# Shared image defaults from $CURRENT_RELEASE. Change them only when the
# publisher explicitly provides customer-specific immutable RepoDigests.
PLATFORM_API_IMAGE=$PLATFORM_API_IMAGE
PLATFORM_UI_IMAGE=$PLATFORM_UI_IMAGE
FLINK_LOCAL_IMAGE=$FLINK_LOCAL_IMAGE
POSTGRES_IMAGE=$POSTGRES_IMAGE
OBJECT_STORAGE_IMAGE=$OBJECT_STORAGE_IMAGE
NESSIE_IMAGE=$NESSIE_IMAGE
TUGRAPH_IMAGE=$TUGRAPH_IMAGE
DORIS_FE_IMAGE=$DORIS_FE_IMAGE
DORIS_BE_IMAGE=$DORIS_BE_IMAGE
KAFKA_IMAGE=$KAFKA_IMAGE
REDIS_IMAGE=$REDIS_IMAGE

POSTGRES_USER=platform
POSTGRES_PASSWORD=$postgres_password
POSTGRES_DB=platform
DATABASE_URL=postgresql+asyncpg://platform:$postgres_password@postgres:5432/platform
OBJECT_STORAGE_ACCESS_KEY=coomiaadmin
OBJECT_STORAGE_SECRET_KEY=$object_storage_secret
DORIS_USER=root
DORIS_PASSWORD=$doris_password
REDIS_PASSWORD=$redis_password
TUGRAPH_USER=admin
TUGRAPH_PASSWORD=$tugraph_password
JWT_SECRET=$jwt_secret
DELIVERY_REPORT_HMAC_SECRET=$delivery_report_secret
DELIVERY_REPORT_HMAC_KEY_ID=v1
DELIVERY_REPORT_HMAC_PREVIOUS_KEYS={}
MDS_FLINK_CONTROL_TOKEN=$flink_control_token

LICENSE_MODE=online
LICENSE_SERVER_URL=https://coomia.com
COOMIA_LICENSE_PUBLIC_KEY_FILE=

MDS_FLINK_ARTIFACT_DIR=$home_data/flink-runtime
MDS_GENERATED_CONFIG_DIR=$home_data/generated
MDS_INTAKE_SECRETS_DIR=$home_data/intake-secrets
DOCKER_SOCKET_PATH=/var/run/docker.sock
BIND_ADDRESS=0.0.0.0
PLATFORM_UI_PORT=3000
PLATFORM_API_PORT=8050
CORS_ORIGINS=http://localhost:3000
INSTALL_WAIT_TIMEOUT_SECONDS=600
MDS_DATA_SUBNET=172.25.0.0/16
MDS_DATA_GATEWAY=172.25.0.1
DORIS_FE_IP=172.25.0.140
DORIS_BE_IP=172.25.0.141
EOF

if [[ "${1:-}" == "--force" ]]; then
  # GNU mv -T names the exact destination; it never places the file inside
  # a directory. Same-directory rename replaces the file atomically.
  mv -fT -- "$tmp_env" "$ENV_FILE"
else
  # Atomically publish without overwriting an existing file, even if a
  # concurrent initializer created it after our first existence check.
  if ! ln -T -- "$tmp_env" "$ENV_FILE"; then
    echo "error: $ENV_FILE could not be created without overwriting" >&2
    exit 1
  fi
fi
echo "created: $ENV_FILE"
echo "images: shared defaults loaded from $CURRENT_RELEASE"
echo "next: review environment-specific values, then run 'bash install.sh compose'"
