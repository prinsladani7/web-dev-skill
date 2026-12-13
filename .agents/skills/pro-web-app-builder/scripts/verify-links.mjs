#!/usr/bin/env node
// verify-links.mjs — Verify all links in markdown files
// Usage: node scripts/verify-links.mjs [--path PATH | --root PATH] [--skip-external] [--ci]
// Exit codes: 0 = all valid, 1 = broken links found, 2 = usage error

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const SKILL_ROOT = path.resolve(__dirname, '..');

function findRepoRoot(startDir) {
  let dir = startDir;
  while (true) {
    if (fs.existsSync(path.join(dir, '.git'))) return dir;
    const parent = path.dirname(dir);
    if (parent === dir) return startDir;
    dir = parent;
  }
}

const PROJECT_ROOT = findRepoRoot(SKILL_ROOT);

const COLORS = {
  RED: '\x1b[0;31m',
  GREEN: '\x1b[0;32m',
  YELLOW: '\x1b[1;33m',
  BLUE: '\x1b[0;34m',
  CYAN: '\x1b[0;36m',
  NC: '\x1b[0m'
};

function logInfo(msg) { console.log(`${COLORS.BLUE}[INFO]${COLORS.NC} ${msg}`); }
function logPass(msg) { console.log(`${COLORS.GREEN}[PASS]${COLORS.NC} ${msg}`); }
function logWarn(msg) { console.log(`${COLORS.YELLOW}[WARN]${COLORS.NC} ${msg}`); }
function logFail(msg) { console.log(`${COLORS.RED}[FAIL]${COLORS.NC} ${msg}`); }

const DEFAULT_EXCLUDE = [
  'node_modules',
  '.git',
  'dist',
  'build',
  '.next',
  '.vercel',
  'coverage',
  '.turbo',
  '*.log',
  '*.lock'
];

const EXAMPLE_DOMAINS = [
  'example.com',
  'teamworkspace.app',
  'github.com/org/'
];

const DEFAULT_TIMEOUT = 10000;
const DEFAULT_CONCURRENCY = 10;

async function parseArgs() {
  const args = process.argv.slice(2);
  const options = {
    fix: false,
    ci: false,
    skipExternal: false,
    scanPath: SKILL_ROOT,
    exclude: [...DEFAULT_EXCLUDE],
    timeout: DEFAULT_TIMEOUT,
    concurrency: DEFAULT_CONCURRENCY,
    verbose: false,
    allowRedirects: true,
    checkAnchors: true,
    allowLocalhost: false,
    userAgent: 'pro-web-app-builder-link-checker/1.0'
  };

  for (let i = 0; i < args.length; i++) {
    const arg = args[i];
    switch (arg) {
      case '--fix':
        options.fix = true;
        break;
      case '--ci':
        options.ci = true;
        break;
      case '--skip-external':
      case '--offline':
        options.skipExternal = true;
        break;
      case '--path':
      case '--root':
        if (i + 1 >= args.length) {
          console.error(`Missing value for ${arg}`);
          process.exit(2);
        }
        options.scanPath = path.resolve(args[++i]);
        break;
      case '--exclude':
        options.exclude.push(args[++i]);
        break;
      case '--timeout':
        options.timeout = parseInt(args[++i], 10);
        break;
      case '--concurrency':
        options.concurrency = parseInt(args[++i], 10);
        break;
      case '--verbose':
        options.verbose = true;
        break;
      case '--no-redirects':
        options.allowRedirects = false;
        break;
      case '--no-anchors':
        options.checkAnchors = false;
        break;
      case '--allow-localhost':
        options.allowLocalhost = true;
        break;
      case '--help':
        printUsage();
        process.exit(0);
      default:
        console.error(`Unknown option: ${arg}`);
        printUsage();
        process.exit(2);
    }
  }

  return options;
}

