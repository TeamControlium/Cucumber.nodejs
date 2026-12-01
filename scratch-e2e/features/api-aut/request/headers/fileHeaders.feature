@full @api @request @headers
Feature: Scratch example — session-level request headers, test-data file, every structural combination

  Exercises:
  `Given request headers for (AUT|API|[name]) are [replaced|merged] using test data file
  [<filename>]` — no DataTable override (see fileHeadersDataTable.feature for that).
  Reuses this package's own `testdata/headers/base.json`
  (`{"Authorization": "Bearer file-token", "X-From-File": "yes", "my-test": "testing"}`) —
  scratch-e2e has no `CONTROLIUM_TEST_DATA_PATH` override, so the default
  (`process.cwd()/testdata`) already resolves there. Covers mode (omitted/[replaced]/
  [merged]) and target (AUT/[name]).

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: mode omitted defaults to replaced
    Given request headers for AUT are using test data file [headers/base.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [replaced] explicit, same as omitted
    Given request headers for AUT are [replaced] using test data file [headers/base.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [replaced] wipes out headers set by an earlier call, not just merges onto them
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [replaced] using test data file [headers/base.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] combines the file's headers onto what was already set
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [merged] using test data file [headers/base.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] file overwrites a matching key from the earlier call
    Given request headers for AUT are '{"Authorization": "Bearer stale-token"}'
    And request headers for AUT are [merged] using test data file [headers/base.json]
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario Outline: target resolution — <target>
    Given request headers for <target> are using test data file [headers/base.json]
    When a 'GET' request to <target> path '/echo', body 'x'
    Examples:
      | target               |
      | AUT                  |
      | [Scratch Target App] |

  Scenario Outline: session-level file-sourced headers (<Logging Level>)
    Crosses logging level with one representative case, not the full combination above.
    Given setting [Log Level] is '<Logging Level>'
    And request headers for AUT are using test data file [headers/base.json]
    When a 'GET' request to AUT path '/echo', body 'x'
    Examples:
      | Logging Level          |
      | Test Information       |
      | Test Debug             |
      | Framework Information  |
      | Framework Debug        |
