@full @api @request @headers
Feature: Scratch example — session-level request headers, built entirely from a DataTable, every structural combination

  Exercises:
  `Given request headers for (AUT|API|[name]) are [replaced|merged] with;` + a
  `Header Key | Value` DataTable — no literal/file base at all, so the DataTable is the
  step's only source of data. Covers mode (omitted/[replaced]/[merged]), target, and the
  same `ValueExpression` cast/sentinel vocabulary the other DataTable-sourced patterns use.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: mode omitted defaults to replaced
    Given request headers for AUT are;
      | Header Key | Value |
      | wibble     | aa    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [replaced] explicit, same as omitted
    Given request headers for AUT are [replaced] with;
      | Header Key | Value |
      | wibble     | aa    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [replaced] wipes out headers set by an earlier call
    Given request headers for AUT are;
      | Header Key | Value |
      | wibble     | aa    |
      | wobble     | bb    |
    And request headers for AUT are [replaced] with;
      | Header Key | Value |
      | wibble     | cc    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] combines onto what was already set
    Given request headers for AUT are;
      | Header Key | Value |
      | wibble     | aa    |
    And request headers for AUT are [merged] with;
      | Header Key | Value |
      | wobble     | bb    |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: cast verbs on the DataTable's own Value column — number:/boolean:/json:
    Given request headers for AUT are [replaced] with;
      | Header Key | Value                |
      | x-count    | number:42            |
      | x-flag     | boolean:true         |
      | x-trace    | json:'hello'         |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: json: array cast produces a genuinely repeated header, not a comma-joined one
    Given request headers for AUT are [replaced] with;
      | Header Key | Value               |
      | x-multi    | json:["one", "two"] |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: target resolution — <target>
    Given request headers for <target> are [replaced] with;
      | Header Key | Value |
      | wibble     | aa    |
    When a 'GET' request to <target> path '/echo', body 'x'
    Examples:
      | target               |
      | AUT                  |
      | [Scratch Target App] |

  Scenario Outline: session-level DataTable-only headers (<Logging Level>)
    Crosses logging level with one representative case, not the full combination above.
    Given setting [Log Level] is '<Logging Level>'
    And request headers for AUT are [replaced] with;
      | Header Key | Value |
      | wibble     | aa    |
    When a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | Logging Level          |
      | Test Information       |
      | Test Debug             |
      | Framework Information  |
      | Framework Debug        |
