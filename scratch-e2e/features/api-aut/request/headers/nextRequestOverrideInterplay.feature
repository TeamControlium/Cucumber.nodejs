@full @api @request @headers
Feature: Scratch example — one-shot header override interplay with session headers, global scope, and consumption timing

  Exercises the one-shot "next request" override's own lifecycle rules, deeper than
  nextRequestHeaders.feature's basic replace/merge/revert cases:
  - it is genuinely global — staged without naming any AUT, consumed by whichever
    `API_AUTWrapper.request()` actually fires next, not necessarily the one a test
    author had in mind when staging it.
  - a `[merged]` override reads the consuming AUT's session headers fresh, at the
    moment the request actually fires — not a snapshot taken when the override was
    staged.
  - it is consumed and cleared exactly once, regardless of what else happens between
    staging and that one consuming request.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: a staged override is consumed by whichever target's request fires next, not only the AUT it was staged alongside
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"wibble": "overridden-once"}'
    And a 'POST' request to API path '/post', [json] body '{"a":1}'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a [merged] override reads session headers fresh at the moment the request fires, not a snapshot taken when it was staged
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [merged] with '{"x-debug": "true"}'
    Given request headers for AUT are [merged] with '{"wobble": "bb"}'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a [replaced] override still only replaces for that one request — session headers set after staging survive once the override is consumed
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"x-debug": "true"}'
    Given request headers for AUT are [merged] with '{"wobble": "bb"}'
    And a 'GET' request to AUT path '/echo', body 'x'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: staging a second override before any request consumes the first replaces it outright — never queues both
    Given request headers for AUT are '{"wibble": "aa"}'
    When next API request headers are [replaced] with '{"wibble": "first-override"}'
    And next API request headers are [replaced] with '{"wibble": "second-override"}'
    And a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a one-shot _undefined sentinel suppresses a session header for exactly one request via [merged]
    Given request headers for AUT are '{"wibble": "aa", "wobble": "bb"}'
    When next API request headers are [merged] with '{"wobble": "_undefined"}'
    And a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'
