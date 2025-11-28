#!/usr/bin/env bash

set -euo pipefail

while true; do
  clear
  date
  echo

  curl -s http://localhost:8889/metrics \
    | grep "otelcol_exporter_queue_size" \
    | grep "otlphttp"

  sleep 1
done
