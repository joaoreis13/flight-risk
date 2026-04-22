#!/bin/sh
# scanner-common.sh - Shared functions for react2shell vulnerability scanners
# Part of CVE-2025-55182 (React2Shell) scanning toolkit

# Color codes for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Verbose mode flag (default: false)
VERBOSE=false

# Logging functions
log_info() {
    printf "${BLUE}[INFO]${NC} %s\n" "$1"
}

log_success() {
    printf "${GREEN}[SUCCESS]${NC} %s\n" "$1"
}

log_warning() {
    printf "${YELLOW}[WARNING]${NC} %s\n" "$1"
}

log_error() {
    printf "${RED}[ERROR]${NC} %s\n" "$1" >&2
}

log_debug() {
    if [ "$VERBOSE" = "true" ]; then
        printf "${BLUE}[DEBUG]${NC} %s\n" "$1"
    fi
}

# Check if a required command is available
# Usage: require_command "gh" "GitHub CLI (https://cli.github.com)"
require_command() {
    cmd="$1"
    description="$2"

    if ! command -v "$cmd" >/dev/null 2>&1; then
        log_error "Required command '$cmd' not found"
        if [ -n "$description" ]; then
            log_error "Please install: $description"
        fi
        return 1
    fi
    log_debug "Found command: $cmd"
    return 0
}

# Setup output directory
# Usage: setup_output_dir "/path/to/output"
setup_output_dir() {
    output_dir="$1"

    if [ ! -d "$output_dir" ]; then
        log_debug "Creating output directory: $output_dir"
        mkdir -p "$output_dir" || {
            log_error "Failed to create output directory: $output_dir"
            return 1
        }
    fi

    log_debug "Output directory ready: $output_dir"
    return 0
}

# Count items in a JSON array file
# Usage: count=$(count_json_items "findings.json" ".repositories")
count_json_items() {
    json_file="$1"
    jq_path="$2"

    if [ ! -f "$json_file" ]; then
        echo "0"
        return
    fi

    count=$(jq "${jq_path} | length" "$json_file" 2>/dev/null || echo "0")
    echo "$count"
}

# Note: Functions are available to sourcing scripts via dot-sourcing (.)
# No explicit export needed in POSIX sh - functions are inherited