function printUsage() {
  console.log(`
Usage: node verify-links.mjs [options]

Options:
  --path PATH        Directory to scan (default: skill root)
  --root PATH        Alias for --path
  --skip-external    Skip external HTTP/HTTPS requests (offline/CI check)
  --offline          Alias for --skip-external
  --ci               CI mode: exit 1 on any broken link
  --exclude PATTERN  Additional glob pattern to exclude
  --timeout MS       Request timeout in ms (default: 10000)
  --concurrency N    Max concurrent requests (default: 10)
  --verbose          Verbose output
  --no-redirects     Don't follow redirects
  --no-anchors       Don't check anchor links (#section)
  --allow-localhost  Allow localhost/127.0.0.1 links
  --help             Show this help
`);
}

function shouldExclude(filePath, scanPath, excludePatterns) {
  const relative = path.relative(scanPath, filePath);
  const parts = relative.split(path.sep);
  return excludePatterns.some(pattern => {
    if (pattern.includes('*')) {
      const regex = new RegExp('^' + pattern.replace(/\./g, '\\.').replace(/\*/g, '.*') + '$');
      return regex.test(path.basename(filePath)) || regex.test(relative);
    }
    return parts.includes(pattern) || relative === pattern;
  });
}

function findMarkdownFiles(scanPath, excludePatterns) {
  const files = [];

  function walk(dir) {
    const entries = fs.readdirSync(dir, { withFileTypes: true });
    for (const entry of entries) {
      const fullPath = path.join(dir, entry.name);
      if (shouldExclude(fullPath, scanPath, excludePatterns)) continue;

      if (entry.isDirectory()) {
        walk(fullPath);
      } else if (entry.isFile() && (entry.name.endsWith('.md') || entry.name.endsWith('.mdx'))) {
        files.push(fullPath);
      }
    }
  }

  walk(scanPath);
  return files.sort();
}

function slugifyHeading(heading) {
  return heading
    .toLowerCase()
    .trim()
    .replace(/`([^`]+)`/g, '$1')
    .replace(/\[([^\]]+)\]\([^)]+\)/g, '$1')
    .replace(/[^\w\s-]/g, '')
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '');
}

function extractHeadingAnchors(content) {
  const anchors = new Set();
  const counts = new Map();
  let inFence = false;

  for (const line of content.split(/\r?\n/)) {
    if (line.trim().startsWith('```')) {
      inFence = !inFence;
      continue;
    }
    if (inFence) continue;

    const headingMatch = line.match(/^#{1,6}\s+(.+?)\s*(?:\{#([^}]+)\})?\s*$/);
    if (headingMatch) {
      if (headingMatch[2]) {
        anchors.add(headingMatch[2].toLowerCase());
      }
      const baseSlug = slugifyHeading(headingMatch[1]);
      if (baseSlug) {
        const seen = counts.get(baseSlug) || 0;
        const slug = seen === 0 ? baseSlug : `${baseSlug}-${seen}`;
        counts.set(baseSlug, seen + 1);
        anchors.add(slug);
      }
    }

    for (const m of line.matchAll(/(?:id|name)=["']([^"']+)["']/gi)) {
      anchors.add(m[1].toLowerCase());
    }
  }

  return anchors;
}

