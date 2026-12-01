@full @api @request @headers
Feature: Scratch example — session-level request headers, test-data file + DataTable override, every structural combination

  Exercises:
  `Given request headers for (AUT|API|[name]) are [replaced|merged] using test data file
  [<filename>];` + a `Header Key | Value` DataTable override — a DataTable key always
  wins on collision with the file-sourced base. Reuses `testdata/headers/base.json`
  (`{"Authorization": "Bearer file-token", "X-From-File": "yes", "my-test": "testing"}`).

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: DataTable key wins on collision with the file-sourced base
    Given request headers for AUT are using test data file [headers/base.json];
      | Header Key | Value           |
      | my-test    | different value |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable adds a key the file never declared
    Given request headers for AUT are using test data file [headers/base.json];
      | Header Key | Value |
      | x-extra    | added |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: DataTable _undefined sentinel removes keys the file declared
    Given request headers for AUT are using test data file [headers/base.json];
      | Header Key    | Value      |
      | Authorization | _undefined |
      | my-test       | _undefined |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] mode with a DataTable override on top of a prior literal call
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [merged] using test data file [headers/base.json];
      | Header Key | Value           |
      | my-test    | different value |
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: target resolution — <target>
    Given request headers for <target> are using test data file [headers/base.json];
      | Header Key | Value |
      | x-extra    | added |
    When a 'GET' request to <target> path '/echo', body 'x'
    Examples:
      | target               |
      | AUT                  |
      | [Scratch Target App] |

  Scenario Outline: session-level file-sourced headers + DataTable (<Logging Level>)
    Crosses logging level with one representative case, not the full combination above.
    Given setting [Log Level] is '<Logging Level>'
    And request headers for AUT are using test data file [headers/base.json];
      | Header Key | Value |
      | x-extra    | added |
    When a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | Logging Level          |
      | Test Information       |
      | Test Debug             |
      | Framework Information  |
      | Framework Debug        |
