# claude-guard-plugin

A Claude Code plugin that performs **pre-commit security and quality scanning** powered by OWASP Top 10 guidelines — with AI auto-fix, interactive HTML reports, CI/CD integration, and git hook automation.

## Why

One of the biggest pain points with AI-assisted coding is the **lack of global security awareness** — AI agents focus on making code work, but often miss security vulnerabilities hiding in the code they generate. `claude-guard-plugin` bridges that gap by adding a security-first review step to your workflow.

## Features

### 1. OWASP Top 10 Security Scan
- **Injection** — SQL injection, command injection, code injection (`eval`, `exec`, `os.system`, etc.)
- **XSS** — `innerHTML`, `dangerouslySetInnerHTML`, `document.write()` with unsanitized data
- **Broken Access Control** — missing auth checks, permissive CORS (`*`)
- **Cryptographic Failures** — hardcoded secrets, API keys, weak hashing (MD5/SHA1)
- **Security Misconfiguration** — debug mode in production, default credentials
- **Path Traversal** — unsanitized file paths, `../` exploitation
- **Other** — disabled SSL verification, sensitive data in logs, unsafe deserialization

### 2. Code Quality Checks
- Empty catch/except blocks
- TODO/FIXME/HACK comments
- Console.log / print statements in production code
- Commented-out code blocks
- Functions over 100 lines
- Deeply nested code (4+ levels)

### 3. AI Auto-Fix (`--fix`)
Automatically remediate security and quality issues using Claude's Edit capabilities:
- SQL injection → parameterized queries
- Hardcoded secrets → environment variables
- Weak hashing → bcrypt/argon2
- Command injection → safe alternatives
- Empty catch blocks → error logging
- And more...

### 4. Interactive HTML Report (`--report`)
Generate a visual security dashboard with:
- Security score gauge (0-100)
- Issues breakdown by severity and category
- Expandable issue cards with code snippets
- Filterable and searchable interface
- Dark theme, no external dependencies

### 5. CI/CD Integration (GitHub Actions)
Automatically scan PRs and block merges with critical issues:
- Runs on every PR to main/master/develop
- Posts scan results as PR comments
- Fails the check if critical issues are found
- See [`.github/workflows/guard-ci.yml`](.github/workflows/guard-ci.yml)

### 6. Pre-Commit Hook
Automatically scan on every `git commit`:
```bash
bash scripts/install-hook.sh /path/to/your/project
```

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

# Scan a specific file or directory
/guard src/api/auth.js
/guard src/

# Auto-fix all issues found
/guard --fix

# Generate interactive HTML security report
/guard --report

# Combine flags
/guard --fix --report src/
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

## Auto-Fix Example

```
====================================
  GUARD - Auto-Fix Summary
====================================

Fixed: 2 issues
Skipped: 1 issues (manual review needed)

[FIXED] src/api/users.js:42
  Was: const q = "SELECT * FROM users WHERE id = " + id;
  Now: const q = "SELECT * FROM users WHERE id = ?"; db.execute(q, [id]);

[FIXED] src/config.js:8
  Was: const API_KEY = "sk-abc123456";
  Now: const API_KEY = process.env.API_KEY;

[SKIPPED] src/auth/login.js:67
  Reason: Complex auth logic requires manual review
  Manual fix: Add rate limiting to login endpoint

====================================
  Re-scan: PASS
====================================
```

## CI/CD Setup

1. Add `ANTHROPIC_API_KEY` to your repo secrets
2. Copy `.github/workflows/guard-ci.yml` to your project
3. Every PR will be automatically scanned

## Supported Languages

Works with any language Claude Code supports, including:
JavaScript / TypeScript, Python, Go, Rust, Java, C/C++, Ruby, PHP, and more.

## License

MIT
