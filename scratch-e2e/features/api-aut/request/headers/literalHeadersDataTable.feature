@full @api @request @headers
Feature: Scratch example — session-level request headers, inline JSON literal + DataTable override, every structural combination

  Exercises:
  `Given request headers for (AUT|API|[name]) are [replaced|merged] with '<json>';` + a
  `Header Key | Value` DataTable override — each cell's `Value` resolved via
  `ValueExpression.parse` (JSON5), so `number:`/`boolean:`/`json:` casts and the
  `_undefined` sentinel all work from a DataTable cell. A DataTable key always wins on
  collision with the literal base.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: DataTable key wins on collision with the literal base
    Given request headers for AUT are '{"wibble": "aa", "wobble": "bb"}';
      | Header Key | Value |
      | wibble     | cc    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable adds a key the literal never declared
    Given request headers for AUT are '{"wibble": "aa"}';
      | Header Key | Value |
      | wobble     | bb    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable Value cell cast — number:
    Given request headers for AUT are '{"wibble": "aa"}';
      | Header Key | Value        |
      | x-count    | number:42    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable Value cell cast — boolean:
    Given request headers for AUT are '{"wibble": "aa"}';
      | Header Key | Value         |
      | x-flag     | boolean:true  |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable Value cell cast — json: array, a genuinely repeated header
    `json:` array cast on a DataTable cell is the only way to express a multi-value
    header (e.g. `Set-Cookie`) from a table — each array entry becomes its own
    `Header-Name: value` line on the wire, not a single comma-joined value.
    Given request headers for AUT are '{"wibble": "aa"}';
      | Header Key | Value                  |
      | x-multi    | json:["one", "two"]    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable Value cell cast — json: single-quoted string (JSON5, invalid in strict JSON)
    Given request headers for AUT are '{"wibble": "aa"}';
      | Header Key | Value          |
      | x-trace    | json:'hello'   |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable _undefined sentinel removes a header the literal base declared
    Given request headers for AUT are '{"wibble": "aa", "wobble": "bb"}';
      | Header Key | Value      |
      | wobble     | _undefined |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] mode with a DataTable override — DataTable still wins on collision
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [merged] with '{"wobble": "bb"}';
      | Header Key | Value |
      | wobble     | cc    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: target resolution — <target>
    Given request headers for <target> are '{"wibble": "aa"}';
      | Header Key | Value |
      | wobble     | bb    |
    When a 'GET' request to <target> path '/echo', body 'x'
    Examples:
      | target               |
      | AUT                  |
      | [Scratch Target App] |

  Scenario Outline: session-level literal headers + DataTable (<Logging Level>)
    Crosses logging level with one representative case, not the full combination above.
    Given setting [Log Level] is '<Logging Level>'
    And request headers for AUT are '{"wibble": "aa"}';
      | Header Key | Value |
      | wobble     | bb    |
    When a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | Logging Level          |
      | Test Information       |
      | Test Debug             |
      | Framework Information  |
      | Framework Debug        |
