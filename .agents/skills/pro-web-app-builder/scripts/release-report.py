#!/usr/bin/env python3
# release-report.py — Generate release report from git history and CI data
# Usage: python scripts/release-report.py [--version VERSION] [--since TAG] [--format FORMAT] [--output FILE]
# Exit codes: 0 = success, 1 = error, 2 = usage error

import argparse
import json
import re
import subprocess
import sys
from dataclasses import dataclass, asdict
from datetime import datetime, timezone
from pathlib import Path
from typing import Optional, List, Dict, Any

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")


class Colors:
    RED = '\033[0;31m'
    GREEN = '\033[0;32m'
    YELLOW = '\033[1;33m'
    BLUE = '\033[0;34m'
    CYAN = '\033[0;36m'
    BOLD = '\033[1m'
    NC = '\033[0m'


def log_info(msg): print(f"{Colors.BLUE}[INFO]{Colors.NC} {msg}", file=sys.stderr)
def log_pass(msg): print(f"{Colors.GREEN}[PASS]{Colors.NC} {msg}", file=sys.stderr)
def log_warn(msg): print(f"{Colors.YELLOW}[WARN]{Colors.NC} {msg}", file=sys.stderr)
def log_fail(msg): print(f"{Colors.RED}[FAIL]{Colors.NC} {msg}", file=sys.stderr)


@dataclass
class Commit:
    hash: str
    short_hash: str
    author: str
    email: str
    date: str
    subject: str
    body: str
    type: str
    scope: str
    breaking: bool
    pr_number: Optional[str]


@dataclass
class ReleaseReport:
    version: str
    date: str
    previous_version: Optional[str]
    commits: List[Commit]
    stats: Dict[str, Any]
    contributors: List[str]
    breaking_changes: List[str]
    features: List[str]
    fixes: List[str]
    docs: List[str]
    chores: List[str]
    performance: List[str]
    security: List[str]


class GitAnalyzer:
    def __init__(self, repo_path: Path):
        self.repo_path = repo_path

    def run_git(self, args: List[str]) -> str:
        result = subprocess.run(
            ['git', '-C', str(self.repo_path)] + args,
            capture_output=True, text=True, encoding='utf-8', errors='replace', check=False
        )
        if result.returncode != 0:
            raise RuntimeError(f"Git command failed: {' '.join(args)}\n{result.stderr}")
        return result.stdout.strip('\r\n')

    def has_commits(self) -> bool:
        result = subprocess.run(
            ['git', '-C', str(self.repo_path), 'rev-parse', '--verify', 'HEAD'],
            capture_output=True, text=True, check=False
        )
        return result.returncode == 0

    def get_tags(self) -> List[str]:
        """Get all tags sorted by version."""
        output = self.run_git(['tag', '--sort=-v:refname'])
        return [t for t in output.split('\n') if t] if output else []

    def get_commits_between(self, since: Optional[str], until: str = 'HEAD') -> List[Commit]:
        """Get commits in range (all commits up to until when since is None)."""
        if not self.has_commits():
            return []

        rec_sep = '\x1e'
        field_sep = '\x1f'
        fmt = '%H%x1f%h%x1f%an%x1f%ae%x1f%aI%x1f%s%x1f%b%x1e'
        rev_range = f'{since}..{until}' if since else until
        output = self.run_git(['log', rev_range, f'--pretty=format:{fmt}', '--no-merges'])
        if not output:
            return []

        commits = []
        for record in output.split(rec_sep):
            record = record.strip('\r\n')
            if not record:
                continue
            parts = record.split(field_sep, 6)
            if len(parts) < 7:
                continue
            hash_full, short_hash, author, email, date, subject, body = parts
            commits.append(self.parse_commit(hash_full, short_hash, author, email, date, subject, body))
        return commits

    def parse_commit(self, hash_full: str, short_hash: str, author: str, email: str,
                     date: str, subject: str, body: str) -> Commit:
        """Parse conventional commit format."""
        pattern = r'^(\w+)(\(([^)]+)\))?(!)?:\s*(.+)$'
        match = re.match(pattern, subject)

        if match:
            commit_type = match.group(1)
            scope = match.group(3) or ''
            breaking = bool(match.group(4)) or ('BREAKING CHANGE:' in body)
            subject_clean = match.group(5)
        else:
            commit_type = 'chore'
            scope = ''
            breaking = 'BREAKING CHANGE:' in body
            subject_clean = subject

        pr_number = None
        pr_match = re.search(r'\(#(\d+)\)', subject + ' ' + body)
        if pr_match:
            pr_number = pr_match.group(1)

        return Commit(
            hash=hash_full,
            short_hash=short_hash,
            author=author,
            email=email,
            date=date,
            subject=subject_clean,
            body=body.strip(),
            type=commit_type,
            scope=scope,
            breaking=breaking,
            pr_number=pr_number
        )

    def get_current_version(self) -> Optional[str]:
        """Get current version from package.json or latest tag."""
        pkg_path = self.repo_path / 'package.json'
        if pkg_path.exists():
            try:
                pkg = json.loads(pkg_path.read_text(encoding='utf-8'))
                if pkg.get('version'):
                    return pkg['version']
            except Exception:
                pass

        tags = self.get_tags()
        if tags:
            return tags[0].lstrip('v')
        return None

    def get_contributors(self, since: Optional[str], until: str = 'HEAD') -> List[str]:
        """Get unique contributors in range."""
        if not self.has_commits():
            return []
        rev_range = f'{since}..{until}' if since else until
        output = self.run_git(['log', rev_range, '--pretty=format:%an <%ae>', '--no-merges'])
        if not output:
            return []
        return sorted(set(line for line in output.split('\n') if line))


