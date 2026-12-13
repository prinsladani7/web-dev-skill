#!/usr/bin/env python3
"""Repository and skill validation suite for web-dev-skill (pro-web-app-builder)."""

import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL_DIR = ROOT / ".agents" / "skills" / "pro-web-app-builder"


def check(condition: bool, message: str, failures: list[str]) -> None:
    if condition:
        print(f"[PASS] {message}")
    else:
        print(f"[FAIL] {message}")
        failures.append(message)


def validate_structure(failures: list[str]) -> None:
    required_root = [
        "README.md",
        "LICENSE",
        "CONTRIBUTING.md",
        "SECURITY.md",
        "AGENTS.md",
        "package.json",
        "install.sh",
        "install.ps1",
        ".gitignore",
        ".gitattributes",
    ]
    for rel in required_root:
        check((ROOT / rel).is_file(), f"Root file exists: {rel}", failures)

    required_skill = [
        "SKILL.md",
        "README.md",
        "CHANGELOG.md",
        "SOURCE_REGISTER.md",
        "LICENSE",
    ]
    for rel in required_skill:
        check((SKILL_DIR / rel).is_file(), f"Skill file exists: {rel}", failures)

    refs = list((SKILL_DIR / "references").glob("*.md"))
    examples = [p for p in (SKILL_DIR / "examples").iterdir() if p.is_file()]
    resources = [p for p in (SKILL_DIR / "resources").iterdir() if p.is_file()]
    scripts = [p for p in (SKILL_DIR / "scripts").iterdir() if p.is_file()]

    check(len(refs) == 14, f"Reference module count == 14 (found {len(refs)})", failures)
    check(len(examples) == 8, f"Example artifact count == 8 (found {len(examples)})", failures)
    check(len(resources) == 4, f"Resource template count == 4 (found {len(resources)})", failures)
    check(len(scripts) == 4, f"Automation script count == 4 (found {len(scripts)})", failures)


def validate_skill_manifest(failures: list[str]) -> None:
    skill_md = (SKILL_DIR / "SKILL.md").read_text(encoding="utf-8")
    m = re.match(r"^---\r?\n(.*?)\r?\n---", skill_md, re.DOTALL)
    check(bool(m), "SKILL.md contains valid YAML frontmatter delimiters", failures)
    if not m:
        return
    fm = m.group(1)
    check(bool(re.search(r"^name:\s*pro-web-app-builder\s*$", fm, re.MULTILINE)),
          "SKILL.md frontmatter declares name: pro-web-app-builder", failures)
    check(bool(re.search(r"^description:\s*.+", fm, re.MULTILINE)),
          "SKILL.md frontmatter declares description", failures)

    for ref_path in re.findall(r"`(references/[^`]+\.md)`", skill_md):
        check((SKILL_DIR / ref_path).is_file(), f"SKILL.md reference resolves: {ref_path}", failures)


def validate_json_and_csv(failures: list[str]) -> None:
    for pkg in [ROOT / "package.json", SKILL_DIR / "resources" / "acceptance-criteria.schema.json"]:
        try:
            data = json.loads(pkg.read_text(encoding="utf-8"))
            check(True, f"Valid JSON: {pkg.relative_to(ROOT)}", failures)
            if pkg.name == "acceptance-criteria.schema.json":
                examples = data.get("examples", [])
                check(len(examples) >= 1, "acceptance-criteria.schema.json includes example", failures)
                if examples:
                    ex = examples[0]
                    check(
                        all(k in ex for k in ("id", "title", "criteria")),
                        "acceptance-criteria.schema.json example satisfies required keys",
                        failures,
                    )
        except Exception as exc:
            check(False, f"Valid JSON: {pkg.relative_to(ROOT)} ({exc})", failures)

    csv_path = SKILL_DIR / "resources" / "risk-register.template.csv"
    with csv_path.open(newline="", encoding="utf-8") as fh:
        rows = list(csv.reader(fh))
    col_counts = {len(r) for r in rows}
    check(
        len(rows) == 16 and col_counts == {20},
        f"risk-register.template.csv has 16 rows x 20 columns (rows={len(rows)}, cols={col_counts})",
        failures,
    )


