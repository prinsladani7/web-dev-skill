# SEO and Performance Standards

## Core Web Vitals Targets (Mandatory)

| Metric | Target | Measurement | Poor Threshold |
|--------|--------|-------------|----------------|
| **LCP** (Largest Contentful Paint) | ≤ 2.5 s | 75th percentile page load | > 4.0 s |
| **INP** (Interaction to Next Paint) | ≤ 200 ms | 75th percentile interactions | > 500 ms |
| **CLS** (Cumulative Layout Shift) | ≤ 0.1 | 75th percentile page load | > 0.25 |
| **TTFB** (Time to First Byte) | ≤ 800 ms | Server response | > 1.8 s |
| **FCP** (First Contentful Paint) | ≤ 1.8 s | 75th percentile page load | > 3.0 s |
| **TBT** (Total Blocking Time) | ≤ 200 ms | Lab measurement | > 600 ms |

## SEO Technical Foundation

### Crawlability & Indexability
- **robots.txt** — Allow all public paths; disallow admin, private, duplicate, search result, filter/sort URLs
- **XML Sitemap** — Auto-generated, includes all canonical URLs, lastmod, changefreq, priority; submit to Search Console
- **Canonical URLs** — Self-referencing canonical on every page; handle pagination (rel=prev/next or View All), parameters, AMP, hreflang
- **Noindex Strategy** — Apply to: internal search results, thank you pages after conversion, duplicate content, staging, auth-required pages, low-value filter combinations
- **Crawl Budget** — Block parameter facets that create infinite combinations; use URL parameters tool in Search Console

### On-Page SEO
- **Title Tag** — Unique, descriptive, 50-60 chars, primary keyword near front, brand at end
- **Meta Description** — Unique, 150-160 chars, compelling CTA, reflects page content
- **Heading Structure** — Single H1 per page; logical H2-H6 hierarchy; keywords in headings naturally
- **Semantic HTML** — `<main>`, `<article>`, `<section>`, `<nav>`, `<aside>`, `<header>`, `<footer>`
- **Images** — Descriptive `alt` text; WebP/AVIF with fallbacks; width/height attributes; lazy-load below fold
- **Structured Data** — JSON-LD for: Organization, WebSite, BreadcrumbList, Product, Article, FAQPage, HowTo, LocalBusiness, Event, JobPosting, Review, SoftwareApplication

### Technical SEO
- **HTTPS** — Valid TLS, HSTS, secure cookies, no mixed content
- **Page Speed** — Meet Core Web Vitals; enable compression (Brotli/Gzip); leverage browser caching; minimize render-blocking resources
- **Mobile-First** — Responsive design; touch targets ≥48dp; readable text without zoom; no horizontal scroll; same content mobile/desktop
- **Internationalization** — `hreflang` for multilingual/multi-regional; `x-default`; language/region in HTML lang attribute
- **JavaScript SEO** — Ensure critical content renders without JS or use SSR/SSG; test with URL Inspection Tool

## Performance Engineering

### Rendering Strategy Selection

| Strategy | Use When | SEO Impact | Performance Profile |
|----------|----------|------------|---------------------|
| **SSG** (Static Site Generation) | Content rarely changes, known at build | Excellent — pure HTML | Fastest TTFB, cacheable globally |
| **SSR** (Server-Side Rendering) | Personalized, auth-gated, frequently changing | Good — HTML on request | Dynamic TTFB, cache with care |
| **ISR** (Incremental Static Regeneration) | Semi-dynamic, periodic updates acceptable | Good — stale-while-revalidate | Near-SSG speed with freshness |
| **CSR** (Client-Side Rendering) | App-like, behind auth, no SEO need | Poor — empty shell initially | Fast navigation after load, slow FCP |
| **Edge/Streaming** | Global low-latency, personalization | Good — streamed HTML | Low TTFB worldwide |

### Asset Optimization
- **Images** — Responsive `<picture>` with WebP/AVIF; `srcset`/`sizes`; explicit dimensions; priority hint for LCP image; lazy-load non-LCP
- **Fonts** — Subset; `font-display: swap`; preload critical; WOFF2 only; self-host or reliable CDN
- **CSS** — Critical CSS inlined; non-critical deferred; remove unused; minify; avoid @import chains
- **JavaScript** — Code-split by route; tree-shake; remove dead code; defer non-critical; avoid large framework bundles for simple pages
- **Third-Party** — Audit every script; self-host where possible; load async/defer; use `partytown` for off-main-thread; set resource hints (preconnect, dns-prefetch)

