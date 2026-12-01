@full @api @request @body
Feature: Scratch example — Detokeniser tokens resolved inside a request body, every area of body-building

  Exercises token resolution and escaping across every mechanism building request
  body — literal text/json/xml content, file-sourced json/yaml content, plain
  DataTable Value cell, and Value cell cast (`number:`/`json:`/`xml:`). Cast's own
  argument only resolves token when `detokenise` is given explicitly — cell never
  detokenised just by being read. Suite sets `Detokeniser.delimiter` to `;`
  (DataTable's own column separator is `|`), so every token below separates verb and
  arguments with `;`.

  Background: Scratch Target App is running
    Given Application [Scratch Target App] is running

  Scenario: token in a plain/bare literal body
    When a 'POST' request to AUT path '/my-body', body '[[random;letters;5]]'

  Scenario: token embedded as a string value inside literal json body content
    When a 'POST' request to AUT path '/my-body', [json] body '{"ref":"[[random;digits;6]]"}'

  Scenario: token embedded inside literal xml body content
    When a 'POST' request to AUT path '/my-body', [xml] body '<ref>[[random;digits;6]]</ref>'

  Scenario: token embedded in file-sourced json body content
    Fixture testdata/request-body/tokenised.json carries token in its own content,
    not its filename.
    When a 'POST' request to AUT path '/my-body', [json] file [request-body/tokenised.json]

  Scenario: token embedded in file-sourced yaml body content
    When a 'POST' request to AUT path '/my-body', [yaml] file [request-body/tokenised.yaml]

  Scenario: token in a plain DataTable Value cell, no cast
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path | Value                |
      | $.ref     | [[random;letters;5]] |

  Scenario: 'detokenise' composed with a cast verb resolves a token inside the cast's own argument, number:
    'detokenise' resolves token before cast runs, so cast converts resolved digits,
    not literal token text.
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path | Value                                 |
      | $.count   | detokenise,number:<%random;digits;2%> |

  Scenario: 'detokenise' composed with a cast verb resolves a token inside the cast's own argument, json:
    Same composition, for token inside json: cast's own JSON argument.
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path | Value                                           |
      | $.nested  | detokenise,json:{"ref":"<%random;letters;4%>"} |

  Scenario: the 'detokenise' verb resolves a token in a plain DataTable Value cell
    'detokenise' resolves against real `<%...%>` boundary, not this suite's own `[[]]`.
    Bare Value cell with no 'detokenise' is never resolved.
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path | Value                           |
      | $.ref     | detokenise:<%random;letters;5%> |

  Scenario: the JSON-Path column is always detokenised — independent of the Value column's own 'detokenise' verb
    Targets dynamically-named property. Path column detokenises by default
    ('Detokenise JSON-Path column' setting) — no step wording needed.
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path              | Value   |
      | $.<%random;letters;5%> | updated |

  # ─── 'detokenised' — resolves token in literal/DocString/file body's own content,
  # across every source.

  Scenario: 'detokenised' resolves a token in a plain/bare literal body
    When a 'POST' request to AUT path '/my-body', detokenised body 'ref-<%random;letters;5%>'

  Scenario: 'detokenised' resolves a token embedded in a literal json body
    When a 'POST' request to AUT path '/my-body', detokenised [json] body '{"ref":"<%random;digits;6%>"}'

  Scenario: 'detokenised' resolves a token embedded in a literal xml body
    When a 'POST' request to AUT path '/my-body', detokenised [xml] body '<ref><%random;digits;6%></ref>'

  Scenario: 'detokenised' resolves a token in a plain/bare DocString body
    When a 'POST' request to AUT path '/my-body', detokenised body:
      """
      ref-<%random;letters;5%>
      """

  Scenario: 'detokenised' resolves a token embedded in a json DocString body
    When a 'POST' request to AUT path '/my-body', detokenised [json] body:
      """
      {"ref": "<%random;digits;6%>"}
      """

  Scenario: 'detokenised' resolves a token embedded in an xml DocString body
    When a 'POST' request to AUT path '/my-body', detokenised [xml] body:
      """
      <ref><%random;digits;6%></ref>
      """

  Scenario: 'detokenised' resolves a token embedded in a yaml DocString body
    When a 'POST' request to AUT path '/my-body', detokenised [yaml] body:
      """
      ref: "<%random;digits;6%>"
      """

  Scenario: 'detokenised' resolves a token embedded in a file-sourced json body
    Fixture testdata/request-body/tokenisedDefault.json uses live `<%...%>` boundary,
    so 'detokenised' actually resolves its token.
    When a 'POST' request to AUT path '/my-body', detokenised [json] file [request-body/tokenisedDefault.json]

  Scenario: 'detokenised' resolves a token embedded in a file-sourced yaml body
    Fixture uses live `<%...%>` boundary, same as json case.
    When a 'POST' request to AUT path '/my-body', detokenised [yaml] file [request-body/tokenisedDefault.yaml]

  Scenario: 'detokenised' resolves a token embedded in a file-sourced xml body
    Fixture testdata/request-body/tokenisedDefault.xml carries token in its own content.
    When a 'POST' request to AUT path '/my-body', detokenised [xml] file [request-body/tokenisedDefault.xml]

  Scenario: 'detokenised' resolves a token embedded in a plain/bare file-sourced body
    Fixture testdata/request-body/tokenisedDefault.txt — no kind word, opaque text.
    When a 'POST' request to AUT path '/my-body', detokenised file [request-body/tokenisedDefault.txt]

  Scenario: a genuinely nested token — not just a token inside a cast/path, a token inside another token's own qualifier
    `addDays`'s own numeric argument is itself token, resolved first (innermost-first)
    before `date` resolves outer token.
    When a 'POST' request to AUT path '/my-body', detokenised body 'next-<%date;addDays(<%random;digits;1%>);dd-MM-yyyy%>'

  # ─── Escaping — backtick ('`') escape character, fixed, always immediately before
  # '<%' or '%>'.

  Scenario: an escaped token stays exactly as written, while a real token alongside it in the same content still resolves
    Escaping only takes effect immediately before token boundary — '`<%' leaves
    literal '<%' behind, so escaped token's own closing '%>' is never touched either.
    Real token beside it resolves independently.
    When a 'POST' request to AUT path '/my-body', detokenised [json] body '{"ref":"ref-`<%random;letters;5`%>-and-<%random;digits;3%>"}'

  Scenario: the same escaped/real mix, resolved from file-sourced content instead of a literal body
    Fixture testdata/request-body/tokenisedEscaped.txt holds same escaped+real shape,
    loaded from file.
    When a 'POST' request to AUT path '/my-body', detokenised file [request-body/tokenisedEscaped.txt]

  Scenario: an escaped token in the body's own content stays literal, while a DataTable row's own token is real and resolves
    Body's own token is escaped, stays literal; DataTable row's token is real,
    resolves via 'detokenise' — two mechanisms are independent.
    When a 'POST' request to AUT path '/my-body', detokenised [json] body '{"ref":"ref-`<%random;letters;5`%>"}';
      | JSON-Path | Value                                 |
      | $.extra   | detokenise,number:<%random;digits;2%> |

  Scenario: within a single DataTable, one row's 'detokenise' verb hits an escaped token, another row's hits a real one
    Escaping works identically inside DataTable cell's own 'detokenise' verb — not
    special-cased to body content.
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path  | Value                                |
      | $.escaped  | detokenise:ref-`<%random;letters;5`%> |
      | $.real     | detokenise:<%random;letters;5%>      |

  Scenario: 'detokenised' and a DataTable modification together — detokenise the base body, then mutate the result
    Base body's own token resolves first, on raw text, before JSON parse; DataTable
    modification applies afterward, to already-parsed object.
    When a 'POST' request to AUT path '/my-body', detokenised [json] body '{"a":"<%random;letters;3%>"}';
      | JSON-Path | Value |
      | $.b       | added |

  Scenario Outline: token in json body (<Logging Level>)
    Given setting [Log Level] is '<Logging Level>'
    When a 'POST' request to AUT path '/my-body', [json] body;
      | JSON-Path | Value                            |
      | $.count1  | [[random;digits;2]]              |
      | $.count2  | "[[random;digits;2]]"            |
      | $.count3  | ""[[random;digits;2]]"           |
      | $.count4  | ""[[random;digits;2]]""          |
      | $.count5  | <%random;digits;2%>              |
      | $.count6  | "<%random;digits;2%>"            |
      | $.count7  | ""<%random;digits;2%>"           |
      | $.count8  | ""<%random;digits;2%>""          |
      | $.count9  | [[random;d"igits;2]]             |
      | $.count10 | "[[random;d"igits;2]]"           |
      | $.count11 | ""[[random;d"igits;2]]"          |
      | $.count12 | ""[[random;d"igits;2]]""         |
      | $.count13 | <%random;d"igits;2%>             |
      | $.count14 | "<%random;d"igits;2%>"           |
      | $.count15 | ""<%random;d"igits;2%>"          |
      | $.count16 | ""<%random;d"igits;2%>""         |
      | $.count17 | json:[[2]]                       |
      | $.count18 | json:"[[2]]"                     |
      | $.count19 | json:"\"[[random;digits;2]]"     |
      | $.count20 | json:"\"[[random;digits;1]]\""   |
      | $.count22 | json:"<%random;digits;2%>"       |
      | $.count23 | json:"\"<%random;digits;3%>"     |
      | $.count24 | json:"\"<%random;digits;4%>\""   |
      | $.count27 | json:"\"[[random;d\"igits;2]]"   |
      | $.count28 | json:"\"[[random;d\"igits;5]]\"" |
      | $.count30 | json:"<%random;digits;7%>"       |
      | $.count31 | json:"\"<%random;d\"igits;8%>"   |
      | $.count32 | json:"\"<%random;d\"igits;9%>\"" |
    Examples:
      | Logging Level         |
      | Test Information      |
      | Test Debug            |
      | Framework Information |
      | Framework Debug       |

  Scenario Outline: token in xml body (<Logging Level>)
    XPath/XML:
    - x1/x2: bracket-token ('[[...]]') has no special meaning to XML, survives as
      literal, never-resolved element content — bare (x1) or quoted,
      disambiguation-stripped (x2).
    - @wibble: attribute creation, uncast — JSON has no attribute concept. Requires
      already-existing element ('/a') — XML has no "empty but valid" document to
      create from scratch. 'xml:' itself can never create attribute, always whole
      element.
    - x3/x4: raw '<%...%>' can never appear as literal XML text or attribute content —
      XML reserves '<' to start tag. Entity escaping ('&lt;'/'&gt;'/'&quot;') carries
      reserved characters through instead: x3 in element text, x4 as embedded quote
      in attribute value.
    - x5/x6: same bracket/escaped-percent content inside attribute value instead of
      element text.
    Given setting [Log Level] is '<Logging Level>'
    When a 'POST' request to AUT path '/my-body', [xml] body '<a><x1/><x2/><x3/><x4/><x5/><x6/></a>';
      | XPath      | Value                                              |
      | /a/x1      | xml:<x1>[[random;digits;2]]</x1>                   |
      | /a/x2      | xml:"<x2>[[random;digits;2]]</x2>"                 |
      | /a/@wibble | wobble                                             |
      | /a/x3      | xml:<x3>before&lt;%random;digits;2%&gt;after</x3>  |
      | /a/x4      | xml:<x4 wibble="before&quot;after">text</x4>       |
      | /a/x5      | xml:<x5 wibble="[[random;digits;2]]">text</x5>     |
      | /a/x6      | xml:<x6 wibble="before&lt;%random;digits;2%&gt;after">text</x6> |
    Examples:
      | Logging Level         |
      | Test Information      |
      | Test Debug            |
      | Framework Information |
      | Framework Debug       |
