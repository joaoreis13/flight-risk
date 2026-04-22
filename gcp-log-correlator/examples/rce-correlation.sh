#!/bin/bash
# Example: Correlate malicious command executions with preceding HTTP requests.
#
# Trigger events: Node.js error messages showing shell command execution
# attempts (wget, curl, /bin/sh, /etc/passwd, service-account-token).
#
# Preceding events: Any HTTP request logged on the same pod just before the
# command execution, indicating which inbound request caused the RCE.
#
# Adjust --window to control the search range:
#   5s  = strict correlation (high confidence, may miss slow exploits)
#   5m  = relaxed correlation (catches more, higher noise)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="${SCRIPT_DIR}/gcp-log-correlator"

# --- Configuration (edit these) -------------------------------------------

PROJECT="my-gcp-project-prod"
NAMESPACE="frontend"
POD_PATTERN="web-app.*"
START="2026-01-01T00:00:00Z"
END="2026-04-01T23:59:59Z"
WINDOW="5s"                    # Use "5m" for the wider search window
OUTPUT_DIR="./rce-correlation-results"

# --- Trigger filter --------------------------------------------------------
# Matches Node.js error output from attempted shell command execution.
# Each pattern targets a known exploitation indicator:
#   Command failed.*wget/curl  - npm/yarn spawn failures from injected commands
#   ENOENT.*wget/curl          - file-not-found errors for injected binaries
#   spawn.*wget/curl           - child_process.spawn failures
#   /bin/sh.*wget/curl         - direct shell invocation attempts
#   /etc/passwd                - local file read attempts
#   service-account-token      - K8s credential theft attempts

TRIGGER_FILTER='(textPayload=~"Command failed.*wget|Command failed.*curl|ENOENT.*wget|ENOENT.*curl|spawn.*wget|spawn.*curl|/bin/sh.*wget|/bin/sh.*curl|/etc/passwd|service-account-token")'

# --- Preceding filter ------------------------------------------------------
# Matches any log entry with an HTTP request, regardless of method or status.
# This catches the inbound request that triggered server-side code execution.

PRECEDING_FILTER='httpRequest.requestMethod:*'

# --- Run -------------------------------------------------------------------

"${TOOL}" \
  --project "${PROJECT}" \
  --namespace "${NAMESPACE}" \
  --pod-pattern "${POD_PATTERN}" \
  --trigger-filter "${TRIGGER_FILTER}" \
  --preceding-filter "${PRECEDING_FILTER}" \
  --window "${WINDOW}" \
  --start "${START}" \
  --end "${END}" \
  --output "${OUTPUT_DIR}" \
  --format json,markdown \
  --verbose
