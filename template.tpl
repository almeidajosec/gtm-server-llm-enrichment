___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "LLM Enrichment (Anthropic / OpenAI / Gemini)",
  "brand": {
    "id": "brand_dummy",
    "displayName": "Better Data Today"
  },
  "description": "Classify, score, or sentiment-analyse event data using an LLM. Returns a validated scalar value (label or integer). Caches responses in Firestore to control latency and cost. WARNING: input text is sent to the selected provider — do not pass unhashed PII.",
  "categories": ["ANALYTICS", "UTILITY"],
  "containerContexts": ["SERVER"]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "GROUP",
    "name": "providerGroup",
    "displayName": "Provider & Authentication",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "SELECT",
        "name": "provider",
        "displayName": "Provider",
        "selectItems": [
          { "value": "anthropic", "displayValue": "Anthropic (Claude)" },
          { "value": "openai",    "displayValue": "OpenAI (GPT)" },
          { "value": "gemini",    "displayValue": "Google Gemini" }
        ],
        "simpleValueType": true,
        "defaultValue": "anthropic",
        "help": "Which LLM provider to call."
      },
      {
        "type": "TEXT",
        "name": "apiKey",
        "displayName": "API Key",
        "simpleValueType": true,
        "valueValidators": [{ "type": "NON_EMPTY" }],
        "displayValueMask": true,
        "help": "Your API key for the selected provider. Treated as sensitive. For production, reference a secret rather than hardcoding."
      },
      {
        "type": "TEXT",
        "name": "model",
        "displayName": "Model (optional)",
        "simpleValueType": true,
        "help": "Optional model override. Defaults: claude-haiku-4-5-20251001 (Anthropic), gpt-4o-mini (OpenAI), gemini-2.5-flash (Gemini)."
      }
    ]
  },

  {
    "type": "GROUP",
    "name": "modeGroup",
    "displayName": "Enrichment Mode",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "SELECT",
        "name": "mode",
        "displayName": "Mode",
        "selectItems": [
          { "value": "search_intent",    "displayValue": "Site-search intent classification" },
          { "value": "lead_score",       "displayValue": "Lead quality score (0–100)" },
          { "value": "review_sentiment", "displayValue": "Review sentiment classification" }
        ],
        "simpleValueType": true,
        "defaultValue": "search_intent",
        "help": "What the template returns:\n• search_intent → one of: informational, navigational, transactional, support\n• lead_score → integer 0–100\n• review_sentiment → one of: positive, neutral, negative"
      },

      {
        "type": "TEXT",
        "name": "searchTerm",
        "displayName": "Search query",
        "simpleValueType": true,
        "valueValidators": [{ "type": "NON_EMPTY" }],
        "help": "The user's site-search query (e.g. {{event.search_term}}).",
        "enablingConditions": [
          { "paramName": "mode", "paramValue": "search_intent", "type": "EQUALS" }
        ]
      },

      {
        "type": "TEXT",
        "name": "jobTitle",
        "displayName": "Job title",
        "simpleValueType": true,
        "valueValidators": [{ "type": "NON_EMPTY" }],
        "help": "Lead's job title from the form submission.",
        "enablingConditions": [
          { "paramName": "mode", "paramValue": "lead_score", "type": "EQUALS" }
        ]
      },
      {
        "type": "TEXT",
        "name": "company",
        "displayName": "Company",
        "simpleValueType": true,
        "help": "Lead's company name (optional but improves scoring).",
        "enablingConditions": [
          { "paramName": "mode", "paramValue": "lead_score", "type": "EQUALS" }
        ]
      },
      {
        "type": "TEXT",
        "name": "message",
        "displayName": "Message / notes (optional)",
        "simpleValueType": true,
        "help": "Free-text message from the lead. Leave blank if not captured.",
        "enablingConditions": [
          { "paramName": "mode", "paramValue": "lead_score", "type": "EQUALS" }
        ]
      },

      {
        "type": "TEXT",
        "name": "reviewText",
        "displayName": "Review text",
        "simpleValueType": true,
        "valueValidators": [{ "type": "NON_EMPTY" }],
        "help": "The review / feedback text to classify.",
        "enablingConditions": [
          { "paramName": "mode", "paramValue": "review_sentiment", "type": "EQUALS" }
        ]
      },
      {
        "type": "TEXT",
        "name": "reviewRating",
        "displayName": "Numeric rating (optional)",
        "simpleValueType": true,
        "help": "Optional numeric rating (e.g. 1–5) to help disambiguate edge cases.",
        "enablingConditions": [
          { "paramName": "mode", "paramValue": "review_sentiment", "type": "EQUALS" }
        ]
      }
    ]
  },

  {
    "type": "GROUP",
    "name": "cacheGroup",
    "displayName": "Caching (Firestore)",
    "groupStyle": "ZIPPY_OPEN_ON_PARAM",
    "subParams": [
      {
        "type": "CHECKBOX",
        "name": "cacheEnabled",
        "checkboxText": "Cache LLM responses in Firestore",
        "simpleValueType": true,
        "defaultValue": true,
        "help": "Strongly recommended. Without caching, every event pays full LLM latency (~300–900ms) and API cost."
      },
      {
        "type": "TEXT",
        "name": "cacheTtlSeconds",
        "displayName": "Cache TTL (seconds)",
        "simpleValueType": true,
        "defaultValue": "86400",
        "valueValidators": [{ "type": "POSITIVE_NUMBER" }],
        "help": "How long cached responses remain valid. Default: 86400 (24h).",
        "enablingConditions": [
          { "paramName": "cacheEnabled", "paramValue": true, "type": "EQUALS" }
        ]
      },
      {
        "type": "TEXT",
        "name": "firestoreProjectId",
        "displayName": "Firestore Project ID (optional)",
        "simpleValueType": true,
        "help": "GCP project ID hosting Firestore. Leave blank to use the sGTM container's project.",
        "enablingConditions": [
          { "paramName": "cacheEnabled", "paramValue": true, "type": "EQUALS" }
        ]
      },
      {
        "type": "TEXT",
        "name": "firestoreCollection",
        "displayName": "Firestore Collection",
        "simpleValueType": true,
        "defaultValue": "gtm_llm_cache",
        "valueValidators": [{ "type": "NON_EMPTY" }],
        "help": "Firestore collection used for the cache.",
        "enablingConditions": [
          { "paramName": "cacheEnabled", "paramValue": true, "type": "EQUALS" }
        ]
      }
    ]
  },

  {
    "type": "GROUP",
    "name": "behaviourGroup",
    "displayName": "Behaviour & Fallback",
    "groupStyle": "ZIPPY_CLOSED",
    "subParams": [
      {
        "type": "TEXT",
        "name": "timeoutMs",
        "displayName": "Request timeout (ms)",
        "simpleValueType": true,
        "defaultValue": "3000",
        "valueValidators": [{ "type": "POSITIVE_NUMBER" }],
        "help": "Hard timeout per LLM API call. Keep ≤ 5000ms so downstream tags don't miss their own deadlines."
      },
      {
        "type": "TEXT",
        "name": "fallbackValue",
        "displayName": "Fallback value",
        "simpleValueType": true,
        "help": "Value returned on any error (timeout, invalid response, validation failure). For classification modes use a sentinel like 'unknown'; for lead_score use a safe default like 0."
      },
      {
        "type": "CHECKBOX",
        "name": "logErrors",
        "checkboxText": "Log errors to console (debug env only)",
        "simpleValueType": true,
        "defaultValue": true,
        "help": "Writes diagnostic messages using the logging API. Only visible in debug mode."
      }
    ]
  }
]


