#!/bin/bash
# Generate traffic for the application
# Requires 'hey' load testing tool

# Get application URL from Minikube
BASE_URL=$(minikube service myapp --url | head -n 1)

if [ -z "$BASE_URL" ]; then
  echo "Error: Could not determine application URL. Is myapp running?"
  exit 1
fi

echo "=== Starting load test against $BASE_URL ==="

# Normal traffic (50 requests/sec for 2 minutes)
echo "Sending normal traffic..."
hey -z 120s -q 50 -c 10 $BASE_URL/ &

# Generate some 5xx errors (10 requests/sec for 1 minute)
echo "Generating errors..."
hey -z 60s -q 10 -c 5 $BASE_URL/error &

# Generate CPU spikes (5 requests/sec for 1 minute)
echo "Generating CPU load..."
hey -z 60s -q 5 -c 2 $BASE_URL/load &

wait
echo "=== Load test complete. Check your Grafana dashboard! ==="
