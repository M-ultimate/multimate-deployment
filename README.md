# multimate-deployment

Install and test **M-Ultimate Eye of God**.

| Path | Content |
|---|---|
| `compose/` | Single-host evaluation install: PostgreSQL 16 + TimescaleDB and `multimate-server` (image from multimate-core CI) |
| `systemd/` | Hardened unit for `multimate-agent` (DynamicUser, ProtectSystem=strict, no capabilities) |
| `lab/e2e.sh` | End-to-end test: login, enrollment token, CA pinning, enrollment, mTLS telemetry, revocation, audit chain and tamper detection |

```bash
cp compose/.env.example compose/.env          # set real passwords
docker compose -f compose/compose.yaml --env-file compose/.env up -d
docker compose -f compose/compose.yaml exec server multimate-server bootstrap-owner --username admin
```

The REST API is published on `127.0.0.1:8080` only; put a TLS reverse proxy in front of it.
Ports 8444 (enrollment, TLS) and 8445 (agents and collectors, mutual TLS) are exposed.

## End-to-end test

Clone `multimate-core` and `multimate-agent` next to this repository, `cargo build` in both, then:

```bash
./lab/e2e.sh          # drops and recreates the local `multimate` database
```

The `e2e` workflow runs it on every push and nightly against the `main` branch of every repo.
Kubernetes/Helm manifests come with milestone M5. Licence: Apache-2.0.
