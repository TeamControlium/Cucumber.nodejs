@full @api @request @headers
Feature: Scratch example — session-level request headers, null/sentinel/multi-value semantics

  Exercises the literal-JSON-sourced `request headers for (AUT|API|[name]) are
  [replaced|merged] with '<json>'` pattern's handling of:
  - a real JSON `null` value — omits that header from the wire entirely, without
    removing the key from the session set (so a later `[merged]` call can still
    overwrite it with a real value).
  - the `_undefined`/`_null` sentinel strings — the same effect as real `null`
    (`_null`), or deleting the key from the session set entirely (`_undefined`),
    expressible even from a source (a DataTable cell, a test-data file) that can only
    ever hold a string, never a genuine JSON `null`.
  - a JSON array value — a genuinely repeated header (multiple `Header-Name: value`
    lines), not one comma-joined value.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: a real null value omits that header from the request entirely
    Given request headers for AUT are '{"wibble": "aa", "wobble": null}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: null set by an earlier call can be overwritten by a later merge
    The session set still remembers 'wobble' was declared (just suppressed) — a later
    `[merged]` call giving it a real value sends it normally.
    Given request headers for AUT are '{"wibble": "aa", "wobble": null}'
    And request headers for AUT are [merged] with '{"wobble": "bb"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: the _null sentinel string has the same wire effect as a real null
    Given request headers for AUT are '{"wibble": "aa", "wobble": "_null"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: the _undefined sentinel string deletes the key from the session set, via a literal merge
    Unlike null, _undefined removes 'wobble' from the session set entirely — a second,
    unrelated request after the merge still shouldn't carry it, with no further
    override needed.
    Given request headers for AUT are '{"wibble": "aa", "wobble": "bb"}'
    And request headers for AUT are [merged] with '{"wobble": "_undefined"}'
    When a 'GET' request to AUT path '/echo', body 'x'
    And a 'GET' request to AUT path '/echo', body 'x'

  Scenario: _undefined in a merge removes a header set further back than the immediately preceding call
    Given request headers for AUT are '{"wibble": "aa"}'
    And request headers for AUT are [merged] with '{"wobble": "bb"}'
    And request headers for AUT are [merged] with '{"wubble": "cc"}'
    And request headers for AUT are [merged] with '{"wibble": "_undefined"}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: a literal JSON array value is sent as a genuinely repeated header, not comma-joined
    Given request headers for AUT are '{"wibble": "aa", "x-multi": ["one", "two"]}'
    When a 'GET' request to AUT path '/echo', body 'x'

  Scenario: [merged] replaces a repeated header's whole value set, not appends to it
    A second [merged] call giving 'x-multi' a brand-new array replaces the previous
    pair entirely — merge is per-key replacement, never array concatenation.
    Given request headers for AUT are '{"x-multi": ["one", "two"]}'
    And request headers for AUT are [merged] with '{"x-multi": ["three"]}'
    When a 'GET' request to AUT path '/echo', body 'x'
