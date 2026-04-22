# React2Shell Scanner

Automated vulnerability detection and authorized exploitation tool for **CVE-2025-55182 (React2Shell)** -- a critical (CVSS 10.0) pre-authentication RCE vulnerability in React Server Components.

## Overview

Scans GitHub repositories and GCP infrastructure for vulnerable React/Next.js dependencies, and provides safe detection and authorized RCE testing capabilities.

**Vulnerability:** CVE-2025-55182 (React2Shell)
**Severity:** CVSS 10.0 Critical
**Attack Vector:** Network, Pre-authentication
**Affected:** React 19.x, Next.js 14.3.0-16.0.7 (various ranges)

## Setup

This tool is distributed as part of the `r2s_scan.zip` toolkit. All paths below are relative to this `react2shell-scanner/` directory.

### Requirements

- Python 3.9+ (tested with 3.11)
- GitHub CLI (`gh`) -- for GitHub scanning
- Google Cloud SDK (`gcloud`) -- for GCP scanning
- `jq` -- for JSON processing

### Installation

```bash
# Install Python dependencies
pip install -r requirements.txt

# Make scripts executable
chmod +x bin/*
```

### Docker Installation

Requires Docker 20.10+.

```bash
# Build image (run from this directory)
docker compose -f docker/docker-compose.yml build

# Run interactive shell
docker compose -f docker/docker-compose.yml run scanner-shell

# Run specific scan
docker compose -f docker/docker-compose.yml run scanner \
  scan-github --org YOUR_ORG --output /results
```

Docker containers mount `~/.config/gh` and `~/.config/gcloud` as read-only volumes for authentication.

## Authentication

### GitHub

Required for `scan-github` and GitHub repository analysis.

```bash
gh auth login
gh auth status   # verify
```

Scopes needed: `repo:read`, `org:read`

### GCP

Required for `scan-gcp` and GCP infrastructure analysis.

```bash
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
gcloud auth list   # verify
```

Required permissions: `artifactregistry.repositories.list`, `artifactregistry.repositories.get`, `run.services.list`, `container.clusters.list`, `containeranalysis.occurrences.list`

## Usage

All commands can be run from anywhere -- the scripts resolve their own paths internally. The examples below assume you are in the parent toolkit directory (one level above `react2shell-scanner/`).

### GitHub Repository Scanning

```bash
# Scan entire organization
react2shell-scanner/bin/scan-github --org YOUR_GITHUB_ORG --output ./results

# Scan specific repositories
react2shell-scanner/bin/scan-github --org YOUR_GITHUB_ORG --repos web-app,api-service

# Use custom vulnerability definitions
react2shell-scanner/bin/scan-github --org YOUR_GITHUB_ORG --vuln-defs /path/to/my-cve.json

# Verbose mode
react2shell-scanner/bin/scan-github --org YOUR_GITHUB_ORG --verbose
```

If you are already inside `react2shell-scanner/`:

```bash
./bin/scan-github --org YOUR_GITHUB_ORG --output ./results
```

**Output:**

```
./results/
└── findings.json    # Full JSON report with all repositories and findings
```

### GCP Infrastructure Scanning

```bash
# Scan GCP project
react2shell-scanner/bin/scan-gcp --project YOUR_PROJECT_ID --output ./results
```

Scanned resources: Artifact Registry images, Cloud Run services, GKE clusters.

### Combined Scanning

```bash
react2shell-scanner/bin/scan-all \
  --org YOUR_GITHUB_ORG \
  --project YOUR_PROJECT_ID \
  --output ./results
```

Output structure:

```
./results/
├── github/findings.json    # GitHub scan results
├── gcp/findings.json       # GCP scan results
└── summary.json            # Combined summary
```

### Exploitation Testing (Authorized Only)

```bash
# Safe detection (no code execution)
python3 react2shell-scanner/cli.py https://your-app.example.com

# Dry run (show payload without sending)
python3 react2shell-scanner/cli.py --dry-run --verbose https://your-app.example.com

# Read file (RCE)
python3 react2shell-scanner/cli.py --method read-file https://your-app.example.com /etc/hostname

# List directory (RCE)
python3 react2shell-scanner/cli.py --method list-dir https://your-app.example.com /app

# Execute command (RCE)
python3 react2shell-scanner/cli.py --method exec-cmd https://your-app.example.com "id"

# Test specific endpoint
python3 react2shell-scanner/cli.py --endpoint /api/login https://your-app.example.com

# Batch testing from file (one URL per line)
python3 react2shell-scanner/cli.py --targets targets.txt --output results.json
```

