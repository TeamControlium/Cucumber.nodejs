@full @api @request @headers
Feature: Scratch example — one-shot "next request only" header overrides, every structural combination

  Exercises:
  `When next API request headers are [replaced|merged] with/using ... (;)` — the
  one-shot equivalent of the session-level `request headers for ...` patterns, staged
  via `When` (an action, not background setup), consumed and cleared automatically the
  moment the very next `API_AUTWrapper.request()` fires, regardless of which AUT that
  turns out to be. Covers inline-literal, test-data-file, and DataTable-only sourcing,
  [replaced]/[merged] mode, and the override's own lifecycle: it applies to exactly one
  request, then every request after that reverts to the ordinary session headers.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: [replaced] one-shot override replaces session headers for one request, then reverts
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"wibble": "overridden-once"}'
    And a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: mode omitted on the one-shot override defaults to replaced
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are '{"wibble": "overridden-once"}'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] one-shot override combines onto session headers for one request, then reverts
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [merged] with '{"wobble": "bb"}'
    And a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a staged override not yet consumed by any request is still staged after other, unrelated steps
    Staging and consuming don't have to be adjacent steps — only the next *request*
    (not the next step of any kind) consumes it.
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"wibble": "overridden-once"}'
    Given setting [Log Level] is 'Test Debug'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: one-shot override sourced from a test-data file
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] using test data file [headers/base.json]
    And a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: one-shot override built entirely from a DataTable
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with;
      | Header Key | Value |
      | x-debug    | true  |
    And a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: one-shot literal + DataTable override — DataTable key wins on collision
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"x-debug": "false"}';
      | Header Key | Value |
      | x-debug    | true  |
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: one-shot test-data file + DataTable override — DataTable key wins on collision
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] using test data file [headers/base.json];
      | Header Key | Value           |
      | my-test    | different value |
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a one-shot DataTable override's cast verbs are deliberately disabled — sent as literal, uncast text
    Unlike the session-level DataTable patterns (literalHeadersDataTable.feature,
    dataTableOnlyHeaders.feature), a one-shot override's own DataTable Value column
    never applies `number:`/`boolean:`/`json:` — a header only ever ends up as text on
    the wire anyway, so disabling the cast removes the one real cost (a value that
    happens to start with a recognised verb's name is never misread as a cast
    attempt) for no loss. 'number:42' is sent exactly as written, verb prefix included.
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with;
      | Header Key | Value     |
      | x-count    | number:42 |
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: one-shot override (<Logging Level>)
    Crosses logging level with one representative case, not the full combination above.
    Given setting [Log Level] is '<Logging Level>'
    And request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"wibble": "overridden-once"}'
    And a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | Logging Level          |
      | Test Information       |
      | Test Debug             |
      | Framework Information  |
      | Framework Debug        |
