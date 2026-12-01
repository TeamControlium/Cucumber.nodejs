@full @api @request @headers
Feature: Scratch example — session-level request headers, inline JSON literal, every structural combination

  Exercises:
  `Given request headers for (AUT|API|[name]) are [replaced|merged] with '<json>'` — no
  DataTable override (see literalHeadersDataTable.feature for that), against the target
  app's own `/echo` route.
  Covers mode (omitted/[replaced]/[merged]), target (AUT/[name]/API/[Postman Echo]),
  quote style (single/double, embedded opposite quote verbatim), and JSON5 leniency
  (unquoted key, single-quoted string, trailing comma).

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: mode omitted defaults to replaced
    Given request headers for AUT are '{"wibble": "aa"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [replaced] explicit, same as omitted
    Given request headers for AUT are [replaced] with '{"wibble": "aa"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [replaced] wipes out headers set by an earlier call, not just merges onto them
    Given request headers for AUT are '{"wibble": "aa", "wobble": "bb"}'
    And request headers for AUT are [replaced] with '{"wibble": "cc"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] combines onto what was already set, rather than replacing it
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [merged] with '{"wobble": "bb"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] overwrites a matching key from the earlier call
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [merged] with '{"wibble": "cc"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: target resolution — <target>
    Same literal header set, every way of naming the target this step supports.
    Given request headers for <target> are '{"wibble": "aa"}'
    When a 'GET' request to <target> path '/echo', body 'x'
    Examples:
      | target               |
      | AUT                  |
      | [Scratch Target App] |

  Scenario: single-quoted literal embedding an unescaped apostrophe
    A single-quoted literal's content may contain an apostrophe — the greedy match
    backtracks to the last single quote in the line, not the first one it meets.
    Given request headers for AUT are '{"wibble": "O'Brien"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: double-quoted literal embedding an unescaped double quote
    Same rule, double-quoted outer delimiter — the inner JSON5 value is itself a
    single-quoted string, so the double quotes around 'hi' are just literal characters,
    needing no escape.
    Given request headers for AUT are "{'wibble': 'say "hi"'}"
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: JSON5 leniency — <headerDataQuoted>
    Unquoted key, single-quoted string value, and a trailing comma are all accepted —
    this is test-fixture data, never forwarded as a literal string anywhere.
    Given request headers for AUT are <headerDataQuoted>
    When a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | headerDataQuoted         |
      | '{wibble: "aa"}'         |
      | "{wibble: 'aa'}"         |
      | '{"wibble": "aa",}'      |

  Scenario Outline: target identified as API (not an AUT) — <target>
    Targets a real external API (Postman Echo) instead of the local AUT.
    Given request headers for <target> are '{"x-scratch-test": "aa"}'
    When a 'POST' request to <target> path '/post', [json] body '{"a":1}'
    Examples:
      | target         |
      | API            |
      | [Postman Echo] |

  Scenario Outline: session-level literal headers (<Logging Level>)
    Crosses logging level with one representative case, not the full combination above.
    Given setting [Log Level] is '<Logging Level>'
    And request headers for AUT are '{"wibble": "aa"}'
    When a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | Logging Level          |
      | Test Information       |
      | Test Debug             |
      | Framework Information  |
      | Framework Debug        |
