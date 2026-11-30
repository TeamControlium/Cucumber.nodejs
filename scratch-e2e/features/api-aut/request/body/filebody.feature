@full @api @request @body
Feature: Scratch example — test-data-file body requests, every structural combination

  Exercises:
  `When a '<method>' request to (AUT|[name]) path '<path>', [json|xml|yaml|text|bin]?file [<filename>]`.
  Three areas of test;
  1. File-sourced bare body — no kind word at all, and explicit "text" keyword
  2. File-sourced body declared json, xml, yaml, or bin (raw bytes, untouched)
  3. Token embedded in filename itself, resolved before file is loaded
  Test areas also excersize single/double-quotes usage for Method, and target identification
  by name or AUT. Fixtures live under this package's own testdata/request-body/ (same
  ones @controlium/cucumber-driver's own request.steps.spec.ts uses) — scratch-e2e has no
  CONTROLIUM_TEST_DATA_PATH override, so default (process.cwd()/testdata, i.e. this
  package's root testdata/ folder) already resolves there.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario Outline: bare file body — <methodQuoted> to <target>, file [<filename>]
    Excersize Method quoting using single or double quotes across request target identified
    by name or AUT, with file-sourced body and no kind word at all (opaque text,
    default).
    When a <methodQuoted> request to <target> path '/my-body', file [<filename>]
    Examples:
      | methodQuoted | target               | filename                                    |
      | 'GET'        | AUT                  | request-body/plain<%random;from(1234)%>.txt |
      | 'GET'        | AUT                  | request-body/plain.txt                      |
      | "GET"        | [Scratch Target App] | request-body/plain.txt                      |
      | 'POST'       | AUT                  | request-body/plain.txt                      |
      | "DELETE"     | [Scratch Target App] | request-body/plain.txt                      |

  Scenario Outline: explicit "text" file body — <methodQuoted> to <target>
    Excersize explicit "text" kind word — behaves identically to bare form above,
    just spelled out.
    When a <methodQuoted> request to <target> path '/my-body', [text] file [request-body/plain.txt]
    Examples:
      | methodQuoted | target               |
      | 'POST'       | AUT                  |
      | "DELETE"     | [Scratch Target App] |

  Scenario Outline: <bodyKind> file body — <methodQuoted> to <target>, <bodyKind> file [<filename>]
    Excersize Method quoting using single or double quotes across request target identified
    by name or AUT, with every structured/binary file-sourced body kind.
    When a <methodQuoted> request to <target> path '/my-body', [<bodyKind>] file [<filename>]
    Examples:
      | methodQuoted | target               | bodyKind | filename               |
      | 'POST'       | AUT                  | json     | request-body/base.json |
      | "POST"       | [Scratch Target App] | json     | request-body/base.json |
      | 'PUT'        | AUT                  | xml      | request-body/base.xml  |
      | "PUT"        | [Scratch Target App] | xml      | request-body/base.xml  |
      | 'DELETE'     | AUT                  | yaml     | request-body/base.yaml |
      | "WIBBLE"     | [Scratch Target App] | yaml     | request-body/base.yaml |
      | 'POST'       | AUT                  | bin      | request-body/base.bin  |
      | "PUT"        | [Scratch Target App] | bin      | request-body/base.bin  |

  Scenario Outline: json file body — target identified as API (not an AUT) — <target>
    Targets real external API (Postman Echo) instead of local AUT. '/post' is Postman
    Echo's own echo route.
    When a 'POST' request to <target> path '/post', [json] file [request-body/base.json]
    Examples:
      | target         |
      | API            |
      | [Postman Echo] |

  Scenario: file path itself carries a token, resolved before the file is loaded
    Token embedded in filename is resolved first — settings default below never set,
    so this falls through to 'request-body/base', proving path itself is
    detokenised. Detokeniser's escape character is backtick, fixed — never collides
    with path/URL text.
    When a 'POST' request to AUT path '/my-body', [json] file [<%setting;processEnvName: "SCRATCH_E2E_FILEBODY_TOKEN_NOT_SET", defaultValue: "request-body/base"%>.json]

  Scenario: a "bin" file's path itself carries a token, resolved before the file is loaded — content stays raw, untouched
    Same path-is-always-detokenised rule as every other kind, for "bin" specifically.
    'detokenised' on step itself would be wording mistake — raw bytes never run
    through Detokeniser; only path does, needs no such keyword.
    When a 'POST' request to AUT path '/my-body', [bin] file [request-body/<%setting;defaultValue: "base"%>.bin]


  Scenario Outline: file body (<Logging Level>) — <bodyKind> file [<filename>]
    Crosses logging level with json and bin — bin specifically, since byte-exact
    content is most likely to interact oddly with beautified log line.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', [<bodyKind>] file [<filename>]
    Examples:
      | Logging Level         | bodyKind | filename               |
      | Test Information      | json     | request-body/base.json |
      | Test Information      | bin      | request-body/base.bin  |
      | Test Debug            | json     | request-body/base.json |
      | Test Debug            | bin      | request-body/base.bin  |
      | Framework Information | json     | request-body/base.json |
      | Framework Information | bin      | request-body/base.bin  |
      | Framework Debug       | json     | request-body/base.json |
      | Framework Debug       | bin      | request-body/base.bin  |
