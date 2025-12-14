#!/usr/bin/env bash
set -euo pipefail

PORT=${1:-3000}
SLEEP_INTERVAL=1
MAX_TRIES=30

echo "Starting RPM proxy server on port $PORT..."
PORT=$PORT PORT=$PORT npm start --prefix server &
SERVER_PID=$!

echo "Waiting for server to become healthy..."
TRIES=0
while [ $TRIES -lt $MAX_TRIES ]; do
  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$PORT/" || true)
  if [ "$HTTP_CODE" = "200" ]; then
    break
  fi
  sleep $SLEEP_INTERVAL
  TRIES=$((TRIES + 1))
done

if [ $TRIES -ge $MAX_TRIES ]; then
  echo "Server did not become healthy within $MAX_TRIES tries"
  kill $SERVER_PID || true
  exit 1
fi

echo "Server healthy; running integration test (this may need an emulator/device)..."
RUN_RPM_PROXY_INTEGRATION=1 flutter test integration_test/app_test.dart
TEST_EXIT=$?

echo "Integration test exited with code $TEST_EXIT"

echo "Shutting down server (pid $SERVER_PID)..."
kill $SERVER_PID || true

exit $TEST_EXIT
