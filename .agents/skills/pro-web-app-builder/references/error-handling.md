# Error Handling Standards

## RFC 7807 Problem Details (Mandatory Response Format)

All API error responses MUST follow RFC 7807 (application/problem+json):

```json
{
  "type": "https://api.example.com/errors/validation-failed",
  "title": "Validation Failed",
  "status": 422,
  "detail": "The request body failed validation. See 'errors' for specifics.",
  "instance": "/api/v1/users/123",
  "errors": [
    { "field": "email", "code": "invalid_format", "message": "Must be a valid email address" },
    { "field": "password", "code": "too_short", "message": "Must be at least 12 characters" }
  ],
  "requestId": "req_abc123",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

### Required Fields
| Field | Required | Description |
|-------|----------|-------------|
| `type` | Yes | URI identifying the error type (stable, documentable, resolvable to docs) |
| `title` | Yes | Short, human-readable summary (same for same type) |
| `status` | Yes | HTTP status code (matches response status) |
| `detail` | Yes | Human-readable explanation specific to this occurrence |
| `instance` | Yes | URI reference to the specific occurrence (request path + ID) |
| `requestId` | Yes | Correlation ID for tracing (matches logging/tracing) |
| `timestamp` | Yes | ISO 8601 UTC timestamp of error generation |
| `errors` | No | Array of field-level errors (for validation) |

### Standard Error Types (Define Per Project)

| Type URI | Title | Status | When to Use |
|----------|-------|--------|-------------|
| `.../errors/validation-failed` | Validation Failed | 422 | Request body/query params fail schema/business rules |
| `.../errors/unauthorized` | Unauthorized | 401 | Missing/invalid/expired authentication |
| `.../errors/forbidden` | Forbidden | 403 | Authenticated but insufficient permissions |
| `.../errors/not-found` | Not Found | 404 | Resource doesn't exist or access denied (no enumeration) |
| `.../errors/conflict` | Conflict | 409 | Resource conflict (duplicate, version mismatch, state) |
| `.../errors/rate-limited` | Rate Limited | 429 | Too many requests; include `Retry-After` header |
| `.../errors/internal` | Internal Server Error | 500 | Unexpected server error (no details leaked) |
| `.../errors/unavailable` | Service Unavailable | 503 | Temporary capacity/maintenance; include `Retry-After` |
| `.../errors/payment-required` | Payment Required | 402 | Quota exceeded, subscription needed, payment failed |
| `.../errors/precondition-failed` | Precondition Failed | 412 | If-Match/If-None-Match mismatch, concurrency conflict |

## HTTP Status Code Usage

| Code | Meaning | RFC 7807 Type | Body Required |
|------|---------|---------------|---------------|
| 200 | OK | — | Success response |
| 201 | Created | — | Created resource |
| 202 | Accepted | — | Async operation started |
| 204 | No Content | — | None (empty body) |
| 400 | Bad Request | `.../errors/bad-request` | Yes (malformed JSON, missing required header) |
| 401 | Unauthorized | `.../errors/unauthorized` | Yes (WWW-Authenticate header + RFC 7807 body) |
| 403 | Forbidden | `.../errors/forbidden` | Yes |
| 404 | Not Found | `.../errors/not-found` | Yes (but no resource existence leak) |
| 405 | Method Not Allowed | `.../errors/method-not-allowed` | Yes (Allow header) |
| 409 | Conflict | `.../errors/conflict` | Yes |
| 412 | Precondition Failed | `.../errors/precondition-failed` | Yes |
| 413 | Payload Too Large | `.../errors/payload-too-large` | Yes (max size in detail) |
| 415 | Unsupported Media Type | `.../errors/unsupported-media-type` | Yes |
| 422 | Unprocessable Content | `.../errors/validation-failed` | Yes (with `errors` array) |
| 429 | Too Many Requests | `.../errors/rate-limited` | Yes (Retry-After header) |
| 500 | Internal Server Error | `.../errors/internal` | Yes (opaque detail only) |
| 502 | Bad Gateway | `.../errors/upstream-failure` | Yes |
| 503 | Service Unavailable | `.../errors/unavailable` | Yes (Retry-After header) |
| 504 | Gateway Timeout | `.../errors/timeout` | Yes |

## Error Handling Principles

### 1. Never Leak Internal Details
- ❌ Stack traces, file paths, line numbers, SQL queries, config values
- ❌ Database constraint names, internal service names, third-party error codes
- ✅ Opaque correlation IDs (`requestId`), user-actionable messages, documented error types

### 2. Consistent Error Shape Across All Endpoints
- Single error-handling middleware for all routes
- No ad-hoc error responses; every error goes through the formatter
- GraphQL: `extensions.code` + `extensions.requestId` mirroring RFC 7807
- gRPC: `google.rpc.Status` with `details` containing problem JSON

### 3. Distinguish Client vs Server Errors
- **4xx** — Client can fix (bad input, auth, permissions, conflicts, rate limits)
- **5xx** — Server must fix (bugs, dependency failures, capacity, configuration)

### 4. Idempotency and Retry Safety
- 429, 503, 504 MUST include `Retry-After` header (seconds or HTTP-date)
- 5xx errors on idempotent endpoints (GET, PUT, DELETE) are safely retryable
- 5xx on non-idempotent (POST) — client MUST use idempotency key to retry safely

### 5. Validation Errors — Field-Level Granularity
```json
{
  "type": "https://api.example.com/errors/validation-failed",
  "title": "Validation Failed",
  "status": 422,
  "detail": "3 validation errors",
  "instance": "/api/v1/users",
  "errors": [
    { "field": "email", "code": "unique_violation", "message": "Email already registered" },
    { "field": "age", "code": "out_of_range", "message": "Must be between 13 and 120" },
    { "field": "address.zip", "code": "invalid_format", "message": "Invalid postal code for country" }
  ],
  "requestId": "req_abc123",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

## Client-Side Error Handling

### React/Next.js Pattern
```typescript
// lib/api-client.ts
class ApiError extends Error {
  constructor(
    public readonly problem: ProblemDetails,
    public readonly response: Response
  ) {
    super(problem.detail);
    this.name = 'ApiError';
  }
  
  get fieldErrors(): FieldError[] {
    return this.problem.errors ?? [];
  }
  
  getFieldError(field: string): FieldError | undefined {
    return this.fieldErrors.find(e => e.field === field);
  }
}

async function apiRequest<T>(url: string, options: RequestInit = {}): Promise<T> {
  const res = await fetch(url, {
    ...options,
    headers: { 'Content-Type': 'application/json', ...options.headers },
  });
  
  if (!res.ok) {
    const problem = await res.json() as ProblemDetails;
    throw new ApiError(problem, res);
  }
  
  if (res.status === 204) return undefined as T;
  return res.json();
}

// Usage in components
try {
  await apiRequest('/api/users', { method: 'POST', body: JSON.stringify(data) });
} catch (e) {
  if (e instanceof ApiError) {
    if (e.problem.status === 422) {
      // Set field errors on form
      e.fieldErrors.forEach(err => form.setError(err.field, { message: err.message }));
    } else if (e.problem.status === 401) {
      // Redirect to login with return URL
    } else {
      // Show toast with e.problem.detail
    }
  }
}
```

### Toast/Notification Mapping
| Error Type | User Message | Action |
|------------|--------------|--------|
| 401 | "Please sign in to continue" | Redirect to login |
| 403 | "You don't have permission for this action" | Dismiss |
| 404 | "We couldn't find that resource" | Link to search/home |
| 409 | "This was modified by someone else. Please refresh." | Refresh button |
| 422 | "Please check the highlighted fields" | Focus first error |
| 429 | "Too many requests. Please wait a moment." | Auto-retry after Retry-After |
| 500 | "Something went wrong. We've been notified." | Report link + correlation ID |
| 503 | "Service temporarily unavailable. Retrying..." | Auto-retry with backoff |

## Logging and Observability

### Structured Error Log Entry
```json
{
  "timestamp": "2024-01-15T10:30:00.123Z",
  "level": "ERROR",
  "logger": "api.users.create",
  "message": "Failed to create user",
  "requestId": "req_abc123",
  "traceId": "trace_xyz789",
  "spanId": "span_def456",
  "userId": "user_123",
  "tenantId": "tenant_456",
  "error": {
    "type": "https://api.example.com/errors/conflict",
    "title": "Conflict",
    "status": 409,
    "detail": "Email already exists",
    "code": "ER_DUP_ENTRY",
    "constraint": "users_email_unique"
  },
  "context": {
    "method": "POST",
    "path": "/api/v1/users",
    "ip": "203.0.113.42",
    "userAgent": "Mozilla/5.0...",
    "input": { "email": "user@example.com", "name": "John" }
  }
}
```

### Log Redaction Rules
- **Always Redact**: passwords, tokens, API keys, credit cards, SSN, PII in request bodies
- **Hash for Correlation**: email → `sha256(email)[:8]`, user ID → `user_<hash>`
- **Keep**: requestId, traceId, error type, status, timing, non-sensitive context

### Alerting on Errors
| Pattern | Alert Level | Action |
|---------|-------------|--------|
| 5xx rate > 1% for 2m | Page (SEV-2) | On-call investigates |
| Specific error type spike (e.g., 409 on payments) | Ticket | Team investigates |
| New error type not in catalog | Ticket | Add to catalog + docs |
| Validation error rate > 10% | Log only | Monitor for UX issues |

## Error Catalog (Maintain Per Project)

Document every error type in a machine-readable catalog:

```yaml
# errors/catalog.yaml
- type: "https://api.example.com/errors/validation-failed"
  title: "Validation Failed"
  status: 422
  description: "Request payload failed schema or business validation"
  fields: [errors[]]
  docs: "https://docs.example.com/errors/validation-failed"
  retryable: false
  clientAction: "Correct highlighted fields and resubmit"

- type: "https://api.example.com/errors/rate-limited"
  title: "Rate Limited"
  status: 429
  description: "Too many requests from this client"
  headers: [Retry-After]
  docs: "https://docs.example.com/errors/rate-limited"
  retryable: true
  clientAction: "Wait Retry-After seconds and retry with exponential backoff"

- type: "https://api.example.com/errors/payment-failed"
  title: "Payment Failed"
  status: 402
  description: "Payment provider declined the transaction"
  fields: [providerCode, providerMessage]
  docs: "https://docs.example.com/errors/payment-failed"
  retryable: false
  clientAction: "Show provider message; offer alternative payment method"
```

## Testing Error Handling

### Unit Tests
- Every error type: thrown correctly, serialized to RFC 7807, logged with context
- Middleware: transforms exceptions → problem details; adds requestId/timestamp
- Validation: returns 422 with field errors array matching schema

### Integration Tests
- Each endpoint: test 400, 401, 403, 404, 409, 422, 429, 500 scenarios
- Verify: status, type URI, required fields, no internal details leaked
- Idempotency: POST with idempotency key + 5xx → retry succeeds once

### Contract Tests
- Schema validation: every error response matches ProblemDetails schema
- Type catalog: every documented type is tested; no undocumented types in responses
- Evolution: new error types are additive; existing types never change shape

## Frontend Error Boundaries

### React Error Boundary Pattern
```tsx
// components/ErrorBoundary.tsx
interface ErrorInfo {
  componentStack: string;
  errorBoundary: string;
  timestamp: string;
  requestId: string;
}

export class ErrorBoundary extends Component<
  { children: ReactNode; fallback?: ReactNode; onError?: (info: ErrorInfo) => void },
  { hasError: boolean; error: Error | null }
> {
  state = { hasError: false, error: null };
  
  static getDerivedStateFromError(error: Error) {
    return { hasError: true, error };
  }
  
  componentDidCatch(error: Error, info: React.ErrorInfo) {
    const requestId = `err_${crypto.randomUUID()}`;
    const errorInfo: ErrorInfo = {
      componentStack: info.componentStack ?? '',
      errorBoundary: this.constructor.name,
      timestamp: new Date().toISOString(),
      requestId,
    };
    
    // Log to error reporting service (Sentry, Datadog, etc.)
    captureException(error, { extra: errorInfo, tags: { requestId } });
    
    this.props.onError?.(errorInfo);
  }
  
  render() {
    if (this.state.hasError) {
      return this.props.fallback ?? (
        <div role="alert" className="error-boundary">
          <h2>Something went wrong</h2>
          <p>We've been notified. Please try refreshing the page.</p>
          <details>
            <summary>Technical details (for support)</summary>
            <code>{this.state.error?.message}</code>
            <p>Reference: {this.state.error?.requestId}</p>
          </details>
          <button onClick={() => window.location.reload()}>Refresh Page</button>
        </div>
      );
    }
    return this.props.children;
  }
}
```

## Migration from Legacy Error Formats

If existing API returns non-RFC 7807 errors:
1. Add middleware that detects legacy format and wraps it
2. Deprecate legacy format with `Sunset` header and docs
3. Set deadline; remove legacy support after migration period
4. Update all clients to handle RFC 7807

## Security Considerations

- **Error Enumeration**: 404 vs 403 — use 404 for both "not found" and "no access" to prevent resource enumeration
- **Timing Attacks**: Constant-time comparison for tokens, passwords, HMAC verification
- **Information Leakage**: Generic messages for auth failures ("Invalid credentials" not "User not found" or "Wrong password")
- **Rate Limit Headers**: Don't expose exact limits/remaining to unauthenticated clients
- **CORS Errors**: Don't leak origin policy details in error responses