___SANDBOXED_JS_FOR_SERVER___

const sendHttpRequest    = require('sendHttpRequest');
const Firestore          = require('Firestore');
const Promise            = require('Promise');
const JSON               = require('JSON');
const sha256Sync         = require('sha256Sync');
const logToConsole       = require('logToConsole');
const makeString         = require('makeString');
const makeNumber         = require('makeNumber');
const getTimestampMillis = require('getTimestampMillis');
const Math               = require('Math');

const PROVIDERS = {
  anthropic: {
    url: 'https://api.anthropic.com/v1/messages',
    defaultModel: 'claude-haiku-4-5-20251001'
  },
  openai: {
    url: 'https://api.openai.com/v1/chat/completions',
    defaultModel: 'gpt-4o-mini'
  },
  gemini: {
    url: 'https://generativelanguage.googleapis.com/v1beta/models/',
    defaultModel: 'gemini-2.5-flash'
  }
};

const MODES = {
  search_intent: {
    system: 'You classify site-search queries by intent. ' +
            'Return exactly one of: informational, navigational, transactional, support. ' +
            'Definitions: informational = looking for info or answers; navigational = looking for a specific page or product; ' +
            'transactional = intent to purchase or sign up; support = help, troubleshooting, account issues.',
    schema: { type: 'string', enum: ['informational', 'navigational', 'transactional', 'support'] },
    prompt: function (i) { return 'Query: "' + i.searchTerm + '"'; },
    inputs: function (d) { return { searchTerm: makeString(d.searchTerm || '') }; },
    validate: function (v) {
      const allowed = ['informational', 'navigational', 'transactional', 'support'];
      return allowed.indexOf(v) !== -1 ? v : null;
    }
  },
  lead_score: {
    system: 'You score B2B leads 0-100 based on seniority (decision-making power), ' +
            'company fit (size, industry signals in the company name), and intent signal from the message. ' +
            'Higher = more qualified. Return an integer between 0 and 100.',
    schema: { type: 'number' },
    prompt: function (i) {
      return 'Title: ' + i.jobTitle +
             '\nCompany: ' + i.company +
             (i.message ? '\nMessage: ' + i.message : '');
    },
    inputs: function (d) {
      return {
        jobTitle: makeString(d.jobTitle || ''),
        company:  makeString(d.company  || ''),
        message:  makeString(d.message  || '')
      };
    },
    validate: function (v) {
      const n = makeNumber(v);
      if (n !== n) return null;
      if (n < 0 || n > 100) return null;
      return Math.round(n);
    }
  },
  review_sentiment: {
    system: 'You classify review or feedback sentiment as exactly one of: positive, neutral, negative. ' +
            'Favour the dominant sentiment expressed in the text. If a numeric rating is provided, ' +
            'use it as a tiebreaker only — the text sentiment takes precedence.',
    schema: { type: 'string', enum: ['positive', 'neutral', 'negative'] },
    prompt: function (i) {
      return 'Review: "' + i.reviewText + '"' +
             (i.reviewRating ? '\nRating: ' + i.reviewRating : '');
    },
    inputs: function (d) {
      return {
        reviewText:   makeString(d.reviewText   || ''),
        reviewRating: makeString(d.reviewRating || '')
      };
    },
    validate: function (v) {
      const allowed = ['positive', 'neutral', 'negative'];
      return allowed.indexOf(v) !== -1 ? v : null;
    }
  }
};

