# ElasticLake-only Compose: offline preflight candidate

The existing `bash install.sh compose` and Kubernetes paths remain unchanged. Do not use the old Compose files to install ElasticLake-only.

```sh
bash install.sh compose-elasticlake --check-config < redacted-compose.json
```

Use a bounded JSON model already rendered from **synthetic** inputs. Keep the topology,
names, image references, dependency edges, and environment key names intact; do not supply
customer secrets. This check rejects Doris, TuGraph, Nessie and Iceberg markers in
inspected topology fields (including health checks and host aliases). It does not render Compose, verify opaque file contents,
choose a provider, attest images, authorize a License, or prove that the app
reads and writes via ElasticLake. A Compose service `provider` declaration is
rejected as uninspectable: its external lifecycle component and options are
not resolved by this file-only check. Passing cannot make a package installable.

`bash install.sh compose-elasticlake` currently refuses before host preflight or Docker.
An installable profile still needs a provider mode, publisher-approved artifacts,
matching Release checks, and the existing release readiness approvals.
