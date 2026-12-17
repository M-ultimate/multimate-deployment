<div align="center">

<img src=".github/assets/banner.svg" alt="M-Ultimate Eye of God — DEPLOYMENT" width="100%">

<img alt="status: v0.1-dev" src="https://img.shields.io/badge/status-v0.1--dev-00ff9c?style=for-the-badge&labelColor=0a0e14"> <img alt="licence: Apache-2.0" src="https://img.shields.io/badge/licence-Apache--2.0-5fafff?style=for-the-badge&labelColor=0a0e14"> <img alt="lang: Docker" src="https://img.shields.io/badge/lang-Docker-30363d?style=for-the-badge&labelColor=0a0e14&logo=docker&logoColor=white"> <img alt="lang: Bash" src="https://img.shields.io/badge/lang-Bash-30363d?style=for-the-badge&labelColor=0a0e14&logo=gnubash&logoColor=white"> <a href="https://github.com/M-ultimate/multimate-deployment/actions"><img alt="ci" src="https://img.shields.io/github/actions/workflow/status/M-ultimate/multimate-deployment/e2e.yml?branch=main&style=for-the-badge&labelColor=0a0e14&label=ci"></a>

</div>

# multimate-deployment

multimate-deployment runs M-Ultimate Eye of God on a single host (PostgreSQL 16 + TimescaleDB and multimate-server) and holds the end-to-end test that proves the whole chain: login, enrollment token, CA pinning, enrollment, mTLS telemetry, revocation and audit tamper detection. The e2e workflow runs it nightly against the main branch of every repository.

- [Homepage](https://github.com/M-ultimate) | [Source Code Repository](https://github.com/M-ultimate/multimate-deployment) | [Documentation](https://github.com/M-ultimate/multimate-docs) | [Issues](https://github.com/M-ultimate/multimate-deployment/issues) | [Edit this page](https://github.com/M-ultimate/multimate-docs/blob/main/tools/readme_kit.py)

## Packages & Binaries

- [multimate-deployment](#multimate-deployment)
  - [e2e.sh](#e2esh)

---

## multimate-deployment

Docker Compose stack, hardened agent unit, lab and e2e test. `SOURCE`

**Installed size:** `24 KB`  
**How to install:**

```bash
git clone https://github.com/M-ultimate/multimate-deployment
cp compose/.env.example compose/.env
```

<details>
<summary><b>Dependencies:</b></summary>

- docker-ce + docker-compose-plugin
- postgresql-client (lab)
- curl
- python3
- multimate-server and multimate-agent binaries (lab)

</details>

### e2e.sh

End-to-end test against a disposable local database.

```console
root@kali:~# ./lab/e2e.sh
```

---

## Ecosystem

| | repository | role |
|---|---|---|
| 🟢 | [`multimate-contracts`](https://github.com/M-ultimate/multimate-contracts) | Single source of truth for every interface |
| 🟢 | [`multimate-core`](https://github.com/M-ultimate/multimate-core) | Control plane: PKI, mTLS, RBAC, hash-chained audit |
| 🟢 | [`multimate-agent`](https://github.com/M-ultimate/multimate-agent) | Zero-shell Linux agent over mutual TLS |
| 🟢 | [`multimate-collector`](https://github.com/M-ultimate/multimate-collector) | Agentless SNMPv3, Syslog and LLDP collection |
| 🟢 | [`multimate-console`](https://github.com/M-ultimate/multimate-console) | Web command center |
| 🟢 | [`multimate-cli`](https://github.com/M-ultimate/multimate-cli) | Command line for operators |
| 🟢 | [`multimate-plugin-sdk`](https://github.com/M-ultimate/multimate-plugin-sdk) | Build, sign and verify plugins |
| 🟢 | [`multimate-plugins-community`](https://github.com/M-ultimate/multimate-plugins-community) | Community plugins and examples |
| 🟢 | [`multimate-docs`](https://github.com/M-ultimate/multimate-docs) | Specification, decisions, diagrams |
| ◀ | [`multimate-deployment`](https://github.com/M-ultimate/multimate-deployment) | Install, lab and end-to-end test |

## Responsible use

> [!WARNING]
> M-Ultimate Eye of God is a **governance and administration platform for infrastructure you own or are explicitly authorised to manage**. Discovery only targets declared ranges; every action is authenticated, approved and recorded in a hash-chained audit log. Using it against systems without authorisation is illegal and outside the scope of this project.

## Contributing

```text
[1] read CONTRIBUTING.md        [2] make check must pass
[3] sign the CLA (bot asks)    [4] vulnerabilities → SECURITY.md, never public issues
```

<div align="center"><sub><code>M-ULTIMATE // EYE OF GOD</code> · Apache-2.0 · <a href="https://github.com/M-ultimate">github.com/M-ultimate</a></sub></div>