// --- Helpers ---------------------------------------------------------------

function fallback(reason) {
  if (data.logErrors) logToConsole('[LLM Enrichment] ' + reason);
  return data.fallbackValue;
}

function buildCacheKey(inputs) {
  return sha256Sync(
    data.provider + '|' + (data.model || '') + '|' + data.mode + '|' + JSON.stringify(inputs),
    { outputEncoding: 'hex' }
  );
}

function readCache(key) {
  if (!data.cacheEnabled) return Promise.create(function (r) { r(null); });
  const path = (data.firestoreCollection || 'gtm_llm_cache') + '/' + key;
  const opts = {};
  if (data.firestoreProjectId) opts.projectId = data.firestoreProjectId;
  return Firestore.read(path, opts)
    .then(function (res) {
      if (!res || !res.data) return null;
      if (res.data.expiresAt && res.data.expiresAt < getTimestampMillis()) return null;
      return res.data.value;
    })
    .catch(function () { return null; });
}

function writeCache(key, value) {
  if (!data.cacheEnabled) return;
  const path = (data.firestoreCollection || 'gtm_llm_cache') + '/' + key;
  const ttlMs = makeNumber(data.cacheTtlSeconds || 86400) * 1000;
  const opts = {};
  if (data.firestoreProjectId) opts.projectId = data.firestoreProjectId;
  Firestore.write(path, {
    value: value,
    expiresAt: getTimestampMillis() + ttlMs,
    createdAt: getTimestampMillis()
  }, opts).catch(function (e) {
    if (data.logErrors) logToConsole('[LLM Enrichment] cache write failed: ' + makeString(e));
  });
}

