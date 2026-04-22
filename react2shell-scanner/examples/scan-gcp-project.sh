#!/bin/bash
# Example: Scan GCP project for CVE-2025-55182 in container images
#
# This script demonstrates how to scan a GCP project for vulnerable React/Next.js
# versions in container images deployed to Cloud Run, GKE, and Artifact Registry.
#
# Prerequisites:
# - Google Cloud SDK (gcloud) installed and authenticated
# - react2shell-scanner toolkit installed (bin/ in PATH)
# - Appropriate GCP IAM permissions (see README.md)

set -e

# Configuration
GCP_PROJECT="your-gcp-project-id"  # Replace with your GCP project ID
OUTPUT_DIR="./scan-results/gcp-$(date +%Y%m%d-%H%M%S)"
VERBOSE=false

# Parse command-line arguments (optional)
while [[ $# -gt 0 ]]; do
  case $1 in
    --project)
      GCP_PROJECT="$2"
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
      echo "Usage: $0 [--project PROJECT_ID] [--output DIR] [--verbose]"
      exit 1
      ;;
  esac
done

# Validate GCP authentication
echo "[*] Checking GCP authentication..."
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" &>/dev/null; then
  echo "[!] GCP not authenticated. Run: gcloud auth application-default login"
  exit 1
fi
echo "[+] GCP authentication OK"

# Validate GCP project exists
echo "[*] Validating GCP project: $GCP_PROJECT"
if ! gcloud projects describe "$GCP_PROJECT" &>/dev/null; then
  echo "[!] Project not found or no access: $GCP_PROJECT"
  exit 1
fi
echo "[+] Project validation OK"

# Set active project
gcloud config set project "$GCP_PROJECT" --quiet

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Run scan
echo "[*] Scanning GCP project: $GCP_PROJECT"
echo "[*] Output directory: $OUTPUT_DIR"
echo "[*] This may take several minutes..."

if [ "$VERBOSE" = true ]; then
  scan-gcp --project "$GCP_PROJECT" --output "$OUTPUT_DIR" --verbose
else
  scan-gcp --project "$GCP_PROJECT" --output "$OUTPUT_DIR"
fi

# Summary
echo ""
echo "[+] Scan complete!"
echo "[+] Results saved to: $OUTPUT_DIR"

if [ -f "$OUTPUT_DIR/vulnerable-images.txt" ]; then
  VULN_COUNT=$(wc -l < "$OUTPUT_DIR/vulnerable-images.txt")
  echo "[!] Found $VULN_COUNT vulnerable container images"
  echo "[!] See: $OUTPUT_DIR/vulnerable-images.txt"
else
  echo "[+] No vulnerable container images found"
fi

echo ""
echo "Next steps:"
echo "  1. Review JSON report: $OUTPUT_DIR/gcp-scan-*.json"
echo "  2. Identify production services using vulnerable images"
echo "  3. Rebuild and redeploy images with patched dependencies"
echo "  4. Verify patches with container scanning: gcloud artifacts docker images scan IMAGE_URI"
echo "  5. Test production services after deployment"
