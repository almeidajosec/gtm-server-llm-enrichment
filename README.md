# LLM Enrichment — Server-side GTM Variable

A **server-side Google Tag Manager Variable template** that classifies, scores, or sentiment-analyses event data via an LLM (Anthropic Claude, OpenAI GPT, or Google Gemini) and returns a single validated scalar you can map into any downstream tag.

> **Status:** pre-release (v0.1.0). Not yet submitted to the GTM Community Template Gallery — under local test.

---

## What it does

Given input fields from a sGTM event, the variable:

1. Builds a provider-specific prompt for the selected **mode**.
2. Looks up the result in Firestore cache (SHA-256 of provider + model + mode + inputs).
3. On cache miss, calls the LLM with a **structured output schema** so the response is guaranteed JSON.
4. Validates the returned value against the mode's allowed set / numeric range.
5. Writes to cache and returns the value. On any failure, returns the configured `fallbackValue`.

---

## Modes

| Mode | Inputs | Output | Typical use |
|---|---|---|---|
| `search_intent` | `searchTerm` | `informational` / `navigational` / `transactional` / `support` | Enrich GA4 `view_search_results` events with an intent dimension |
| `lead_score` | `jobTitle`, `company`, `message?` | Integer `0–100` | Route leads to HubSpot / Salesforce / Google Ads Enhanced Conversions |
| `review_sentiment` | `reviewText`, `reviewRating?` | `positive` / `neutral` / `negative` | Forward review submissions with a sentiment dimension to analytics / Slack / CRM |

---

## Providers

| Provider | Default model | Structured output mechanism |
|---|---|---|
| Anthropic | `claude-haiku-4-5-20251001` | Forced tool use (`tool_choice`) |
| OpenAI | `gpt-4o-mini` | `response_format: json_schema` with `strict: true` |
| Gemini | `gemini-2.5-flash` | `generationConfig.responseSchema` |

Model can be overridden per-variable via the **Model** field.

---

## Installation (manual, pre-gallery)

1. In your sGTM workspace: **Templates → New → Variable → Import (⋮ menu)**.
2. Select [`template.tpl`](./template.tpl).
3. Save. The permissions sheet will show: `send_http_request` (3 URLs), `access_firestore` (`gtm_llm_cache/*`), `logging`, `read_event_data`. Approve.
4. **Variables → New → LLM Enrichment**. Configure per the sections below.

---

## Configuration

### Provider & Authentication
- **Provider** — pick one of the three.
- **API Key** — provider key. Masked in UI. Treat as sensitive; in production reference a secret rather than pasting plaintext.
- **Model** — optional override of the provider default.

### Enrichment Mode
- **Mode** — selects which input fields show.
- Mode-specific fields use `enablingConditions` so only the relevant inputs are visible.

### Caching (Firestore)
- **Cache enabled** — on by default. **Do not disable for production** unless you accept full LLM latency (300–900ms) and cost on every event.
- **Cache TTL (seconds)** — default 86400 (24h). Increase for stable taxonomies (intent) or decrease for drift-sensitive scoring.
- **Firestore Project ID** — optional, defaults to the sGTM container's GCP project.
- **Firestore Collection** — default `gtm_llm_cache`.

### Behaviour & Fallback
- **Request timeout (ms)** — default 3000. Keep ≤ 5000 so downstream tags don't miss their deadlines.
- **Fallback value** — returned on timeout, invalid response, non-200 status, or validation failure. Use a sentinel like `unknown` for classification and `0` for scoring.
- **Log errors to console** — debug-only logging, safe to leave on.

---

## Firestore setup

The template uses the sGTM `Firestore` API, which requires:

1. **Firestore enabled** in Native mode in the GCP project. If your container runs in the default project, the sGTM service account already has read/write IAM.
2. An initial empty collection named `gtm_llm_cache` (created on first write — no manual setup needed).
3. Optional: a Firestore TTL policy on the `expiresAt` field to auto-delete stale entries. Recommended for cost hygiene.

```
gcloud firestore fields ttls update expiresAt \
  --collection-group=gtm_llm_cache \
  --enable-ttl
```

---

## Testing

The template ships with 11 test scenarios in the `___TESTS___` block, covering:

- Cache hit skips HTTP
- Cache miss per provider (Anthropic, OpenAI, Gemini)
- Lead score rounding + clamping
- Invalid classification label → fallback
- Non-200 HTTP → fallback
- Expired cache entry treated as miss
- Unknown mode → fallback
- Cache disabled skips Firestore

Run them via the template editor's **Tests** tab. All must pass before gallery submission.

---

## Cost & latency

Rough numbers (April 2026, defaults):

| Path | Latency | Cost / event |
|---|---|---|
| Cache hit | ~5–15 ms | ~$0 (Firestore read only) |
| Cache miss — Haiku 4.5 | 300–700 ms | ~$0.0005 |
| Cache miss — gpt-4o-mini | 400–900 ms | ~$0.0003 |
| Cache miss — Gemini 2.5 Flash | 400–800 ms | ~$0.0002 |

With sensible TTLs (24h) and limited-cardinality inputs (search terms, sentiment), **>95% cache hit rate** is typical in production.

---

## Privacy / PII

Input text is sent to the selected provider. **Do not pass unhashed PII** — names, email addresses, phone numbers, identifiers. The intended inputs are:

- Search queries (already public-ish)
- Job titles + company names (professional, non-identifying in aggregate)
- Review text (already public on the site)

If you need to enrich sensitive data, pair this variable with a redaction step upstream, or run your own LLM behind a private endpoint and point the template at it (a `baseUrl` override is on the v0.2 roadmap).

---

## Roadmap

- **v0.2** — `baseUrl` override to support Azure OpenAI, Vertex AI, self-hosted / LiteLLM proxies.
- **v0.2** — Extract mode (user-supplied JSON schema, returns arbitrary structured data).
- **v0.3** — Companion Client template that pre-enriches events at the sGTM boundary, so every downstream tag reads `event_data.llm_*` without evaluating a Variable per tag.

---

## License

MIT — see [LICENSE](./LICENSE).

## Author

[Better Data Today](https://betterdatatoday.com) — white-label tracking & analytics for digital agencies.