// --- Providers -------------------------------------------------------------

function callAnthropic(mode, userPrompt) {
  const body = {
    model: data.model || PROVIDERS.anthropic.defaultModel,
    max_tokens: 200,
    system: mode.system,
    tools: [{
      name: 'return_result',
      description: 'Return the enrichment result as a single scalar.',
      input_schema: {
        type: 'object',
        properties: { value: mode.schema },
        required: ['value']
      }
    }],
    tool_choice: { type: 'tool', name: 'return_result' },
    messages: [{ role: 'user', content: userPrompt }]
  };
  return sendHttpRequest(PROVIDERS.anthropic.url, {
    method: 'POST',
    timeout: makeNumber(data.timeoutMs || 3000),
    headers: {
      'content-type': 'application/json',
      'x-api-key': data.apiKey,
      'anthropic-version': '2023-06-01'
    }
  }, JSON.stringify(body)).then(function (res) {
    if (res.statusCode !== 200) return null;
    const p = JSON.parse(res.body);
    const block = p && p.content && p.content[0];
    return block && block.input && block.input.value;
  });
}

function callOpenAI(mode, userPrompt) {
  const body = {
    model: data.model || PROVIDERS.openai.defaultModel,
    max_tokens: 200,
    messages: [
      { role: 'system', content: mode.system },
      { role: 'user',   content: userPrompt }
    ],
    response_format: {
      type: 'json_schema',
      json_schema: {
        name: 'result',
        strict: true,
        schema: {
          type: 'object',
          properties: { value: mode.schema },
          required: ['value'],
          additionalProperties: false
        }
      }
    }
  };
  return sendHttpRequest(PROVIDERS.openai.url, {
    method: 'POST',
    timeout: makeNumber(data.timeoutMs || 3000),
    headers: {
      'content-type': 'application/json',
      'authorization': 'Bearer ' + data.apiKey
    }
  }, JSON.stringify(body)).then(function (res) {
    if (res.statusCode !== 200) return null;
    const p = JSON.parse(res.body);
    const txt = p && p.choices && p.choices[0] && p.choices[0].message && p.choices[0].message.content;
    if (!txt) return null;
    const inner = JSON.parse(txt);
    return inner && inner.value;
  });
}

function callGemini(mode, userPrompt) {
  const model = data.model || PROVIDERS.gemini.defaultModel;
  const url = PROVIDERS.gemini.url + model + ':generateContent?key=' + data.apiKey;
  const valueSchema = mode.schema.enum
    ? { type: 'STRING', enum: mode.schema.enum }
    : { type: mode.schema.type === 'number' ? 'NUMBER' : 'STRING' };
  const body = {
    systemInstruction: { parts: [{ text: mode.system }] },
    contents: [{ role: 'user', parts: [{ text: userPrompt }] }],
    generationConfig: {
      responseMimeType: 'application/json',
      responseSchema: {
        type: 'OBJECT',
        properties: { value: valueSchema },
        required: ['value']
      },
      maxOutputTokens: 200
    }
  };
  return sendHttpRequest(url, {
    method: 'POST',
    timeout: makeNumber(data.timeoutMs || 3000),
    headers: { 'content-type': 'application/json' }
  }, JSON.stringify(body)).then(function (res) {
    if (res.statusCode !== 200) return null;
    const p = JSON.parse(res.body);
    const txt = p && p.candidates && p.candidates[0] &&
                p.candidates[0].content && p.candidates[0].content.parts &&
                p.candidates[0].content.parts[0] && p.candidates[0].content.parts[0].text;
    if (!txt) return null;
    const inner = JSON.parse(txt);
    return inner && inner.value;
  });
}

function callProvider(mode, userPrompt) {
  if (data.provider === 'anthropic') return callAnthropic(mode, userPrompt);
  if (data.provider === 'openai')    return callOpenAI(mode, userPrompt);
  if (data.provider === 'gemini')    return callGemini(mode, userPrompt);
  return Promise.create(function (r) { r(null); });
}

// --- Main ------------------------------------------------------------------

const mode = MODES[data.mode];
if (!mode) return fallback('unknown mode: ' + makeString(data.mode));

const inputs = mode.inputs(data);
const userPrompt = mode.prompt(inputs);
const cacheKey = buildCacheKey(inputs);

