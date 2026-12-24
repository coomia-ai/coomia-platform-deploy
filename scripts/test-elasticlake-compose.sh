#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/scripts" "$work/compose" "$work/kubernetes" "$work/bin"
cp "$root/install.sh" "$work/"
cp "$root/scripts/check-elasticlake-compose" "$work/scripts/"
printf '%s\n' 'RELEASE_STATUS=GO' 'COMPOSE_STATUS=GO' > "$work/RELEASE_STATUS"
printf '%s\n' 'echo untrusted-config-marker >&2' > "$work/forbidden.env"
export COOMIA_ENV_FILE="$work/forbidden.env"
for command in docker kubectl; do
  printf '#!/bin/bash\necho external-command-marker >&2\nexit 97\n' > "$work/bin/$command"
  chmod +x "$work/bin/$command"
done
export PATH="$work/bin:$PATH"
for path in scripts/preflight-linux.sh compose/install.sh kubernetes/install.sh; do
  printf 'printf "%%s:%%s\\n" "%s" "$*"\n' "$path" > "$work/$path"
done

expect() {
  local code="$1" result actual=0
  shift
  result="$(bash "$work/install.sh" "$@" 2>&1)" || actual=$?
  [[ "$actual" == "$code" ]] || { echo "unexpected status $actual (wanted $code)" >&2; exit 1; }
  printf '%s\n' "$result"
}

clean='{"services":{"api":{"image":"example.invalid/core@sha256:example","environment":{"ELASTICLAKE_ENDPOINT":"https://fixture.invalid"},"depends_on":{"postgres":{}}},"postgres":{}}}'
expect 1 compose-elasticlake | grep -q '^error: ElasticLake-only Compose installation is blocked'
[[ "$(expect 1 compose-elasticlake | wc -l)" == 1 ]]
expect 2 compose-elasticlake --wrong | grep -q '^usage:'
expect 0 --help | grep -q compose-elasticlake
expect 2 unknown | grep -q '^error: unsupported installation mode:'
[[ "$(expect 0)" == $'scripts/preflight-linux.sh:compose '"$work"$'\ncompose/install.sh:' ]]
[[ "$(expect 0 compose example)" == $'scripts/preflight-linux.sh:compose '"$work"$'\ncompose/install.sh:example' ]]
[[ "$(expect 0 kubernetes example)" == $'scripts/preflight-linux.sh:kubernetes '"$work"$'\nkubernetes/install.sh:example' ]]

expect 0 compose-elasticlake --check-config <<< "$clean" | grep -q 'not install approval'
for contaminated in \
  '{"services":{"doris-fe":{}}}' \
  '{"services":{"api":{"image":"docker.io/tugraph/tugraph-runtime@sha256:test"}}}' \
  '{"services":{"api":{"depends_on":{"nessie":{}}}}}' \
  '{"services":{"api":{"healthcheck":{"test":["CMD","mysql","-h","doris-fe"]}}}}' \
  '{"services":{"api":{"extra_hosts":{"tugraph":"127.0.0.1"}}}}' \
  '{"services":{"api":{"environment":{"ICEBERG_CATALOG_URI":"redacted"}}}}' \
  '{"services":{"api":{"environment":{"STORAGE_ENDPOINT":"http://doris-fe:9030"}}}}'; do
  expect 1 compose-elasticlake --check-config <<< "$contaminated" | grep -q 'legacy storage marker'
done
for invalid in \
  '{"services":{}}' \
  '{"services":{"api":{"env_file":"./private.env"}}}' \
  '{"services":{"api":{"extends":{"file":"./legacy.yaml"}}}}' \
  '{"services":{"external":{"provider":{"type":"synthetic-provider","options":{"engine":"doris"}}}}}' \
  '{"services":{"external":{"provider":{"type":"synthetic-provider","options":{}}}}}' \
  '{"services":{"api":{"provider":null}}}' \
  '{"services":{"api":{"provider":{}}}}' \
  '{"services":{"api":{},"external":{"provider":{"type":"synthetic-provider"}}}}' \
  '{"services":{"api":{}},"services":{"doris-fe":{}}}' \
  '{"services":{"api":{"invalid":NaN}}}' \
  'invalid json'; do
  expect 2 compose-elasticlake --check-config <<< "$invalid" | grep -q 'fully rendered Compose JSON'
done
echo "ElasticLake Compose offline preflight cases passed."
