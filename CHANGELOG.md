# Changelog

## [0.1.0] — 2026-04-22

Initial scaffold. Not yet submitted to the GTM Community Template Gallery.

### Added
- Three providers: Anthropic (Claude), OpenAI (GPT), Google Gemini.
- Three modes: `search_intent`, `lead_score`, `review_sentiment`.
- Firestore-backed response cache with configurable TTL.
- Structured outputs enforced per-provider (tool use / json_schema / responseSchema).
- Validation of provider responses against the mode's allowed set or numeric range.
- Fallback value returned on any failure path.
- 11 test scenarios in `___TESTS___`.

### Known limitations
- No `baseUrl` override — can only target the three public endpoints. Vertex AI, Azure OpenAI, and self-hosted proxies will land in v0.2.
- Variable-mode only. A companion Client template for boundary enrichment is on the v0.3 roadmap.