class ReleaseReportGenerator:
    def __init__(self, repo_path: Path):
        self.analyzer = GitAnalyzer(repo_path)

    def generate(self, version: Optional[str] = None, since: Optional[str] = None) -> ReleaseReport:
        """Generate release report."""
        if not version:
            version = self.analyzer.get_current_version() or 'unreleased'

        if since is None:
            tags = self.analyzer.get_tags()
            if len(tags) >= 2:
                since = tags[1]
            elif len(tags) == 1:
                since = tags[0]

        log_info(f"Generating report for version {version} ({'since ' + since if since else 'initial history'})")

        commits = self.analyzer.get_commits_between(since, 'HEAD')
        contributors = self.analyzer.get_contributors(since, 'HEAD')

        features, fixes, docs, chores, performance, security, breaking_changes = [], [], [], [], [], [], []

        for commit in commits:
            entry = f"- {commit.subject} ({commit.short_hash})"
            if commit.pr_number:
                entry += f" [#{commit.pr_number}]"

            if commit.breaking:
                breaking_changes.append(entry)

            if commit.type == 'feat':
                features.append(entry)
            elif commit.type == 'fix':
                fixes.append(entry)
            elif commit.type == 'docs':
                docs.append(entry)
            elif commit.type == 'perf':
                performance.append(entry)
            elif commit.type == 'security':
                security.append(entry)
            else:
                chores.append(entry)

        stats = {
            'total_commits': len(commits),
            'features': len(features),
            'fixes': len(fixes),
            'docs': len(docs),
            'chores': len(chores),
            'performance': len(performance),
            'security': len(security),
            'breaking_changes': len(breaking_changes),
            'contributors': len(contributors),
            'date_range': {
                'since': since or 'root',
                'until': 'HEAD'
            }
        }

        return ReleaseReport(
            version=version,
            date=datetime.now(timezone.utc).isoformat(),
            previous_version=since.lstrip('v') if since else None,
            commits=commits,
            stats=stats,
            contributors=contributors,
            breaking_changes=breaking_changes,
            features=features,
            fixes=fixes,
            docs=docs,
            chores=chores,
            performance=performance,
            security=security
        )

    def render_markdown(self, report: ReleaseReport) -> str:
        lines = [
            f"# Release {report.version}",
            f"*Released: {datetime.fromisoformat(report.date).strftime('%B %d, %Y')}*",
            ""
        ]

        if report.previous_version:
            lines.append(f"**Previous version:** {report.previous_version}")
            lines.append("")

        s = report.stats
        lines.extend([
            "## Summary",
            "",
            f"- **Total commits:** {s['total_commits']}",
            f"- **Contributors:** {s['contributors']}",
            f"- **Features:** {s['features']} | **Fixes:** {s['fixes']} | **Docs:** {s['docs']} | **Performance:** {s['performance']} | **Security:** {s['security']} | **Chores:** {s['chores']}"
        ])
        if s['breaking_changes'] > 0:
            lines.append(f"- ⚠️ **Breaking changes:** {s['breaking_changes']}")
        lines.append("")

        sections = [
            ("## ⚠️ Breaking Changes", report.breaking_changes),
            ("## ✨ Features", report.features),
            ("## 🐛 Bug Fixes", report.fixes),
            ("## ⚡ Performance", report.performance),
            ("## 🔒 Security", report.security),
            ("## 📚 Documentation", report.docs),
            ("## 🔧 Internal / Maintenance", report.chores),
        ]
        for heading, items in sections:
            if items:
                lines.extend([heading, "", *items, ""])

        if report.contributors:
            lines.extend(["## 👥 Contributors", ""])
            lines.extend([f"- {c}" for c in report.contributors])
            lines.append("")

        lines.extend(["## 📝 Full Commit List", ""])
        for commit in report.commits:
            pr = f" [#{commit.pr_number}]" if commit.pr_number else ""
            scope = f"({commit.scope})" if commit.scope else ""
            breaking = " **BREAKING**" if commit.breaking else ""
            lines.append(f"- `{commit.short_hash}` {commit.type}{scope}: {commit.subject}{pr}{breaking}")
        lines.append("")

        return '\n'.join(lines)

    def render_json(self, report: ReleaseReport) -> str:
        return json.dumps(asdict(report), indent=2, default=str)

    def render_changelog(self, report: ReleaseReport) -> str:
        lines = [
            f"## [{report.version}] - {datetime.fromisoformat(report.date).strftime('%Y-%m-%d')}",
            ""
        ]
        sections = [
            ("### ⚠️ Breaking Changes", report.breaking_changes),
            ("### Added", report.features),
            ("### Fixed", report.fixes),
            ("### Performance", report.performance),
            ("### Security", report.security),
            ("### Documentation", report.docs),
        ]
        for heading, items in sections:
            if items:
                lines.extend([heading, *items, ""])
        return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(
        description='Generate release report from git history',
        formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument('--version', help='Version being released (default: from package.json or latest tag)')
    parser.add_argument('--since', help='Git tag/commit to compare from (default: previous tag or full history)')
    parser.add_argument('--format', choices=['markdown', 'json', 'changelog'], default='markdown',
                        help='Output format (default: markdown)')
    parser.add_argument('--output', '-o', help='Output file (default: stdout)')
    parser.add_argument('--repo', help='Repository path (default: current directory)')

    args = parser.parse_args()
    repo_path = Path(args.repo).resolve() if args.repo else Path.cwd()

    if not (repo_path / '.git').exists():
        log_fail(f"Not a git repository: {repo_path}")
        sys.exit(1)

    try:
        generator = ReleaseReportGenerator(repo_path)
        report = generator.generate(version=args.version, since=args.since)

        if args.format == 'json':
            output = generator.render_json(report)
        elif args.format == 'changelog':
            output = generator.render_changelog(report)
        else:
            output = generator.render_markdown(report)

        if args.output:
            output_path = Path(args.output).resolve()
            output_path.write_text(output, encoding='utf-8')
            log_pass(f"Report written to {output_path}")
        else:
            print(output)
    except Exception as e:
        log_fail(f"Error generating report: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