function extractLinks(filePath, content) {
  const links = [];
  const lines = content.split(/\r?\n/);

  const refDefs = new Map();
  for (const match of content.matchAll(/^\[([^\]]+)\]:\s*(\S+)/gm)) {
    refDefs.set(match[1].toLowerCase(), match[2]);
  }

  let inFence = false;

  lines.forEach((line, lineNum) => {
    if (line.trim().startsWith('```')) {
      inFence = !inFence;
      return;
    }
    if (inFence) return;

    // Strip inline code spans so template syntax like `[Link](URL)` isn't treated as a live link
    const cleanLine = line.replace(/`[^`]*`/g, match => ' '.repeat(match.length));

    // Image & Markdown links: !?[text](url)
    for (const mdMatch of cleanLine.matchAll(/(!)?\[([^\]]*)\]\(([^)\s]+)(?:\s+["'][^"']*["'])?\)/g)) {
      const isImage = Boolean(mdMatch[1]);
      links.push({
        file: filePath,
        line: lineNum + 1,
        column: (mdMatch.index || 0) + 1,
        text: mdMatch[2],
        url: mdMatch[3].trim(),
        type: isImage ? 'image' : 'markdown'
      });
    }

    // HTML links: href="url"
    for (const htmlMatch of cleanLine.matchAll(/href=["']([^"']+)["']/gi)) {
      links.push({
        file: filePath,
        line: lineNum + 1,
        column: (htmlMatch.index || 0) + 1,
        text: '',
        url: htmlMatch[1].trim(),
        type: 'html'
      });
    }

    // Reference-style links: [text][ref]
    for (const refMatch of cleanLine.matchAll(/\[([^\]]+)\]\[([^\]]+)\]/g)) {
      const refKey = refMatch[2].toLowerCase();
      if (refDefs.has(refKey)) {
        links.push({
          file: filePath,
          line: lineNum + 1,
          column: (refMatch.index || 0) + 1,
          text: refMatch[1],
          url: refDefs.get(refKey).trim(),
          type: 'reference'
        });
      }
    }
  });

  return links;
}

function isExternalUrl(url) {
  return url.startsWith('http://') || url.startsWith('https://');
}

function isEmailUrl(url) {
  return url.startsWith('mailto:');
}

function isAnchorOnly(url) {
  return url.startsWith('#');
}

function hasScheme(url) {
  return /^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(url);
}

function isExampleUrl(url) {
  return EXAMPLE_DOMAINS.some(domain => url.includes(domain));
}

async function checkLocalLink(link, options, anchorCache) {
  const [rawPath, anchor] = link.url.split('#');
  const filePart = rawPath.split('?')[0];

  const fullPath = filePart
    ? path.resolve(path.dirname(link.file), decodeURIComponent(filePart))
    : link.file;

  if (!fs.existsSync(fullPath)) {
    return {
      valid: false,
      error: `File not found: ${filePart || link.url}`,
      status: 'NOT_FOUND'
    };
  }

  if (anchor && options.checkAnchors) {
    const stat = fs.statSync(fullPath);
    if (stat.isFile() && (fullPath.endsWith('.md') || fullPath.endsWith('.mdx'))) {
      let anchors = anchorCache.get(fullPath);
      if (!anchors) {
        anchors = extractHeadingAnchors(fs.readFileSync(fullPath, 'utf-8'));
        anchorCache.set(fullPath, anchors);
      }
      if (!anchors.has(anchor.toLowerCase())) {
        return {
          valid: false,
          error: `Anchor not found: #${anchor}`,
          status: 'ANCHOR_NOT_FOUND'
        };
      }
    }
  }

  return { valid: true, status: 'OK' };
}

async function checkExternalLink(url, options) {
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), options.timeout);

  try {
    const method = options.allowRedirects ? 'HEAD' : 'GET';
    let response = await fetch(url, {
      method,
      redirect: options.allowRedirects ? 'follow' : 'manual',
      signal: controller.signal,
      headers: { 'User-Agent': options.userAgent }
    });

    if (response.status === 405 || response.status === 403) {
      response = await fetch(url, {
        method: 'GET',
        redirect: options.allowRedirects ? 'follow' : 'manual',
        signal: controller.signal,
        headers: { 'User-Agent': options.userAgent }
      });
    }

    if (response.ok || (response.status >= 300 && response.status < 400 && options.allowRedirects)) {
      return { valid: true, status: response.status, redirected: response.redirected };
    }
    return { valid: false, error: `HTTP ${response.status}`, status: response.status };
  } catch (err) {
    if (err.name === 'AbortError') {
      return { valid: false, error: 'Timeout', status: 'TIMEOUT' };
    }
    return { valid: false, error: err.message, status: 'ERROR' };
  } finally {
    clearTimeout(timeoutId);
  }
}

async function checkEmailLink(url) {
  const email = url.replace('mailto:', '').split('?')[0];
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  const valid = emailRegex.test(email);
  return { valid, status: valid ? 'OK' : 'INVALID_EMAIL', error: valid ? undefined : `Invalid email: ${email}` };
}

