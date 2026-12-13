## Summary
Describe what changed and why.

## Checklist & Verification Evidence
- [ ] `python tests/validate_skill.py` (`PASS` / output)
- [ ] `node .agents/skills/pro-web-app-builder/scripts/verify-links.mjs --root . --skip-external --ci` (`PASS`)
- [ ] `bash .agents/skills/pro-web-app-builder/scripts/check-secrets.sh --ci` (`PASS`)
- [ ] `bash .agents/skills/pro-web-app-builder/scripts/preflight.sh --ci` (`PASS`)
- [ ] Updated `CHANGELOG.md` / `SOURCE_REGISTER.md` if skill structure changed
