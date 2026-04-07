# claude-guard-plugin

A Claude Code plugin that performs **pre-commit security and quality scanning** powered by OWASP Top 10 guidelines.

## Why

One of the biggest pain points with AI-assisted coding is the **lack of global security awareness** — AI agents focus on making code work, but often miss security vulnerabilities hiding in the code they generate. `claude-guard-plugin` bridges that gap by adding a security-first review step to your workflow.

## What it does

`/guard` scans your staged or changed files before commit and checks for:

### Security (OWASP Top 10)
- **Injection** — SQL injection, command injection, code injection (`eval`, `exec`, `os.system`, etc.)
- **XSS** — `innerHTML`, `dangerouslySetInnerHTML`, `document.write()` with unsanitized data
- **Broken Access Control** — missing auth checks, permissive CORS (`*`)
- **Cryptographic Failures** — hardcoded secrets, API keys, weak hashing (MD5/SHA1)
- **Security Misconfiguration** — debug mode in production, default credentials
- **Path Traversal** — unsanitized file paths, `../` exploitation
- **Other** — disabled SSL verification, sensitive data in logs, unsafe deserialization

### Code Quality
- Empty catch/except blocks
- TODO/FIXME/HACK comments
- Console.log / print statements in production code
- Commented-out code blocks
- Functions over 100 lines
- Deeply nested code (4+ levels)

## Install

```bash
claude plugin add wxggzz/claude-guard-plugin
```

Or clone and add locally:

```bash
git clone https://github.com/wxggzz/claude-guard-plugin.git
claude plugin add ./claude-guard-plugin
```

## Usage

```bash
# Scan staged files (default)
/guard

# Scan staged files explicitly
/guard --staged

# Scan a specific file
/guard src/api/auth.js

# Scan a directory
/guard src/
```

## Output Example

```
====================================
  GUARD - Pre-Commit Security Report
====================================

Scanned: 3 files
Date: 2026-04-07 14:30

--- CRITICAL (must fix before commit) ---

[SECURITY] src/api/users.js:42
  Category: A03:2021 - Injection
  Issue: SQL query built with string concatenation using user input
  Risk: Attacker can execute arbitrary SQL commands, leading to data breach
  Fix: Use parameterized queries: db.query('SELECT * FROM users WHERE id = ?', [userId])

--- WARNING (should fix) ---

[QUALITY] src/utils/helper.js:15
  Issue: Empty catch block swallows errors silently
  Suggestion: Log the error or handle it explicitly: catch(e) { logger.error(e) }

--- INFO ---

[INFO] src/config.js:3
  Note: TODO comment found - "TODO: add rate limiting"

====================================
  Summary: 1 critical | 1 warnings | 1 info
  Verdict: FAIL
====================================
```

## Supported Languages

Works with any language Claude Code supports, including:
JavaScript / TypeScript, Python, Go, Rust, Java, C/C++, Ruby, PHP, and more.

## License

MIT
