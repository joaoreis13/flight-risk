#!/usr/bin/env python3
"""Check if a package version is vulnerable according to a vuln-defs JSON file.

Usage: check-version.py <package-name> <version> <vuln-defs.json>

Exit codes:
    0 = vulnerable
    1 = not vulnerable
    2 = usage error
"""

import json
import re
import sys


def parse_version(version_str):
    """Parse a version string into a (major, minor, patch) tuple.

    Strips leading non-numeric characters (^, ~, >=, etc.) and
    trailing pre-release suffixes (-canary.X, -rc.X, etc.).
    """
    cleaned = re.sub(r'^[^\d]*', '', version_str)
    cleaned = re.sub(r'-.*$', '', cleaned)
    parts = cleaned.split('.')
    try:
        major = int(parts[0]) if len(parts) > 0 and parts[0] else 0
        minor = int(parts[1]) if len(parts) > 1 and parts[1] else 0
        patch = int(parts[2]) if len(parts) > 2 and parts[2] else 0
    except ValueError:
        return (0, 0, 0)
    return (major, minor, patch)


def version_gte(v, target):
    return v >= target


def version_lt(v, target):
    return v < target


def matches_exact_list(version_str, exact_versions):
    """Check if version matches any entry in an exact version list."""
    parsed = parse_version(version_str)
    for ev in exact_versions:
        if parsed == parse_version(ev):
            return True
    return False


def matches_range(version_str, range_str):
    """Check if version falls within a range like '>=14.3.0 <15.3.6'.

    Supports:
        >=X.Y.Z <A.B.C  (between, inclusive lower, exclusive upper)
        >=X.Y.Z          (at or above)
        <X.Y.Z           (below)
    """
    parsed = parse_version(version_str)
    conditions = range_str.strip().split()

    for cond in conditions:
        if cond.startswith('>='):
            target = parse_version(cond[2:])
            if not version_gte(parsed, target):
                return False
        elif cond.startswith('>'):
            target = parse_version(cond[1:])
            if not (parsed > target):
                return False
        elif cond.startswith('<='):
            target = parse_version(cond[2:])
            if not (parsed <= target):
                return False
        elif cond.startswith('<'):
            target = parse_version(cond[1:])
            if not version_lt(parsed, target):
                return False
        elif cond.startswith('='):
            target = parse_version(cond.lstrip('='))
            if parsed != target:
                return False
        else:
            target = parse_version(cond)
            if parsed != target:
                return False

    return True


def check_vulnerability(package_name, version, vuln_defs):
    """Check all vulnerability definitions for matches.

    Returns a dict with vulnerability info if vulnerable, None otherwise.
    """
    for vuln in vuln_defs.get('vulnerabilities', []):
        for pkg in vuln.get('packages', []):
            if pkg['name'] != package_name:
                continue

            if 'vulnerable_versions' in pkg:
                if matches_exact_list(version, pkg['vulnerable_versions']):
                    return {
                        'vulnerable': True,
                        'cve': vuln['cve'],
                        'package': package_name,
                        'version': version,
                        'severity': vuln.get('severity', 'unknown'),
                        'patched': pkg.get('patched', ''),
                    }

            if 'vulnerable_ranges' in pkg:
                for range_str in pkg['vulnerable_ranges']:
                    if matches_range(version, range_str):
                        return {
                            'vulnerable': True,
                            'cve': vuln['cve'],
                            'package': package_name,
                            'version': version,
                            'severity': vuln.get('severity', 'unknown'),
                            'patched': pkg.get('patched', ''),
                        }

    return None


def main():
    if len(sys.argv) != 4:
        print(f'Usage: {sys.argv[0]} <package-name> <version> <vuln-defs.json>', file=sys.stderr)
        sys.exit(2)

    package_name = sys.argv[1]
    version = sys.argv[2]
    vuln_defs_path = sys.argv[3]

    try:
        with open(vuln_defs_path) as f:
            vuln_defs = json.load(f)
    except (IOError, json.JSONDecodeError) as e:
        print(json.dumps({'error': str(e)}))
        sys.exit(2)

    result = check_vulnerability(package_name, version, vuln_defs)

    if result:
        print(json.dumps(result))
        sys.exit(0)
    else:
        print(json.dumps({
            'vulnerable': False,
            'package': package_name,
            'version': version,
        }))
        sys.exit(1)


if __name__ == '__main__':
    main()
