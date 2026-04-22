#!/bin/bash
# Example: Scan GitHub organization for CVE-2025-55182 vulnerable dependencies
#
# This script demonstrates how to scan all repositories in a GitHub organization
# for vulnerable React/Next.js versions.
#
# Prerequisites:
# - GitHub CLI (gh) installed and authenticated
# - react2shell-scanner toolkit installed (bin/ in PATH)

set -e

# Configuration
GITHUB_ORG="YOUR_GITHUB_ORG"  # Replace with your organization name
OUTPUT_DIR="./scan-results/github-$(date +%Y%m%d-%H%M%S)"
VERBOSE=false

# Parse command-line arguments (optional)
while [[ $# -gt 0 ]]; do
  case $1 in
    --org)
      GITHUB_ORG="$2"
      shift 2
      ;;
    --output)
      OUTPUT_DIR="$2"
      shift 2
      ;;
    --verbose)
      VERBOSE=true
      shift
      ;;
    *)
      echo "Unknown option: $1"
      echo "Usage: $0 [--org YOUR_ORG] [--output DIR] [--verbose]"
      exit 1
      ;;
  esac
done

# Validate GitHub authentication
echo "[*] Checking GitHub authentication..."
if ! gh auth status &>/dev/null; then
  echo "[!] GitHub CLI not authenticated. Run: gh auth login"
  exit 1
fi
echo "[+] GitHub authentication OK"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Run scan
echo "[*] Scanning GitHub organization: $GITHUB_ORG"
echo "[*] Output directory: $OUTPUT_DIR"

if [ "$VERBOSE" = true ]; then
  scan-github --org "$GITHUB_ORG" --output "$OUTPUT_DIR" --verbose
else
  scan-github --org "$GITHUB_ORG" --output "$OUTPUT_DIR"
fi

# Summary
echo ""
echo "[+] Scan complete!"
echo "[+] Results saved to: $OUTPUT_DIR"

if [ -f "$OUTPUT_DIR/vulnerable-repos.txt" ]; then
  VULN_COUNT=$(wc -l < "$OUTPUT_DIR/vulnerable-repos.txt")
  echo "[!] Found $VULN_COUNT vulnerable repositories"
  echo "[!] See: $OUTPUT_DIR/vulnerable-repos.txt"
else
  echo "[+] No vulnerable repositories found"
fi

echo ""
echo "Next steps:"
echo "  1. Review JSON report: $OUTPUT_DIR/github-scan-*.json"
echo "  2. Prioritize vulnerable repositories by exposure (production first)"
echo "  3. Apply patches or implement WAF rules"
echo "  4. Verify fixes with exploit testing (authorized environments only)"
