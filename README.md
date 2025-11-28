# Minimal Repro - Queue Retries Non-Retryable Errors (400)

This is a minimal (non) reproducible for https://github.com/open-telemetry/opentelemetry-collector/issues/14174.

The setup includes:
- **otel-rejector-429**: Mock server responding with 429 (retryable per spec)
- **otel-rejector-400**: Mock server responding with 400 (non-retryable per spec)
- **otel-collector**: OTEL Collector with `retry_on_failure` and `sending_queue` enabled

Differently from what the issue says, it seems that 400 errors are behaving as expected (not retried) while 429 errors are retried as expected.

## Test 1: Verify 429 errors are queued (WORKS as expected)

1. **Start with 429 config:**

```bash
docker-compose up
```

By default, `otel-config.yaml` points to the 429 rejector.

2. **Monitor queue size** (in a separate terminal):

```bash
./inspect-queue.sh
```

This polls `localhost:8889/metrics` and displays the queue size.

3. **Send traces:**

```bash
./send-trace.sh
```

4. **Expected result:** Queue size should increase for each trace sent, demonstrating that 429 errors are enqueued.

---

### Test 2: Verify 400 errors are NOT queued (WORKS as expected)

1. **Update the `docker-compose` to use the config which points to the 400 rejector:**

```yaml
command:
  - "--config=/etc/otel-config-400.yml"
```

2. **Start the collector and rejectors:**

```bash
docker-compose up
```

3. **Monitor queue size**

```bash
./inspect-queue.sh
```

4. **Send traces:**

```bash
./send-trace.sh
```

5. **Actual (and expected) result:** Queue size should remain 0 because 400 is non-retryable per the OTel spec.