def validate_openapi_yaml(failures: list[str]) -> None:
    yaml_path = SKILL_DIR / "examples" / "sample-api-contract.yaml"
    try:
        import yaml  # type: ignore
    except ImportError:
        text = yaml_path.read_text(encoding="utf-8")
        check(
            "openapi: 3.1.0" in text and "  responses:" in text and "paths:" in text,
            "sample-api-contract.yaml basic structure check (PyYAML not installed)",
            failures,
        )
        return

    try:
        spec = yaml.safe_load(yaml_path.read_text(encoding="utf-8"))
        check(isinstance(spec, dict) and spec.get("openapi") == "3.1.0",
              "sample-api-contract.yaml parses as OpenAPI 3.1.0", failures)

        def walk_refs(node):
            if isinstance(node, dict):
                for k, v in node.items():
                    if k == "$ref" and isinstance(v, str):
                        yield v
                    else:
                        yield from walk_refs(v)
            elif isinstance(node, list):
                for item in node:
                    yield from walk_refs(item)

        missing = []
        for ref in sorted(set(walk_refs(spec))):
            if not ref.startswith("#/"):
                missing.append(ref)
                continue
            cur = spec
            try:
                for part in ref[2:].split("/"):
                    cur = cur[part.replace("~1", "/").replace("~0", "~")]
            except Exception:
                missing.append(ref)

        check(not missing, f"sample-api-contract.yaml resolves all $refs (missing={missing})", failures)
    except Exception as exc:
        check(False, f"sample-api-contract.yaml parses cleanly ({exc})", failures)


def validate_markdown_fences_and_links(failures: list[str]) -> None:
    md_files = sorted(
        p for p in ROOT.rglob("*.md")
        if ".git" not in p.parts and "node_modules" not in p.parts
    )
    for md in md_files:
        text = md.read_text(encoding="utf-8")
        in_fence = False
        for i, line in enumerate(text.splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith("```"):
                in_fence = not in_fence
                continue
            if in_fence:
                continue
            cleaned = re.sub(r"`[^`]*`", "", line)
            for match in re.finditer(r"!?\[([^\]]*)\]\(([^)\s]+)", cleaned):
                target = match.group(2).strip()
                if not target or target.startswith(("http://", "https://", "mailto:", "#")):
                    continue
                rel_part = target.split("#")[0].split("?")[0]
                if not rel_part:
                    continue
                resolved = (md.parent / rel_part).resolve()
                if not resolved.exists():
                    check(False, f"Broken relative link in {md.relative_to(ROOT)}:{i} -> {target}", failures)
        check(not in_fence, f"Balanced markdown code fences: {md.relative_to(ROOT)}", failures)


def validate_python_scripts(failures: list[str]) -> None:
    for py_file in [SKILL_DIR / "scripts" / "release-report.py", Path(__file__)]:
        try:
            source = py_file.read_text(encoding="utf-8")
            compile(source, str(py_file), "exec")
            check(True, f"Python syntax valid: {py_file.relative_to(ROOT)}", failures)
        except Exception as exc:
            check(False, f"Python syntax valid: {py_file.relative_to(ROOT)} ({exc})", failures)


def main() -> int:
    failures: list[str] = []
    validate_structure(failures)
    validate_skill_manifest(failures)
    validate_json_and_csv(failures)
    validate_openapi_yaml(failures)
    validate_markdown_fences_and_links(failures)
    validate_python_scripts(failures)

    print()
    if failures:
        print(f"[FAIL] {len(failures)} validation check(s) failed.")
        return 1
    print("[PASS] All repository and skill validation checks passed!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
