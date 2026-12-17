<div align="center">

<img src=".github/assets/banner.svg" alt="M-Ultimate Eye of God — DEPLOYMENT" width="100%">

<img alt="status v0.1-dev" src="https://img.shields.io/badge/status-v0.1--dev-00ff9c?style=for-the-badge&labelColor=0a0e14"> <img alt="licence Apache--2.0" src="https://img.shields.io/badge/licence-Apache--2.0-5fafff?style=for-the-badge&labelColor=0a0e14"> <img alt="lang Docker" src="https://img.shields.io/badge/lang-Docker-30363d?style=for-the-badge&labelColor=0a0e14&logo=docker&logoColor=white"> <img alt="lang systemd" src="https://img.shields.io/badge/lang-systemd-30363d?style=for-the-badge&labelColor=0a0e14"> <img alt="lang Bash" src="https://img.shields.io/badge/lang-Bash-30363d?style=for-the-badge&labelColor=0a0e14&logo=gnubash&logoColor=white"> <a href="https://github.com/M-ultimate/multimate-deployment/actions"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/M-ultimate/multimate-deployment/e2e.yml?branch=main&style=for-the-badge&labelColor=0a0e14&label=ci"></a>

**`multimate-deployment`** · Install, lab and end-to-end test

</div>

---

```console
┌──(root㉿eog)-[~/multimate-deployment]
└─# ./lab/e2e.sh
[+] enrolled as 01a282a6-4428… (asset 01a282a6-4425…)
[+] token reuse refused: MU-ENR-001
[+] agent online, 3 interfaces, 5 metric series
[+] revoked agent stopped
[+] tampered audit entry 3 detected
```

## ⟦ about ⟧

Everything needed to run M-Ultimate Eye of God on one host, and the test that proves the chain works end to end.

## ⟦ features ⟧

| | |
|---|---|
| **`Compose`** | PostgreSQL 16 + TimescaleDB and multimate-server |
| **`systemd`** | Hardened agent unit |
| **`Lab`** | Login, token, CA pinning, enrollment, mTLS telemetry, revocation, audit tamper detection |
| **`Nightly`** | e2e workflow against the main branch of every repository |

## ⟦ install ⟧

```bash
git clone https://github.com/M-ultimate/multimate-deployment && cd multimate-deployment
cp compose/.env.example compose/.env   # set real passwords
```

## ⟦ usage ⟧

**[+]** Start

```bash
docker compose -f compose/compose.yaml --env-file compose/.env up -d
```

**[+]** Create the owner

```bash
docker compose -f compose/compose.yaml exec server multimate-server bootstrap-owner --username admin
```

**[+]** End-to-end test

```bash
./lab/e2e.sh
```

## ⟦ layout ⟧

```text
compose/   systemd/   lab/
```

> [!NOTE]
> REST is published on 127.0.0.1 only: put a TLS reverse proxy in front of it.

## ⟦ ecosystem ⟧

| repo | role | |
|---|---|---|
| 🟢 [`multimate-contracts`](https://github.com/M-ultimate/multimate-contracts) | Single source of truth for every interface |  |
| 🟢 [`multimate-core`](https://github.com/M-ultimate/multimate-core) | Control plane: PKI, mTLS, RBAC, hash-chained audit |  |
| 🟢 [`multimate-agent`](https://github.com/M-ultimate/multimate-agent) | Zero-shell Linux agent over mutual TLS |  |
| 🟢 [`multimate-collector`](https://github.com/M-ultimate/multimate-collector) | Agentless SNMPv3, Syslog and LLDP collection |  |
| 🟢 [`multimate-console`](https://github.com/M-ultimate/multimate-console) | Web command center |  |
| 🟢 [`multimate-cli`](https://github.com/M-ultimate/multimate-cli) | Command line for operators |  |
| 🟢 [`multimate-plugin-sdk`](https://github.com/M-ultimate/multimate-plugin-sdk) | Build, sign and verify plugins |  |
| 🟢 [`multimate-plugins-community`](https://github.com/M-ultimate/multimate-plugins-community) | Community plugins and examples |  |
| 🟢 [`multimate-docs`](https://github.com/M-ultimate/multimate-docs) | Specification, decisions, diagrams |  |
| 🟢 [`multimate-deployment`](https://github.com/M-ultimate/multimate-deployment) | Install, lab and end-to-end test |  ◀ you are here |

## ⟦ responsible use ⟧

> [!WARNING]
> M-Ultimate Eye of God is a **governance and administration platform for infrastructure you own or are explicitly authorised to manage**. Discovery only targets declared ranges, every action is authenticated, approved and recorded in a hash-chained audit log. Using it against systems without authorisation is illegal and outside the scope of this project.

## ⟦ contribute ⟧

```text
[1] read CONTRIBUTING.md        [2] make check must pass
[3] sign the CLA (bot asks)    [4] security issues → SECURITY.md, never public issues
```

<div align="center">

<sub><code>M-ULTIMATE // EYE OF GOD</code> · Apache-2.0 · <a href="https://github.com/M-ultimate">github.com/M-ultimate</a></sub>

</div>