return readCache(cacheKey).then(function (cached) {
  if (cached !== null && cached !== undefined) return cached;
  return callProvider(mode, userPrompt).then(function (raw) {
    if (raw === null || raw === undefined) return fallback('provider returned empty');
    const validated = mode.validate(raw);
    if (validated === null) return fallback('validation failed: ' + makeString(raw));
    writeCache(cacheKey, validated);
    return validated;
  });
}).catch(function (e) {
  return fallback('pipeline error: ' + makeString(e));
});


___SERVER_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "send_http_request",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedUrls",
          "value": { "type": 1, "string": "specific" }
        },
        {
          "key": "urls",
          "value": {
            "type": 2,
            "listItem": [
              { "type": 1, "string": "https://api.anthropic.com/*" },
              { "type": 1, "string": "https://api.openai.com/*" },
              { "type": 1, "string": "https://generativelanguage.googleapis.com/*" }
            ]
          }
        }
      ]
    },
    "clientAnnotations": { "isEditedByUser": true },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_firestore",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedOptions",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  { "type": 1, "string": "projectId" },
                  { "type": 1, "string": "path" },
                  { "type": 1, "string": "operation" }
                ],
                "mapValue": [
                  { "type": 1, "string": "*" },
                  { "type": 1, "string": "gtm_llm_cache/*" },
                  { "type": 1, "string": "read_write" }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": { "isEditedByUser": true },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "logging",
        "versionId": "1"
      },
      "param": [
        {
          "key": "environments",
          "value": { "type": 1, "string": "debug" }
        }
      ]
    },
    "clientAnnotations": { "isEditedByUser": true },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "read_event_data",
        "versionId": "1"
      },
      "param": [
        {
          "key": "eventDataAccess",
          "value": { "type": 1, "string": "any" }
        }
      ]
    },
    "clientAnnotations": { "isEditedByUser": true },
    "isRequired": true
  }
]


___TESTS___

scenarios:
- name: Cache hit returns cached value and does not call the LLM API
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      model: '',
      mode: 'search_intent',
      searchTerm: 'buy running shoes',
      cacheEnabled: true,
      cacheTtlSeconds: 86400,
      firestoreCollection: 'gtm_llm_cache',
      timeoutMs: 3000,
      fallbackValue: 'unknown',
      logErrors: false
    };

    mock('Firestore', {
      read: () => ({ data: { value: 'transactional', expiresAt: 99999999999999 } }),
      write: () => {}
    });
    mock('sendHttpRequest', () => { fail('HTTP should not be called on cache hit'); });

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('transactional');
    });

- name: Anthropic cache miss returns validated label and writes cache
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'search_intent',
      searchTerm: 'reset password',
      cacheEnabled: true,
      cacheTtlSeconds: 86400,
      firestoreCollection: 'gtm_llm_cache',
      timeoutMs: 3000,
      fallbackValue: 'unknown',
      logErrors: false
    };

    let wroteCache = false;
    mock('Firestore', {
      read:  () => null,
      write: () => { wroteCache = true; }
    });
    mock('sendHttpRequest', (url, opts) => {
      assertThat(url).isEqualTo('https://api.anthropic.com/v1/messages');
      assertThat(opts.headers['x-api-key']).isEqualTo('sk-test');
      return {
        statusCode: 200,
        body: JSON.stringify({
          content: [{ type: 'tool_use', input: { value: 'support' } }]
        })
      };
    });

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('support');
      assertThat(wroteCache).isTrue();
    });

- name: OpenAI cache miss parses nested JSON content
  code: |-
    const mockData = {
      provider: 'openai',
      apiKey: 'sk-openai',
      mode: 'review_sentiment',
      reviewText: 'The product broke after one day.',
      reviewRating: '1',
      cacheEnabled: false,
      fallbackValue: 'neutral',
      logErrors: false
    };

    mock('sendHttpRequest', (url) => {
      assertThat(url).isEqualTo('https://api.openai.com/v1/chat/completions');
      return {
        statusCode: 200,
        body: JSON.stringify({
          choices: [{ message: { content: '{"value":"negative"}' } }]
        })
      };
    });

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('negative');
    });