async function checkLink(link, options, externalCache, anchorCache) {
  if (!link.url) {
    return { valid: true, status: 'SKIPPED_EMPTY' };
  }

  if (isAnchorOnly(link.url) || !hasScheme(link.url)) {
    return checkLocalLink(link, options, anchorCache);
  }

  if (isExternalUrl(link.url)) {
    if (options.skipExternal) {
      return { valid: true, status: 'SKIPPED_EXTERNAL' };
    }
    if (isExampleUrl(link.url)) {
      return { valid: true, status: 'SKIPPED_EXAMPLE' };
    }
    if (!options.allowLocalhost && (link.url.includes('localhost') || link.url.includes('127.0.0.1'))) {
      return { valid: true, status: 'SKIPPED_LOCALHOST' };
    }
    if (externalCache.has(link.url)) {
      return externalCache.get(link.url);
    }
    const result = await checkExternalLink(link.url, options);
    externalCache.set(link.url, result);
    return result;
  }

  if (isEmailUrl(link.url)) {
    return checkEmailLink(link.url);
  }

  return { valid: false, error: `Unknown protocol: ${link.url}`, status: 'UNKNOWN_PROTOCOL' };
}

async function runLinkChecker(options) {
  logInfo(`Scanning for markdown files in: ${options.scanPath}`);

  const mdFiles = findMarkdownFiles(options.scanPath, options.exclude);
  logInfo(`Found ${mdFiles.length} markdown files`);

  if (mdFiles.length === 0) {
    logWarn('No markdown files found');
    return { total: 0, checked: 0, broken: 0, results: [] };
  }

  const allLinks = [];
  for (const file of mdFiles) {
    const content = fs.readFileSync(file, 'utf-8');
    allLinks.push(...extractLinks(file, content));
  }

  logInfo(`Found ${allLinks.length} links to check`);

  const externalCache = new Map();
  const anchorCache = new Map();
  const results = [];
  let checked = 0;
  let broken = 0;

  for (let i = 0; i < allLinks.length; i += options.concurrency) {
    const batch = allLinks.slice(i, i + options.concurrency);
    const batchResults = await Promise.all(
      batch.map(async (link) => {
        const result = await checkLink(link, options, externalCache, anchorCache);
        checked++;

        const statusIcon = result.valid ? '✓' : '✗';
        const statusColor = result.valid ? COLORS.GREEN : COLORS.RED;
        const displayFile = path.relative(PROJECT_ROOT, link.file) || link.file;

        if (options.verbose || !result.valid) {
          console.log(`  ${statusColor}${statusIcon}${COLORS.NC} ${displayFile}:${link.line} -> ${link.url} [${result.status}]`);
          if (!result.valid && result.error) {
            console.log(`    ${COLORS.RED}Error: ${result.error}${COLORS.NC}`);
          }
        }

        if (!result.valid) broken++;
        return { link, result };
      })
    );
    results.push(...batchResults);
  }

  return { total: allLinks.length, checked, broken, results };
}

async function main() {
  const options = await parseArgs();

  console.log(`${COLORS.BLUE}╔══════════════════════════════════════════╗${COLORS.NC}`);
  console.log(`${COLORS.BLUE}║     pro-web-app-builder Link Checker     ║${COLORS.NC}`);
  console.log(`${COLORS.BLUE}╚══════════════════════════════════════════╝${COLORS.NC}`);
  console.log();

  const summary = await runLinkChecker(options);

  console.log();
  console.log(`${COLORS.BLUE}═══ Summary ═══${COLORS.NC}`);
  console.log(`  Total links:   ${summary.total}`);
  console.log(`  Checked:       ${summary.checked}`);
  console.log(`  ${summary.broken > 0 ? COLORS.RED : COLORS.GREEN}Broken:        ${summary.broken}${COLORS.NC}`);
  console.log(`  ${summary.checked - summary.broken > 0 ? COLORS.GREEN : ''}Passed:        ${summary.checked - summary.broken}${COLORS.NC}`);

  if (summary.broken > 0) {
    console.log();
    logFail(`${summary.broken} broken link(s) found`);
    process.exit(1);
  }

  logPass('All links valid!');
  process.exit(0);
}

main().catch(err => {
  console.error(`${COLORS.RED}Fatal error:${COLORS.NC}`, err);
  process.exit(2);
});
