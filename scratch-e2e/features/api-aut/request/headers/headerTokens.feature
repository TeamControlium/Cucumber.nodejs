@full @api @request @headers
Feature: Scratch example — Detokeniser tokens resolved inside request headers, every permutation

  Exercises the `detokenised` keyword across every mechanism that builds request headers —
  literal JSON and file-sourced JSON, session-level and one-shot next-request, each with and
  without a DataTable override — plus nested tokens, two independent tokens in one value, and
  the backtick escape character. Mirrors `request/body/bodytokens.feature`'s own structure and
  depth, for headers instead of the body.

  `detokenised` governs only the literal/file base's own content — never a DataTable's own
  `Value` column, which has its own, independent `detokenise` verb (resolved via
  `ValueExpression.parse` — see `resolveDataTableOverrideHeaders`/
  `resolveStagedDataTableExpressions` in `headers.steps.ts`/`oneShotNextRequestOverrides.ts`).
  A test-data file's own *path* is always detokenised, regardless of `detokenised` — covered
  separately below.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  # ─── 'detokenised' off by default — token-shaped text stays literal ────────────────────

  Scenario: without 'detokenised', a <%...%>-shaped literal header value stays untouched
    Given request headers for AUT are '{"X-Token": "<%random;letters;5%>"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: without 'detokenised', a <%...%>-shaped file-sourced header value stays untouched
    Fixture testdata/headers/tokenised.json carries a token in its own content.
    Given request headers for AUT are using test data file [headers/tokenised.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  # ─── 'detokenised' resolves a token in literal/file content — session-level ────────────

  Scenario: 'detokenised' resolves a token in a literal header value
    Given request headers for AUT are detokenised '{"X-Token": "<%random;letters;5%>"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: 'detokenised' resolves a token embedded in a file-sourced header value
    Given request headers for AUT are using detokenised test data file [headers/tokenised.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: 'detokenised' works the same with [replaced]/[merged] given explicitly
    Given request headers for AUT are [merged] with detokenised '{"X-Token": "<%random;digits;4%>"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  # ─── 'detokenised' resolves a token in literal/file content — one-shot next-request ─────

  Scenario: 'detokenised' resolves a token in a one-shot literal header override
    When next API request headers are [replaced] with detokenised '{"X-Token": "<%random;letters;5%>"}'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: 'detokenised' resolves a token embedded in a one-shot file-sourced header override
    When next API request headers are using detokenised test data file [headers/tokenised.json]
    And a 'GET' request to AUT path '/echo', body 'x'

  # ─── A test-data file's own path is always detokenised, regardless of 'detokenised' ────

  Scenario: a token in the file path itself resolves even without 'detokenised'
    The 'setting' built-in's own 'defaultValue' resolves deterministically to 'base', since
    the named env var is never actually set — so this path resolves to the real
    headers/base.json fixture, regardless of 'detokenised' (which governs file *content*
    only, never the path).
    Given request headers for AUT are using test data file [headers/<%setting;processEnvName: "CONTROLIUM_SCRATCH_E2E_NO_SUCH_VAR", defaultValue: "base"%>.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a token in the file path still resolves when 'detokenised' is also present
    Given request headers for AUT are using detokenised test data file [headers/<%setting;processEnvName: "CONTROLIUM_SCRATCH_E2E_NO_SUCH_VAR", defaultValue: "base"%>.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  # ─── Nested and serial/mixed tokens ──────────────────────────────────────────────────────

  Scenario: a genuinely nested token — a token inside another token's own qualifier
    'addDays''s own numeric argument is itself a token, resolved first (innermost-first)
    before 'date' resolves the outer token.
    Given request headers for AUT are detokenised '{"X-Date": "next-<%date;addDays(<%random;digits;1%>);dd-MM-yyyy%>"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: two independent tokens resolve in the same header value
    Given request headers for AUT are detokenised '{"X-Ref": "ref-<%random;letters;5%>-and-<%random;digits;3%>"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  # ─── Escaping — backtick ('`'), fixed, always immediately before '<%' or '%>' ───────────

  Scenario: an escaped token stays exactly as written, while a real token alongside it still resolves
    Given request headers for AUT are detokenised '{"X-Ref": "ref-`<%random;letters;5`%>-and-<%random;digits;3%>"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: the same escaped/real mix, resolved from file-sourced content instead of a literal value
    Fixture testdata/headers/tokenisedEscaped.json holds the same escaped+real shape.
    Given request headers for AUT are using detokenised test data file [headers/tokenisedEscaped.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  # ─── 'detokenised' base + DataTable override together ───────────────────────────────────

  Scenario: 'detokenised' resolves the literal base, a DataTable override still applies on top
    Given request headers for AUT are detokenised '{"X-Ref": "<%random;letters;3%>"}';
      | Header Key | Value |
      | X-Extra    | added |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: an escaped token in the literal base stays literal, while a DataTable row's own token is real and resolves
    'detokenised' resolves the base — escaping still protects the escaped token there. The
    DataTable row's own token resolves independently, via its own 'detokenise' verb.
    Given request headers for AUT are detokenised '{"X-Ref": "ref-`<%random;letters;5`%>"}';
      | Header Key | Value                          |
      | X-Extra    | detokenise:<%random;digits;2%> |
    When a 'GET' request to AUT path '/echo', body 'x'

  # ─── DataTable Value cell's own 'detokenise' verb — independent of 'detokenised' ────────

  Scenario: the 'detokenise' verb resolves a token in a plain DataTable Value cell, session-level
    A bare Value cell with no 'detokenise' verb is never resolved — this cell explicitly asks.
    Given request headers for AUT are [merged] with;
      | Header Key | Value                           |
      | X-Ref      | detokenise:<%random;letters;5%> |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: the 'detokenise' verb resolves a token in a DataTable Value cell on the one-shot next-request override too
    Cast verbs (number:/boolean:/json:) are deliberately disabled on this path (see
    nextRequestHeaders.feature's own cast-verb scenario) — 'detokenise' is an independent
    capability, not a cast, so it still resolves here.
    When next API request headers are [replaced] with;
      | Header Key | Value                           |
      | X-Ref      | detokenise:<%random;letters;5%> |
    And a 'GET' request to AUT path '/echo', body 'x'
