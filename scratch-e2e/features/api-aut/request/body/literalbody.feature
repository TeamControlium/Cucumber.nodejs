@full @api @request @body
Feature: Scratch example — quoted-literal body requests, every structural combination

  Exercises:
  `When a '<method>' request to (AUT|[name]) path '<path>', [json|xml]?body '<content>'`.
  Two areas of test;
  1. Literal bare body of just text
  2. Literal body declared json or xml
  Test areas also excersize single/double-quotes usage for Method and body.
  Identifying target by name or AUT.
  Allowing JSON5 syntax for json body content.
  yaml is unreachable here — quoted-literal step patterns' kind-word regex
  recognises only json/xml/text, even though `APIUtils.resolveLiteralRequestBody`
  itself supports yaml kind. Reachable via DocString (docstringbody.feature) or file
  (filebody.feature/filebodydatatable.feature) instead.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario Outline: literal bare body — <methodQuoted> to <target>, body <bodyQuoted>
    Excersize Method and body quoting using single or double quotes across
    request target identified by name or AUT.
    When a <methodQuoted> request to <target> path '/my-body', body <bodyQuoted>
    Examples:
      | methodQuoted | target               | bodyQuoted         |
      | 'GET'        | AUT                  | 'plain text value' |
      | "GET"        | AUT                  | "plain text value" |
      | 'GET'        | [Scratch Target App] | 'plain text value' |
      | "GET"        | [Scratch Target App] | "plain text value" |
      | 'DELETE'     | AUT                  | 'plain text value' |
      | "WIBBLE"     | AUT                  | "plain text value" |
      | 'POST'       | [Scratch Target App] | 'plain text value' |
      | "PUT"        | [Scratch Target App] | "plain text value" |

  Scenario Outline: explicit "text" literal body — <methodQuoted> to <target>
    Explicit "text" kind word behaves identically to bare form above.
    When a <methodQuoted> request to <target> path '/my-body', [text] body 'plain text value'
    Examples:
      | methodQuoted | target               |
      | 'POST'       | AUT                  |
      | "DELETE"     | [Scratch Target App] |

  Scenario Outline: literal <bodyKind> body — <methodQuoted> to <target>, <bodyKind> body <bodyQuoted>
    Excersize Method and body quoting using single or double quotes across request
    target identified by name or AUT, with body declared json or xml. Covers
    JSON5-leniency boundary (unquoted key, trailing comma) and body quoted one way
    containing other quote character unescaped.
    When a <methodQuoted> request to <target> path '/my-body', [<bodyKind>] body <bodyQuoted>
    Examples:
      | methodQuoted | target               | bodyKind | bodyQuoted |
      | 'POST'       | AUT                  | json     | '{"a":1}'  |
      | "POST"       | AUT                  | json     | "{'a':1}"  |
      | 'POST'       | [Scratch Target App] | json     | '{"a":1}'  |
      | "POST"       | [Scratch Target App] | json     | "{'a':1}"  |
      | 'DELETE'     | [Scratch Target App] | json     | '{"a":1}'  |
      | "WIBBLE"     | [Scratch Target App] | json     | "{'a':1}"  |
      | 'POST'       | AUT                  | json     | '{a:1,}'   |
      | 'PUT'        | AUT                  | xml      | '<a>1</a>' |
      | "PUT"        | AUT                  | xml      | "<a>1</a>" |
      | 'PUT'        | [Scratch Target App] | xml      | '<a>1</a>' |
      | "PUT"        | [Scratch Target App] | xml      | "<a>1</a>" |
      | 'DELETE'     | AUT                  | xml      | '<a>1</a>' |
      | "WIBBLE"     | AUT                  | xml      | "<a>1</a>" |


  Scenario Outline: literal json body — target identified as API (not an AUT) — <target>
    Targets real external API (Postman Echo) instead of local AUT. '/post' is Postman
    Echo's own echo route.
    When a 'POST' request to <target> path '/post', [json] body '{"a":1}'
    Examples:
      | target         |
      | API            |
      | [Postman Echo] |

  Scenario Outline: literal bare body (<Logging Level>)
    Crosses logging level with one representative case, not full quoting/target
    combination above.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', body 'plain text value'
    Examples:
      | Logging Level         |
      | Test Information      |
      | Test Debug            |
      | Framework Information |
      | Framework Debug       |

  Scenario: cross-protocol — a literal JSON body with a property value that is itself XML text
    JSON string value is just text, whatever it looks like — no special handling.
    When a 'POST' request to AUT path '/my-body', [json] body '{"payload":"<a><b>1</b></a>"}'

  Scenario: cross-protocol — a literal XML body with an element whose text is itself JSON text
    XML element text is just text, whatever it looks like — no special handling.
    When a 'POST' request to AUT path '/my-body', [xml] body '<a><payload>{"b":1}</payload></a>'

  Scenario Outline: literal <bodyKind> body (<Logging Level>) — <bodyQuoted>
    Crosses logging level with one representative json and one representative xml
    case, not full quoting/target combination above.
    Given Logging level is set to [<Logging Level>]
    When a 'POST' request to AUT path '/my-body', [<bodyKind>] body <bodyQuoted>
    Examples:
      | Logging Level         | bodyKind | bodyQuoted |
      | Test Information      | json     | '{"a":1}'  |
      | Test Information      | xml      | '<a>1</a>' |
      | Test Debug            | json     | '{"a":1}'  |
      | Test Debug            | xml      | '<a>1</a>' |
      | Framework Information | json     | '{"a":1}'  |
      | Framework Information | xml      | '<a>1</a>' |
      | Framework Debug       | json     | '{"a":1}'  |
      | Framework Debug       | xml      | '<a>1</a>' |
