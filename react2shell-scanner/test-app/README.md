# CVE-2025-55182 Vulnerable Test Application

## Overview

This is a **deliberately vulnerable** Next.js application for testing CVE-2025-55182 (React2Shell) exploitation in a controlled environment.

**⚠️ WARNING**: This application contains critical security vulnerabilities. **NEVER deploy to production or expose to the internet.**

## Vulnerable Configuration

- **Next.js**: 15.3.2 (VULNERABLE)
- **React**: 19.1.0 (VULNERABLE)
- **React-DOM**: 19.1.0 (VULNERABLE)
- **Server Actions**: Enabled
- **App Router**: Enabled

## Contents

```
test-app/
├── app/
│   ├── page.js           # Main page with Server Action
│   ├── actions.js        # Server Action handler (vulnerable)
│   ├── api/
│   │   └── action/
│   │       └── route.js  # API route (vulnerable)
│   └── layout.js
├── public/
│   └── test.txt          # Test file for HTTP access
├── flag.txt              # Flag file (copied to /flag.txt in container)
├── Dockerfile            # Container build config
├── package.json          # Dependencies (vulnerable versions)
└── README.md             # This file
```

## Quick Start

### Build Container

```bash
docker build -t react2shell-ctf .
```

### Run Container

```bash
docker run -d -p 3000:3000 --name react2shell-ctf react2shell-ctf
```

### Verify Container

```bash
# Check container is running
docker ps | grep react2shell-ctf

# Verify flag file
docker exec react2shell-ctf cat /flag.txt
# Output: FLAG{react2shell_rce_mastered_2026}

# Access application
curl http://localhost:3000/
```

### Test Exploit

```bash
cd ../scripts/poc/
source .venv/bin/activate
python react2shell-poc.py --target http://localhost:3000 --method exfil --flag-path /flag.txt
```

**Expected:**
```
[!!!] TARGET IS VULNERABLE TO CVE-2025-55182
[FLAG CAPTURED]: FLAG{react2shell_rce_mastered_2026}
```

### Cleanup

```bash
docker stop react2shell-ctf
docker rm react2shell-ctf
```

## Flag Location

The flag is placed at `/flag.txt` inside the container:

```
FLAG{react2shell_rce_mastered_2026}
```

## How Vulnerability Works

### Vulnerable Code

**app/actions.js:**
```javascript
'use server';

export async function submitAction(formData) {
  // This Server Action is vulnerable to CVE-2025-55182
  // The vulnerability is in React's Flight protocol deserialization
  return {
    success: true,
    message: 'Action processed'
  };
}
```

### Attack Vector

1. Attacker sends malicious multipart/form-data to `/` (root endpoint)
2. Next.js deserializes Flight protocol payload
3. React Server Components processes payload unsafely
4. Attacker gains RCE via Function constructor
5. Flag exfiltrated via NEXT_REDIRECT error digest

## Exploit Methods

### Method 1: Safe Probe (Detection Only)

```bash
python react2shell-poc.py --target http://localhost:3000 --method safe-probe
```

**Result**: HTTP 500 with `E{"digest":"..."}` → VULNERABLE

### Method 2: File Exfiltration (Full RCE)

```bash
python react2shell-poc.py --target http://localhost:3000 --method exfil --flag-path /flag.txt
```

**Result**: Flag extracted and displayed

## CTF Usage

This application can be used for:

1. **Security Training**: Learn how CVE-2025-55182 works
2. **CTF Challenges**: Deploy as a vulnerable challenge
3. **Tool Testing**: Validate exploit detection tools
4. **Research**: Develop new exploitation techniques

## Customization

### Change Flag Content

Edit `flag.txt`:
```bash
echo "FLAG{your_custom_flag_here}" > flag.txt
docker build -t react2shell-ctf .
```

### Change Flag Location

Edit exploit command:
```bash
python react2shell-poc.py --target http://localhost:3000 --method exfil --flag-path /custom/path/flag.txt
```

### Add Multiple Flags

Create additional files and reference them in exploit:
```bash
docker exec react2shell-ctf sh -c 'echo "BONUS_FLAG{secret}" > /bonus.txt'
python react2shell-poc.py --target http://localhost:3000 --method exfil --flag-path /bonus.txt
```

## Security Notes

### Why This is Vulnerable

1. **Unsafe Deserialization**: React Server Components deserialize untrusted client data
2. **No Input Validation**: Server Actions process Flight protocol without validation
3. **Prototype Traversal**: Attacker can access Function constructor via prototype chain
4. **Pre-Authentication**: No authentication required for exploitation

### How to Fix

**Upgrade to patched versions:**
- React: ≥ 19.3.0
- Next.js: ≥ 15.3.6

**Or apply mitigations:**
- Disable Server Actions
- Implement WAF rules
- Add input validation

## Environment Details

- **Node.js**: 18-alpine
- **Working Directory**: `/app`
- **Exposed Port**: 3000
- **Build Mode**: Production
- **Flag Path**: `/flag.txt`

## Troubleshooting

**Container won't start:**
```bash
docker logs react2shell-ctf
```

**Can't access application:**
```bash
# Check port mapping
docker ps
# Should show: 0.0.0.0:3000->3000/tcp
```

**Flag file missing:**
```bash
# Verify flag was copied during build
docker exec react2shell-ctf ls -la /flag.txt
```

**Exploit not working:**
```bash
# Test safe probe first
python react2shell-poc.py --target http://localhost:3000 --method safe-probe --verbose
```

## References

- [CVE-2025-55182 Details](../README.md)
- [Exploitation Guide](../doc/CVE-2025-55182-exploitation-guide.md)
- [CTF Usage Guide](../CTF_USAGE.md)
- [Detection Script](../scripts/poc/react2shell-poc.py)

---

**⚠️ FOR EDUCATIONAL AND AUTHORIZED TESTING ONLY**
