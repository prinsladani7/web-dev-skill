# Repository Agent Guidelines (`web-dev-skill`)

When working inside this repository:

1. **Progressive Disclosure First**: Keep `.agents/skills/pro-web-app-builder/SKILL.md` concise and actionable; place detailed guides in `references/` and templates in `resources/`.
2. **Cross-Platform Compatibility**:
   - Shell scripts (`*.sh`) must remain POSIX/Bash 3.2+ friendly and use LF line endings (enforced via `.gitattributes`).
   - Python scripts (`*.py`) must explicitly use `encoding="utf-8"` for file I/O and subprocesses so they work reliably on Windows and Linux/macOS.
   - Node scripts (`*.mjs`) must run under ESM strict mode (`Node >= 20`) without external npm dependencies.
3. **Verify Before Claiming**: Always run `python tests/validate_skill.py`, `verify-links.mjs --skip-external --ci`, `check-secrets.sh --ci`, and `preflight.sh --ci` after edits.
4. **No Real Secrets**: Never commit real API keys, tokens, or private credentials anywhere in the repository.
