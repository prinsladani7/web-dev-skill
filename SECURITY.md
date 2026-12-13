# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in any script, installer, template, or workflow in `web-dev-skill`, please **do not** open a public GitHub issue.

Instead, report it privately via **GitHub Security Advisories**:

- Go to `https://github.com/prinsladani7/web-dev-skill/security/advisories/new`
- Include a clear description, affected file(s), reproduction steps, and potential impact.

## Scope & Hygiene

- This repository distributes Agent Skill documentation, templates, schemas, installers, and helper scripts.
- All credentials, tokens, UUIDs, and URLs in `examples/` and `resources/` are strictly synthetic placeholders.
- Pull requests are automatically scanned with `check-secrets.sh` in CI.