## Output Formats

### GitHub Scan (findings.json)

```json
{
  "scan_date": "2026-04-10T14:30:22Z",
  "organization": "YOUR_GITHUB_ORG",
  "vuln_defs": "vuln-defs/cve-2025-55182.json",
  "repositories": [
    {
      "name": "web-app",
      "url": "https://github.com/YOUR_GITHUB_ORG/web-app",
      "vulnerable": true,
      "findings": [
        {
          "file": "package.json",
          "package": "next",
          "version": "15.2.4",
          "cve": "CVE-2025-55182",
          "severity": "critical"
        }
      ]
    }
  ]
}
```

### Exploit Test Result

```json
{
  "target": "https://your-app.example.com",
  "timestamp": "2026-04-10T14:31:12Z",
  "result": {
    "vulnerable": true,
    "method": "safe-probe",
    "details": "Server returned 500 with digest error signature: ..."
  }
}
```

## Vulnerability Definitions

The scanner uses pluggable JSON vulnerability definition files. The built-in file is at `vuln-defs/cve-2025-55182.json`.

To scan for a different CVE or custom vulnerability:

```bash
react2shell-scanner/bin/scan-github --org YOUR_ORG --vuln-defs /path/to/my-vuln-def.json
```

Definition format supports exact version lists (`vulnerable_versions`) and semver ranges (`vulnerable_ranges`). See `vuln-defs/cve-2025-55182.json` for the schema.

## Project Structure

```
react2shell-scanner/
├── bin/                        # Shell scanner entry points
│   ├── scan-github             # GitHub organization scanner
│   ├── scan-gcp                # GCP infrastructure scanner
│   └── scan-all                # Combined scanner
├── cli.py                      # Python CLI for exploit testing
├── exploit.py                  # Exploitation logic (React2ShellExploit class)
├── utils.py                    # Shared Python utilities (colors, tracking IDs)
├── lib/
│   ├── scanner-common.sh       # Shared shell functions (logging, validation)
│   └── check-version.py        # Semver comparison for vulnerability matching
├── vuln-defs/
│   └── cve-2025-55182.json     # CVE-2025-55182 vulnerability definitions
├── docker/
│   ├── Dockerfile              # Multi-stage Docker build
│   ├── docker-compose.yml      # Docker Compose services
│   └── .dockerignore
├── examples/                   # Usage example scripts
│   ├── scan-github-org.sh
│   ├── scan-gcp-project.sh
│   └── test-exploit-safe.sh
├── test-app/                   # Vulnerable Next.js fixture for scanner validation
├── requirements.txt            # Python dependencies
├── .env.example                # Environment configuration template
├── .gitignore
├── LICENSE
└── README.md                   # This file
```

## Modifying Exploit Payloads

Exploit payloads are in `exploit.py`. Modifications require:
- Security team review
- Legal authorization documentation
- Testing in isolated environment only

## CVE Information

**CVE-2025-55182 (React2Shell)**

Unsafe deserialization in React Server Components allows pre-authentication remote code execution via malicious RSC payloads to Server Function endpoints.

| Field | Value |
|---|---|
| CVSS Score | 10.0 Critical |
| CVSS Vector | CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:H |
| Affected (React) | 19.0.0, 19.1.0, 19.1.1, 19.2.0 |
| Affected (Next.js) | 14.3.0-canary - 16.0.7 (various ranges) |
| Affected packages | react-server-dom-parcel, react-server-dom-turbopack, react-server-dom-webpack |
| Patched (React) | 19.3.0+ |
| Patched (Next.js) | 15.3.6+, 16.0.8+ |

## Legal Notice

**AUTHORIZED USE ONLY.** This tool contains exploit code for CVE-2025-55182. Use is authorized only for vulnerability assessment of systems you own or have explicit written authorization to test, incident response during active security incidents, and security research in isolated environments. Unauthorized use may violate the Computer Fraud and Abuse Act (18 U.S.C. 1030) and equivalent laws in your jurisdiction.

---

**Version:** 1.0.0
**Last Updated:** 2026-04-20
