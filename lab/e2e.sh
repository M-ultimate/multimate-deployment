#!/bin/bash
# End-to-end test of milestone M1 against a disposable local database.
# Needs: PostgreSQL 16 with a `multimate` role that owns database `multimate`, run as root (uses su postgres).
# WARNING: drops and recreates the `multimate` database.
set -u
: "${MULTIMATE_DATABASE_URL:=postgres://multimate:multimate-dev@localhost/multimate}"; export MULTIMATE_DATABASE_URL RUST_LOG=warn
REPOS=${MULTIMATE_REPOS:-$(cd "$(dirname "$0")/../.." && pwd)}; W=${E2E_DIR:-$(mktemp -d)}; mkdir -p $W; export W
export MULTIMATE_DATA_DIR=$W/server
# Binaries built in the sibling checkouts of multimate-core and multimate-agent (override with env vars).
SERVER=${MULTIMATE_SERVER_BIN:-$REPOS/multimate-core/target/debug/multimate-server}
AGENT=${MULTIMATE_AGENT_BIN:-$REPOS/multimate-agent/target/debug/multimate-agent}
for b in "$SERVER" "$AGENT"; do [ -x "$b" ] || { echo "missing binary $b (cargo build in its repo)"; exit 1; }; done
# Reset the database: through MULTIMATE_ADMIN_URL (CI) or the local postgres account.
if [ -n "${MULTIMATE_ADMIN_URL:-}" ]; then
  psql -q "$MULTIMATE_ADMIN_URL" -c 'DROP DATABASE IF EXISTS multimate;' -c 'CREATE DATABASE multimate OWNER multimate;'
else
  su postgres -c "psql -q -c 'DROP DATABASE IF EXISTS multimate;' -c 'CREATE DATABASE multimate OWNER multimate;'"
fi
MULTIMATE_BOOTSTRAP_PASSWORD='lab-owner-password-0001' $SERVER bootstrap-owner --username admin
$SERVER serve > $W/server.log 2>&1 &
SRV=$!; sleep 2
API=http://127.0.0.1:8080
curl -s $API/v1/health; echo
echo "--- wrong password:"; curl -s -X POST $API/v1/auth/login -H 'content-type: application/json' -d '{"username":"admin","password":"nope"}'; echo
TOK=$(curl -s -X POST $API/v1/auth/login -H 'content-type: application/json' -d '{"username":"admin","password":"lab-owner-password-0001"}' | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')
H="Authorization: Bearer $TOK"
echo "--- no session:"; curl -s $API/v1/assets; echo
curl -s -X POST $API/v1/enrollment-tokens -H "$H" -H 'content-type: application/json' -d '{"component":"agent","ttl_seconds":600}' > $W/token.json
python3 -c 'import json,os;d=json.load(open(os.environ["W"]+"/token.json"));open(os.environ["W"]+"/ca.pem","w").write(d["ca_certificate_pem"]);print(d["token"]);print(d["ca_fingerprint_sha256"])' > $W/tk
ET=$(sed -n 1p $W/tk); FP=$(sed -n 2p $W/tk)
echo "--- bad fingerprint:"; MULTIMATE_ENROLL_TOKEN=$ET $AGENT --state-dir $W/agentX enroll --server localhost --ca-file $W/ca.pem --ca-fingerprint deadbeef 2>&1 | tail -1
echo "--- enroll:"; MULTIMATE_ENROLL_TOKEN=$ET $AGENT --state-dir $W/agent enroll --server localhost --ca-file $W/ca.pem --ca-fingerprint $FP
echo "--- token reuse:"; MULTIMATE_ENROLL_TOKEN=$ET $AGENT --state-dir $W/agent2 enroll --server localhost --ca-file $W/ca.pem --ca-fingerprint $FP 2>&1 | tail -1
ls -l $W/agent | awk '{print $1, $NF}'
RUST_LOG=info $AGENT --state-dir $W/agent run > $W/agent.log 2>&1 &
AG=$!; sleep 20
echo "--- agents:"; curl -s $API/v1/agents -H "$H" | python3 -m json.tool | grep -E '"(status|kind|version)"'
echo "--- assets:"; curl -s "$API/v1/assets" -H "$H" | python3 -c 'import sys,json;[print(a["kind"],a["name"],a["lifecycle"],a["attributes"].get("os.name")) for a in json.load(sys.stdin)["items"]]'
AID=$(curl -s "$API/v1/assets" -H "$H" | python3 -c 'import sys,json;print(json.load(sys.stdin)["items"][0]["id"])')
echo "--- interfaces:"; curl -s "$API/v1/assets/$AID" -H "$H" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)["interfaces"]),"interfaces")'
echo "--- metrics rows:"; PGPASSWORD=multimate-dev psql -h localhost -U multimate -tAc "select name, count(*) from metric group by 1 order by 1"
AGID=$(curl -s $API/v1/agents -H "$H" | python3 -c 'import sys,json;print(json.load(sys.stdin)["items"][0]["id"])')
echo "--- revoke:"; curl -s -o /dev/null -w '%{http_code}\n' -X POST $API/v1/agents/$AGID/revoke -H "$H" -H 'content-type: application/json' -d '{"reason":"test de revocation e2e"}'
sleep 35
echo "--- agent alive after revoke? (expect exited)"; kill -0 $AG 2>/dev/null && echo still-running || echo exited
grep -E "revoked|WARN|ERROR" $W/agent.log | tail -3
echo "--- audit:"; curl -s "$API/v1/audit?limit=20" -H "$H" | python3 -c 'import sys,json;[print(e["seq"],e["outcome"],e["action"],e["actor"][:20]) for e in reversed(json.load(sys.stdin)["items"])]'
echo "--- verify:"; curl -s -X POST $API/v1/audit/verify -H "$H"; echo
echo "--- tamper test (superuser bypasses trigger):"
admin_sql(){ if [ -n "${MULTIMATE_ADMIN_URL:-}" ]; then psql -q "${MULTIMATE_ADMIN_URL%/*}/multimate" <<< "$1"; else su postgres -c "psql -q -d multimate" <<< "$1"; fi; }
admin_sql "ALTER TABLE audit_log DISABLE TRIGGER audit_log_no_update; UPDATE audit_log SET details='{\"x\":1}' WHERE seq=3; ALTER TABLE audit_log ENABLE TRIGGER audit_log_no_update;"
$SERVER verify-audit; echo "exit=$?"
kill $SRV $AG 2>/dev/null; wait 2>/dev/null
