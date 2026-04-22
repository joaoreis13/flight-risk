# gcp-log-correlator

Generic GCP Cloud Logging event correlator. For each "trigger" event, finds
the closest preceding event on the same Kubernetes pod within a configurable
time window.

## Requirements

- Python 3.8+
- `gcloud` CLI installed and authenticated
- No external Python dependencies (stdlib only)

## Usage

```
gcp-log-correlator \
  --project PROJECT_ID \
  --namespace K8S_NAMESPACE \
  --pod-pattern "POD_REGEX" \
  --trigger-filter 'GCP_LOG_FILTER' \
  --preceding-filter 'GCP_LOG_FILTER' \
  --window 5s \
  --start 2026-01-01T00:00:00Z \
  --end 2026-04-01T23:59:59Z \
  [--output ./results] \
  [--format json,markdown,csv] \
  [--limit 10000] \
  [--verbose]
```

## Parameters

| Parameter | Required | Default | Description |
|---|---|---|---|
| `--project` | yes | | GCP project ID |
| `--namespace` | yes | | Kubernetes namespace |
| `--pod-pattern` | yes | | Pod name regex (GCP RE2 syntax) |
| `--trigger-filter` | yes | | GCP log filter for trigger events |
| `--preceding-filter` | yes | | GCP log filter for preceding events |
| `--window` | no | `5s` | Time window before trigger: `5s`, `30s`, `5m`, `1h` |
| `--start` | yes | | Start time (ISO 8601) |
| `--end` | yes | | End time (ISO 8601) |
| `--output` | no | `./results` | Output directory |
| `--format` | no | `json` | Comma-separated: `json`, `markdown`, `csv` |
| `--limit` | no | `10000` | Max trigger events to fetch |
| `--verbose` | no | off | Show per-event progress on stderr |

## Output Formats

**JSON** (`correlations.json`) -- Full structured output with metadata, summary
statistics, and all correlation pairs including raw log text.

**Markdown** (`correlations.md`) -- Human-readable report with summary tables,
per-sequence visualization, confidence levels, and HTTP breakdown (when
preceding events contain HTTP data).

**CSV** (`correlations.csv`) -- One row per correlation with key fields for
spreadsheet analysis.

## Confidence Levels

Based on the time gap between preceding and trigger events:

- **HIGH** -- under 1 second
- **MEDIUM** -- 1 to 5 seconds
- **LOW** -- over 5 seconds

## Algorithm

1. Query GCP for all trigger events matching the filter in the time range.
2. For each trigger event, extract its timestamp and pod name.
3. Query GCP for preceding events on the same pod within `[trigger - window, trigger]`.
4. Select the closest preceding event (smallest time gap).
5. Record the correlation pair with gap and confidence.
6. Write results in requested output formats.

Progress and diagnostics go to stderr; stdout is not used.

## Example

See `examples/rce-correlation.sh` for the original RCE investigation use case
(malicious command executions correlated with inbound HTTP requests).

```bash
# Quick test
./gcp-log-correlator \
  --project my-gcp-project \
  --namespace default \
  --pod-pattern "my-app.*" \
  --trigger-filter 'severity=ERROR' \
  --preceding-filter 'httpRequest.requestMethod:*' \
  --window 30s \
  --start 2026-04-01T00:00:00Z \
  --end 2026-04-02T00:00:00Z \
  --format json,markdown \
  --verbose
```
