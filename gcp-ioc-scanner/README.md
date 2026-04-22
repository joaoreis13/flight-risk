# gcp-ioc-scanner

Generic GCP Cloud Logging IOC scanner. Queries k8s_container logs for
configurable Indicator of Compromise patterns across multiple GCP projects
and Kubernetes services.

## Requirements

- Python 3.10+
- `pyyaml` (`pip install pyyaml`)
- `gcloud` CLI (authenticated with `gcloud auth login`)
- `jq` (used for validation)

## Usage

```
./gcp-ioc-scanner \
  --targets targets.yaml \
  --iocs iocs/cve-2025-55182.yaml \
  --start 2026-01-12 \
  --end 2026-04-12 \
  --output ./results \
  [--limit 10000] \
  [--verbose]
```

### Arguments

| Flag | Required | Description |
|---|---|---|
| `--targets` | yes | Path to targets YAML (projects + services) |
| `--iocs` | yes | Path to IOC definitions YAML |
| `--start` | yes | Start date/time (ISO 8601, e.g. `2026-01-12`) |
| `--end` | yes | End date/time (ISO 8601, e.g. `2026-04-12`) |
| `--output` | yes | Directory for result JSON files |
| `--limit` | no | Max entries per query (default: 10000) |
| `--verbose` | no | Print gcloud commands as they run |

## Configuration

### Targets file

Defines GCP projects and the Kubernetes services to scan within each.
See `examples/targets-example.yaml` for a working example.

```yaml
targets:
  - project: "my-gcp-project"
    environment: production
    services:
      - namespace: my-namespace
        pod_pattern: "my-pod.*"
        label: my-service
```

### IOC definitions file

Defines the log filter patterns to search for. Each IOC has a name,
confidence level, description, and a GCP logging filter fragment.
See `iocs/cve-2025-55182.yaml` for the built-in CVE patterns.

```yaml
iocs:
  - name: my-indicator
    confidence: high
    description: "What this pattern detects"
    filter: '(httpRequest.status=500 AND textPayload=~"malicious")'
```

## Output

Each query produces a file named `{environment}-{label}-{ioc_name}.json`
containing the raw GCP log entries (JSON array).

A `summary.json` is generated at the end with scan metadata, per-query
result counts, and aggregated totals by IOC and by target.

## Built-in IOC definitions

- `iocs/cve-2025-55182.yaml` -- Three patterns for CVE-2025-55182
  detection (digest-500, prototype-pollution, server-function-post).

## Example

Scan your targets for CVE-2025-55182 patterns:

```
./gcp-ioc-scanner \
  --targets examples/targets-example.yaml \
  --iocs iocs/cve-2025-55182.yaml \
  --start 2026-01-12 \
  --end 2026-04-12 \
  --output ./results
```
