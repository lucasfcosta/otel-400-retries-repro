#!/usr/bin/env bash

set -e

COUNT=${1:-1}

for i in $(seq 1 $COUNT); do
  TRACE_ID=$(printf "%032x" $((RANDOM * RANDOM * RANDOM)))
  SPAN_ID=$(printf "%016x" $((RANDOM * RANDOM)))

  curl -X POST http://localhost:4318/v1/traces \
    -H "Content-Type: application/json" \
    -d '{
      "resourceSpans": [
        {
          "resource": {
            "attributes": [
              {
                "key": "service.name",
                "value": { "stringValue": "dummy-service" }
              }
            ]
          },
          "scopeSpans": [
            {
              "scope": {
                "name": "dummy-scope"
              },
              "spans": [
                {
                  "traceId": "'$TRACE_ID'",
                  "spanId": "'$SPAN_ID'",
                  "name": "dummy-span-'$i'",
                  "kind": 1,
                  "startTimeUnixNano": "1670000000000000000",
                  "endTimeUnixNano": "1670000001000000000"
                }
              ]
            }
          ]
        }
      ]
    }'

  if [ $i -lt $COUNT ]; then
    echo
  fi
done

echo "Sent $COUNT trace(s) to OTEL collector at localhost:4318"