### Caching Strategy
- **Static Assets** — Immutable cache keys (content hash); `Cache-Control: public, max-age=31536000, immutable`
- **HTML/SSR** — `Cache-Control: public, max-age=0, must-revalidate` or stale-while-revalidate
- **API Responses** — Cache-Control per endpoint; ETag/Last-Modified; avoid caching authenticated responses
- **Service Worker** — Offline shell; cache-first for static; network-first for API; background sync for mutations

### Resource Hints
```html
<!-- Critical origins -->
<link rel="preconnect" href="https://api.example.com" crossorigin>
<link rel="dns-prefetch" href="https://cdn.example.com">

<!-- Critical resources -->
<link rel="preload" as="style" href="/critical.css">
<link rel="preload" as="font" type="font/woff2" href="/font.woff2" crossorigin>
<link rel="preload" as="image" href="/hero.webp">

<!-- Prefetch likely next pages -->
<link rel="prefetch" href="/dashboard">
<link rel="prerender" href="/pricing"> <!-- Use sparingly -->
```

## Performance Budgets (Enforce in CI)

| Budget | Target | Tool |
|--------|--------|------|
| Total JS (gzipped) | ≤ 170 KB | webpack/bundle analyzer |
| Total CSS (gzipped) | ≤ 50 KB | build output |
| Total Image Weight (page) | ≤ 500 KB | Lighthouse |
| Third-Party JS (main thread) | ≤ 50 KB | Lighthouse |
| Request Count (page) | ≤ 50 | DevTools |
| DOM Size | ≤ 1500 nodes | Lighthouse |
| Main Thread Blocking | ≤ 200 ms | Lighthouse |

## Lighthouse CI Thresholds

```yaml
# .github/workflows/lighthouse.yml
ci:
  collect:
    numberOfRuns: 3
    settings:
      budgets:
        - resourceType: total
          budget: 300 # KB
        - resourceType: script
          budget: 170
        - resourceType: css
          budget: 50
        - resourceType: image
          budget: 500
        - resourceType: third-party
          budget: 50
  assert:
    assertions:
      - category: performance
        score: '>= 0.9'
      - category: accessibility
        score: '>= 0.95'
      - category: best-practices
        score: '>= 0.9'
      - category: seo
        score: '>= 0.95'
      - metric: LCP
        threshold: 2500 # ms
      - metric: INP
        threshold: 200
      - metric: CLS
        threshold: 0.1
```

## Search Console & Monitoring

- **Coverage Report** — Monitor indexed vs excluded; fix "Crawled but not indexed," "Duplicate without canonical"
- **Core Web Vitals Report** — Track field data (CrUX); investigate URL groups failing thresholds
- **Performance Report** — Lab data trends; correlate with deployments
- **Enhancement Reports** — Structured data errors, AMP, mobile usability
- **Manual Actions / Security Issues** — Immediate response required

## A/B Testing & SEO

- Use server-side or edge experimentation to avoid cloaking
- Googlebot must see same content variant consistently
- Use `rel="canonical"` to original; no `noindex` on test variants
- Limit test duration; avoid testing title/meta on high-traffic pages

## Migration Checklist

- [ ] Inventory all URLs (crawl, sitemap, analytics, Search Console)
- [ ] Map old URLs → new URLs (1:1 where possible)
- [ ] Implement 301 redirects at edge/server (not client)
- [ ] Preserve title, meta, headings, structured data, content
- [ ] Update internal links, sitemaps, canonicals, hreflang
- [ ] Submit new sitemap; request indexing for priority pages
- [ ] Monitor 404s, redirect chains, index coverage, rankings, traffic for 90 days
- [ ] Keep old domain/hosting alive for redirects during transition

## Performance Testing Tools

| Tool | Purpose | Integration |
|------|---------|-------------|
| Lighthouse CI | Automated lab testing in PR/CI | GitHub Actions, GitLab CI |
| WebPageTest | Deep-dive, multi-location, real devices | API, CI plugin |
| Chrome DevTools Performance | Local profiling, flame charts | Manual |
| CrUX Dashboard / BigQuery | Field data (real user) | Looker Studio, custom queries |
| SpeedCurve / Calibre / Treo | Continuous monitoring, budgets | SaaS, alerting |
| Bundle Analyzer | JS/CSS size breakdown | Build-time |
| Knip / Unused | Dead code detection | CI |