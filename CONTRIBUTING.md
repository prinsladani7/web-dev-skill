# Contributing to web-dev-skill (`pro-web-app-builder`)

Thank you for helping improve `pro-web-app-builder`!

## Ground Rules

1. **Keep `SKILL.md` Concise**: Put deep domain checklists and templates inside `.agents/skills/pro-web-app-builder/references/`, `examples/`, or `resources/` so progressive disclosure remains lightweight.
2. **Preserve Traceability**: When adding or modifying modules, checklists, or scripts, update:
   - `.agents/skills/pro-web-app-builder/SOURCE_REGISTER.md`
   - `.agents/skills/pro-web-app-builder/CHANGELOG.md`
   - `.agents/skills/pro-web-app-builder/README.md` and root `README.md` (if counts or CLI flags change)
3. **Never Commit Real Secrets**: All examples and test fixtures must use synthetic placeholders.
4. **Evidence Before Merge**: All validation checks must pass before submitting a PR.

## Local Validation

Run all checks from the repository root before opening a pull request:

```bash
python tests/validate_skill.py
node .agents/skills/pro-web-app-builder/scripts/verify-links.mjs --root . --skip-external --ci
bash .agents/skills/pro-web-app-builder/scripts/check-secrets.sh --ci
bash .agents/skills/pro-web-app-builder/scripts/preflight.sh --ci
```

## Pull Request Process

1. Fork the repository and create a branch (`feat/...`, `fix/...`, or `docs/...`).
2. Make focused, self-contained edits.
3. Run the validation commands above and include the output summary in your PR description using [`.github/pull_request_template.md`](.github/pull_request_template.md).
4. Ensure GitHub Actions CI passes on your PR.
