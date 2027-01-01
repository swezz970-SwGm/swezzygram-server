#!/data/data/com.termux/files/usr/bin/bash
cd ~/owpengram-server
termux-wake-lock
set -a && source .env && set +a

while true; do
  if ! pg_ctl -D ~/pgdata -o "-p 15433" status >/dev/null 2>&1; then
    rm -f ~/pgdata/postmaster.pid 2>/dev/null || true
    pg_ctl -D ~/pgdata -o "-p 15433 -B 24MB -c max_connections=100 -c synchronous_commit=off" start
  fi
  pgrep -f "./bin/owpengram-server" >/dev/null || (GOGC=70 GOMEMLIMIT=400MiB ./bin/owpengram-server &)
  pgrep -f "./bin/owpengram-admin-panel" >/dev/null || (GOGC=70 GOMEMLIMIT=200MiB ./bin/owpengram-admin-panel &)
  sleep 3
done