- name: Gemini cache miss parses candidates[].content.parts[].text
  code: |-
    const mockData = {
      provider: 'gemini',
      apiKey: 'AIza-test',
      mode: 'review_sentiment',
      reviewText: 'Absolutely love it',
      cacheEnabled: false,
      fallbackValue: 'neutral',
      logErrors: false
    };

    mock('sendHttpRequest', (url) => {
      assertThat(url.indexOf('generativelanguage.googleapis.com') !== -1).isTrue();
      assertThat(url.indexOf('key=AIza-test') !== -1).isTrue();
      return {
        statusCode: 200,
        body: JSON.stringify({
          candidates: [{ content: { parts: [{ text: '{"value":"positive"}' }] } }]
        })
      };
    });

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('positive');
    });

- name: Lead score clamps within 0-100 and rounds to integer
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'lead_score',
      jobTitle: 'VP of Marketing',
      company: 'Acme',
      message: 'Need this urgently.',
      cacheEnabled: false,
      fallbackValue: 0,
      logErrors: false
    };

    mock('sendHttpRequest', () => ({
      statusCode: 200,
      body: JSON.stringify({
        content: [{ input: { value: 87.4 } }]
      })
    }));

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo(87);
    });

- name: Lead score out of range returns fallback
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'lead_score',
      jobTitle: 'Intern',
      company: '',
      cacheEnabled: false,
      fallbackValue: 0,
      logErrors: false
    };

    mock('sendHttpRequest', () => ({
      statusCode: 200,
      body: JSON.stringify({ content: [{ input: { value: 250 } }] })
    }));

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo(0);
    });

- name: Invalid classification label returns fallback
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'search_intent',
      searchTerm: 'foo',
      cacheEnabled: false,
      fallbackValue: 'unknown',
      logErrors: false
    };

    mock('sendHttpRequest', () => ({
      statusCode: 200,
      body: JSON.stringify({ content: [{ input: { value: 'commercial' } }] })
    }));

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('unknown');
    });

- name: Non-200 HTTP response returns fallback
  code: |-
    const mockData = {
      provider: 'openai',
      apiKey: 'bad-key',
      mode: 'search_intent',
      searchTerm: 'foo',
      cacheEnabled: false,
      fallbackValue: 'unknown',
      logErrors: false
    };

    mock('sendHttpRequest', () => ({
      statusCode: 401,
      body: '{"error":"invalid_api_key"}'
    }));

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('unknown');
    });

- name: Expired cache entry is ignored and treated as miss
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'search_intent',
      searchTerm: 'stale query',
      cacheEnabled: true,
      cacheTtlSeconds: 60,
      firestoreCollection: 'gtm_llm_cache',
      fallbackValue: 'unknown',
      logErrors: false
    };

    mock('Firestore', {
      read:  () => ({ data: { value: 'navigational', expiresAt: 1 } }),
      write: () => {}
    });
    mock('sendHttpRequest', () => ({
      statusCode: 200,
      body: JSON.stringify({ content: [{ input: { value: 'informational' } }] })
    }));

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('informational');
    });

- name: Unknown mode returns fallback without any API calls
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'does_not_exist',
      cacheEnabled: false,
      fallbackValue: 'unknown',
      logErrors: false
    };

    mock('sendHttpRequest', () => { fail('HTTP should not be called for unknown mode'); });
    mock('Firestore', {
      read:  () => { fail('Firestore should not be read for unknown mode'); },
      write: () => {}
    });

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('unknown');
    });

- name: Cache disabled skips Firestore reads and writes
  code: |-
    const mockData = {
      provider: 'anthropic',
      apiKey: 'sk-test',
      mode: 'search_intent',
      searchTerm: 'hello',
      cacheEnabled: false,
      fallbackValue: 'unknown',
      logErrors: false
    };

    let firestoreTouched = false;
    mock('Firestore', {
      read:  () => { firestoreTouched = true; return null; },
      write: () => { firestoreTouched = true; }
    });
    mock('sendHttpRequest', () => ({
      statusCode: 200,
      body: JSON.stringify({ content: [{ input: { value: 'informational' } }] })
    }));

    return runCode(mockData).then((v) => {
      assertThat(v).isEqualTo('informational');
      assertThat(firestoreTouched).isFalse();
    });
